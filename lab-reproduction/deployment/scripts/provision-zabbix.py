#!/usr/bin/env python3
"""Provision 11 fresh hosts and 16 protocol items/32 triggers. Existing objects are checked, not overwritten."""
import argparse, json, os, ipaddress
from pathlib import Path
from lab_data import HOSTS, EXPECTED, KEYS
from zbx import Zabbix
p=argparse.ArgumentParser()
p.add_argument("--url",default="http://127.0.0.1:8081/api_jsonrpc.php")
p.add_argument("--token-file",required=True)
p.add_argument("--snmp-file",required=True)
p.add_argument("--snmp-template",default="Mikrotik by SNMP")
p.add_argument("--icmp-template",default="ICMP Ping")
p.add_argument("--web-source",default="172.31.240.10",help="Zabbix frontend source IP for history.push")
p.add_argument("--apply",action="store_true")
a=p.parse_args()
ipaddress.ip_address(a.web_source)
snmp_path=Path(a.snmp_file)
if snmp_path.stat().st_mode & 0o077: raise SystemExit("SNMP file must be mode 0600")
snmp=json.loads(snmp_path.read_text())
if set(snmp)!=set(HOSTS) or any(not all(isinstance(x.get(k),str) and len(x[k])>=8 for k in ("auth","priv")) for x in snmp.values()): raise SystemExit("Invalid per-router SNMP file")
z=Zabbix(a.url,a.token_file)
def exact(method, field, value, **kw):
    found=z.rpc(method,{"output":"extend","filter":{field:[value]},**kw})
    if len(found)>1: raise RuntimeError("Duplicate "+method+" object")
    return found[0] if found else None
templates=[]
for name in (a.snmp_template,a.icmp_template):
    if not name: continue
    t=exact("template.get","host",name)
    if not t: raise SystemExit("Missing exact template: "+name+"; inspect Zabbix template list and adjust flag")
    templates.append({"templateid":t["templateid"]})
# SNMP template may itself include ICMP; omit second template if the first already has all three.
if len(templates)==2:
    items=z.rpc("item.get",{"templateids":[templates[0]["templateid"]],"output":["key_"],"filter":{"key_":["icmpping","icmppingsec","icmppingloss"]}})
    if {i["key_"] for i in items}=={"icmpping","icmppingsec","icmppingloss"}: templates.pop()
group=exact("hostgroup.get","name","ISP V3 Managed Routers")
existing={}
for h,ip in HOSTS.items():
    old=exact("host.get","host",h,selectInterfaces=["type","main","ip"],selectParentTemplates=["templateid"])
    if old:
        if not any(str(i["type"])=="2" and str(i["main"])=="1" and i["ip"]==ip for i in old["interfaces"]):
            raise SystemExit("Existing host IP/interface mismatch: "+h)
        if not {t["templateid"] for t in templates}.issubset({t["templateid"] for t in old["parentTemplates"]}):
            raise SystemExit("Existing host template mismatch: "+h)
        existing[h]=old
print(f"Plan: {11-len(existing)} new hosts, {len(existing)} existing; 16 protocol items, 32 triggers. No secrets printed.")
if not a.apply: raise SystemExit(0)
gid=group["groupid"] if group else z.rpc("hostgroup.create",{"name":"ISP V3 Managed Routers"})["groupids"][0]
for h,ip in HOSTS.items():
    if h in existing: hid=existing[h]["hostid"]
    else:
        hid=z.rpc("host.create",{"host":h,"interfaces":[{"type":2,"main":1,"useip":1,"ip":ip,"dns":"","port":"161","details":{"version":3,"bulk":1,"securityname":"zabbix-monitor","securitylevel":2,"authprotocol":1,"authpassphrase":snmp[h]["auth"],"privprotocol":1,"privpassphrase":snmp[h]["priv"],"contextname":""}}],"groups":[{"groupid":gid}],"templates":templates})["hostids"][0]
    for proto,n in EXPECTED.get(h,{}).items():
        if n is None: continue
        key=KEYS[proto]
        item=exact("item.get","key_",key,hostids=[hid])
        if item:
            if str(item["type"])!="2" or str(item["value_type"])!="3" or item.get("trapper_hosts")!=a.web_source:
                raise SystemExit("Existing incompatible protocol item: "+h+" "+key)
        else:
            z.rpc("item.create",{"hostid":hid,"name":proto.upper()+" neighbor/session count","key_":key,"type":2,"value_type":3,"delay":"0","history":"7d","trends":"365d","trapper_hosts":a.web_source})
        for desc,expr in [(f"{h}: {proto} below expected",f"last(/{h}/{key})<{n}"),(f"{h}: {proto} no data",f"nodata(/{h}/{key},15m)=1")]:
            old=exact("trigger.get","description",desc,hostids=[hid],expandExpression=True)
            if old and old.get("expression")!=expr: raise SystemExit("Existing trigger differs: "+desc)
            if not old: z.rpc("trigger.create",{"description":desc,"expression":expr,"priority":3})
    print(h+": provisioned or verified")
print("Provisioning complete. Wait for discovery; run live telemetry acceptance.")
