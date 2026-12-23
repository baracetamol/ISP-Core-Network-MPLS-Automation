#!/usr/bin/env python3
"""Check live Zabbix evidence rather than treating host registration as telemetry."""
import argparse, importlib.util, time, json
from pathlib import Path
p=argparse.ArgumentParser()
p.add_argument("--dashboard-dir",type=Path,default=Path.home()/".local/share/isp-lab-mon/dashboard")
p.add_argument("--config",type=Path,default=Path.home()/".config/isp-lab/dashboard.json")
args=p.parse_args()
spec=importlib.util.spec_from_file_location("noc",args.dashboard_dir/"app.py")
app=importlib.util.module_from_spec(spec); spec.loader.exec_module(app)
data=app.collect(app.Zabbix(json.loads(args.config.read_text())),3600)
passes=0
for r in data["routers"]:
    checks={"ICMP":r["reach"]=="up","SNMP":r["snmp"]=="up"}
    for m in ("cpu","memory","inbound","outbound","latency","loss"):
        checks[m.upper()]=r["metrics"][m]["state"]=="ok"
    checks["PORTS"]=bool(r["ports"]) and any(p["status"] in ("up","down") for p in r["ports"].values())
    for m,expected in r["expected"].items():
        if expected is not None:
            v=r["metrics"][m]
            checks[m.upper()]=v["state"]=="ok" and v["value"]==expected
    print(r["name"]," | ".join(f"{k}:{'PASS' if v else 'PENDING/FAIL'}" for k,v in checks.items()))
    passes+=all(checks.values())
print(f"REGISTERED HOSTS: {data['visible_hosts']}/11; FULL CHECKS: {passes}/11")
raise SystemExit(0 if passes==11 and data["visible_hosts"]==11 else 1)
