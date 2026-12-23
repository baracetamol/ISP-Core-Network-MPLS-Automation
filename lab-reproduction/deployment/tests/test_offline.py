"""Offline tests: no devices, tokens, network, database, or password files."""
import importlib.util,json,sys,tempfile,unittest,subprocess,os
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/"deployment/scripts"))
def load(name,path):
    spec=importlib.util.spec_from_file_location(name,path)
    obj=importlib.util.module_from_spec(spec);spec.loader.exec_module(obj);return obj
v=load("validator",ROOT/"automation/verify_exports.py")
c=load("collector",ROOT/"deployment/scripts/collect-protocols.py")
from lab_data import EXPECTED
class OfflineTests(unittest.TestCase):
    def raw(self,host,inline=True):
        return "# dec/22/2026 by RouterOS 7.6\n"+("/ip address add address=10.0.0.1/30 interface=ether1\n/system identity set name=" if inline else "/ip address\nadd address=10.0.0.1/30 interface=ether1\n/system identity\nset name=")+host+"\n#error exporting /interface/bridge/calea\n"+v.MARKER+"\n"
    def test_both_export_formats(self):
        for host in v.HOSTS:
            for inline in (True,False): self.assertIn(host,v.export_body(self.raw(host,inline),host))
    def test_bad_exports(self):
        s=self.raw("CE1")
        for raw in (s.replace("CE1","CE2"),s.replace(v.MARKER,""),s.replace("/interface/bridge/calea","/ip/route"),s.replace("/ip address","/foo"),s.replace("#error","\x1b#error")):
            with self.assertRaises(ValueError): v.export_body(raw,"CE1")
    def test_full_export_verification(self):
        with tempfile.TemporaryDirectory() as d:
            p=Path(d)
            for h in v.HOSTS: (p/(h+".raw")).write_text(self.raw(h))
            subprocess.run([sys.executable,str(ROOT/"automation/verify_exports.py"),d],check=True)
            subprocess.run(["sha256sum","-c","SHA256SUMS"],cwd=d,check=True)
            self.assertTrue((p/".complete").is_file())
    def test_failed_batch_not_complete(self):
        with tempfile.TemporaryDirectory() as d:
            p=Path(d)
            for h in v.HOSTS[:-1]: (p/(h+".raw")).write_text(self.raw(h))
            proc=subprocess.run([sys.executable,str(ROOT/"automation/verify_exports.py"),d],capture_output=True)
            self.assertNotEqual(proc.returncode,0);self.assertFalse((p/".complete").exists())
    def test_protocol_parsing(self):
        self.assertEqual(c.parse("bgp",'Flags: E - established\n 0 E name="a"\n 1 name="b"'),1)
        self.assertEqual(c.parse("ospf",'0 instance=ospf address=10.0.0.2 state="Full"\n1 instance=ospf state=Init'),1)
        self.assertEqual(c.parse("ldp",'Flags: D - dynamic; O - operational\n 0 DO transport=10.0.0.1\n 1 D transport=10.0.0.2'),1)
        for proto in ("bgp","ospf","ldp"):
            with self.assertRaises(ValueError): c.parse(proto,"bad command name")
    def test_full_protocol_batch(self):
        with tempfile.TemporaryDirectory() as d:
            p=Path(d)
            for h,e in EXPECTED.items():
                rows=lambda n,fmt:"\n".join(fmt.format(i) for i in range(n))
                raw=[rows(e["ospf"],"{} instance=ospf state=Full"),"Flags: O - operational\n"+rows(e["ldp"],"{} O transport=10.0.0.1")]
                if e["bgp"] is not None: raw+=["Flags: E - established\n"+rows(e["bgp"],'{} E name="peer"')]
                (p/(h+".json")).write_text(json.dumps(raw))
            values=c.build(p)
            self.assertEqual(len(values),16)
            for proto,total in (("bgp",14),("ospf",18),("ldp",18)): self.assertEqual(sum(int(x["value"]) for x in values if proto in x["key"]),total)
if __name__=="__main__": unittest.main()
