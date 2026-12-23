"""Offline integrity and topology checks. No device access or network."""
import collections,csv,hashlib,ipaddress,re,unittest,xml.etree.ElementTree as ET,zipfile
from pathlib import Path
from urllib.parse import unquote
ROOT=Path(__file__).resolve().parents[2]
NET=ROOT/"V3.0"
class PackageChecks(unittest.TestCase):
    def test_topology_and_port_map(self):
        root=ET.parse(NET/"pnetlab/ISP-Core-Network-V3.0.unl").getroot()
        nodes=root.findall("./topology/nodes/node")
        networks=root.findall("./topology/networks/network")
        self.assertEqual(collections.Counter(n.get("type") for n in nodes),{"qemu":13,"iol":2,"vpcs":4})
        self.assertEqual(len({n.get("name") for n in nodes}),19)
        self.assertEqual(len(networks),26)
        self.assertTrue(all(n.get("type")=="bridge" for n in networks))
        actual={(n.get("name"),i.get("name"),i.get("network_id")) for n in nodes for i in n.findall("interface") if i.get("network_id")}
        self.assertEqual(len(actual),49)
        with (NET/"port-map.csv").open(newline="") as f: rows=list(csv.DictReader(f))
        self.assertEqual(len(rows),len(actual))
        self.assertEqual(actual,{(r["node"],r["pnetlab_interface"],r["network_id"]) for r in rows})
        self.assertEqual({n.get("name") for n in nodes if n.get("type")=="qemu"},{p.stem for p in (NET/"configs").glob("*.rsc")})
        ids={n.get("id") for n in networks}
        self.assertTrue(all(i[2] in ids for i in actual))
        for n in nodes:
            self.assertFalse(n.get("password"))
            self.assertFalse(n.get("username"))
    def test_point_to_point_addressing(self):
        with (NET/"port-map.csv").open(newline="") as f: rows=list(csv.DictReader(f))
        by_link=collections.defaultdict(list)
        for row in rows:
            try: address=ipaddress.ip_interface(row["configured_ipv4"])
            except ValueError: continue
            if address.network.prefixlen==30: by_link[row["network_id"]].append(address)
        self.assertEqual(len(by_link),17)
        for addresses in by_link.values():
            self.assertEqual(len(addresses),2)
            self.assertEqual(addresses[0].network,addresses[1].network)
            self.assertEqual({a.ip for a in addresses},set(addresses[0].network.hosts()))
    def test_pnetlab_import_matches_unl(self):
        with zipfile.ZipFile(NET/"pnetlab/ISP-Core-Network-V3.0-PNETLab.zip") as z:
            self.assertIsNone(z.testzip())
            files=[n for n in z.namelist() if n.endswith(".unl")]
            self.assertEqual(len(files),1)
            self.assertEqual(z.read(files[0]),(NET/"pnetlab/ISP-Core-Network-V3.0.unl").read_bytes())
    def test_network_checksums(self):
        for line in (NET/"SHA256SUMS").read_text().splitlines():
            digest,name=line.split("  ",1)
            p=NET/name
            self.assertTrue(p.is_file(),name)
            self.assertEqual(hashlib.sha256(p.read_bytes()).hexdigest(),digest,name)
    def test_relative_markdown_links(self):
        paths=[]
        for d in (NET,ROOT/"deployment",ROOT/"automation",ROOT/"monitoring/V3.0-dashboard"):
            paths.extend(d.rglob("*.md"))
        paths.append(ROOT/"docs/ADVANCED-SETUP.md")
        if (ROOT/"README.md").read_text().startswith("# ISP Core Network V3.0 Complete Deployment Kit"):
            paths.append(ROOT/"README.md")
        for p in paths:
            for target in re.findall(r"\]\(([^\s)]+)\)",p.read_text()):
                if "://" in target or target.startswith(("#","mailto:")):continue
                clean=unquote(target.split("#",1)[0])
                if clean:self.assertTrue((p.parent/clean).exists(),f"{p.relative_to(ROOT)} -> {target}")
if __name__=="__main__":unittest.main()
