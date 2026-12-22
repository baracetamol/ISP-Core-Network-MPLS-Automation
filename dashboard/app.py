#!/usr/bin/env python3
"""Local, read-only Zabbix dashboard; no external dependencies."""
import base64, hmac, json, logging, math, os, re, threading, time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlsplit, parse_qs
from urllib.request import Request, urlopen
from urllib.error import HTTPError

ROOT=Path(__file__).resolve().parent
NAMES={"BGP-EDGE":"10.255.0.5","BGP-EDGE2":"10.100.0.5","P1":"10.255.0.1","P2":"10.255.0.2","PE1":"10.255.0.3","PE2":"10.255.0.4","NOC-RTR":"10.100.0.2"}
EXPECTED={h:{"bgp": b,"ospf":o,"ldp":o} for h,b,o in [("BGP-EDGE",4,2),("BGP-EDGE2",4,2),("P1",None,5),("P2",None,5),("PE1",3,2),("PE2",3,2),("NOC-RTR",None,None)]}
NAMES.update({"CE1":"172.16.0.2","CE2":"172.16.0.6","CE3":"172.16.0.10","CE4":"172.16.0.14"})
EXPECTED.update({h:{"bgp":None,"ospf":None,"ldp":None} for h in ("CE1","CE2","CE3","CE4")})
PROTOCOL={"bgp":"isp.bgp.established","ospf":"isp.ospf.full","ldp":"isp.ldp.operational"}
METRICS=["cpu","memory","inbound","outbound","latency","loss",*PROTOCOL]
def number(v):
    try:
        x=float(v); return x if math.isfinite(x) else None
    except (TypeError,ValueError): return None

class ApiError(Exception): pass
class Zabbix:
    def __init__(self,cfg):
        self.cfg=cfg; self.url=cfg["api_url"]; self.token=cfg.get("api_token","")
        self.static_token=bool(self.token)
    def rpc(self,method,params,auth=True,retry=True):
        if auth and not self.token:
            self.token=self.rpc("user.login",{"username":self.cfg["api_user"],"password":self.cfg["api_password"]},False)
        head={"Content-Type":"application/json-rpc"}
        if auth: head["Authorization"]="Bearer "+self.token
        payload={"jsonrpc":"2.0","method":method,"params":params,"id":1}
        with urlopen(Request(self.url,data=json.dumps(payload).encode(),headers=head),timeout=20) as r:
            data=json.load(r)
        if "error" in data:
            err=data["error"]; msg=str(err.get("data",""))
            if auth and retry and not self.static_token and ("not authorized" in msg.lower() or "session terminated" in msg.lower()):
                self.token=""; return self.rpc(method,params,True,False)
            # Do not expose server messages potentially containing secrets.
            raise ApiError("Zabbix rejected "+method+" (check credentials, API permissions or version)")
        return data["result"]

def item_for(items,metric):
    candidates=[]
    for i in items:
        key=i["key_"].lower(); name=i["name"].lower(); unit=i.get("units","").lower()
        if i["value_type"] not in ("0","3"): continue
        score=0
        if metric in PROTOCOL: score=100 if key==PROTOCOL[metric] else 0
        elif metric=="ping": score=100 if key=="icmpping" else (70 if key.startswith("icmpping[") else 0)
        elif metric=="latency": score=100 if key=="icmppingsec" else (70 if key.startswith("icmppingsec[") else 0)
        elif metric=="loss": score=100 if key=="icmppingloss" else (70 if key.startswith("icmppingloss[") else 0)
        elif metric=="memory": score=100 if key.startswith("vm.memory.util") else (70 if "memory utilization" in name and unit=="%" else 0)
        elif metric=="cpu": score=100 if key.startswith("system.cpu.util") else (90 if "cpu utilization" in name and unit=="%" else 0)
        elif metric in ("inbound","outbound"):
            pref="net.if.in[" if metric=="inbound" else "net.if.out["
            if key.startswith(pref) and unit in ("bps","b/s") and not re.search(r"loopback|vrf|bridge",name):
                score=80 if "ether1" in name else (60 if "ether" in name else 30)
        if score: candidates.append((score+(1000 if i["state"]=="0" and int(i.get("lastclock","0"))>0 else 0),i))
    return sorted(candidates,key=lambda q:(-q[0],q[1]["key_"]))[0][1] if candidates else None

def converted(i,m,v):
    x=number(v)
    if x is None: return None
    if m=="latency": return x*1000 if i.get("units","")!="ms" else x
    if m in ("inbound","outbound"): return x/1000
    return x

def latest(i,m,now):
    if not i: return {"value":None,"state":"missing","clock":0}
    clock=int(i.get("lastclock",0)); state="ok"
    if i["state"]!="0": state="unsupported"
    elif not clock: state="waiting"
    elif now-clock> (900 if m in PROTOCOL else 600): state="stale"
    v=converted(i,m,i.get("lastvalue"))
    if v is None and state=="ok": state="waiting"
    return {"value":v if state=="ok" else None,"state":state,"clock":clock,"item":i["name"]}

def interface_status(items,now,snmp):
    """Only SNMP ifOperStatus data; never infer link state from router ICMP."""
    result={}
    for i in items:
        key=i["key_"].lower()
        if not (key.startswith("net.if.status[") and "ifoperstatus" in key): continue
        match=re.search(r"\binterface\s+([^(:]+)",i["name"],re.I)
        if not match: continue
        name=match.group(1).strip()
        if not name or len(name)>80: continue
        clock=int(i.get("lastclock","0")); value=number(i.get("lastvalue"))
        status="unknown"
        if snmp=="up" and str(i["state"])=="0" and clock and now-clock<=4500:
            if value==1: status="up"
            elif value==2 or value in (5,6,7): status="down"
        result[name]={"status":status,"clock":clock}
    return result

def collect(z,span):
    now=int(time.time())
    hosts=z.rpc("host.get",{"output":["hostid","host","name","status"],"filter":{"host":list(NAMES)},"selectInterfaces":["type","available","ip","main"]})
    ids=[h["hostid"] for h in hosts]; byname={h["host"]:h for h in hosts}
    if not ids: raise ApiError("No ISP routers visible to this Zabbix account")
    items=z.rpc("item.get",{"hostids":ids,"filter":{"status":0},"output":["itemid","hostid","name","key_","value_type","units","state","lastvalue","lastclock"]})
    problems=z.rpc("problem.get",{"hostids":ids,"recent":False,"output":["eventid","objectid","name","severity","clock","suppressed"],"sortfield":["eventid"],"sortorder":"DESC"})
    problems.sort(key=lambda p:(int(p["severity"]),int(p["clock"])),reverse=True)
    # Map trigger to hosts, for alert display.
    triggers={}
    if problems:
        ts=z.rpc("trigger.get",{"triggerids":list({p["objectid"] for p in problems}),"output":["triggerid"],"selectHosts":["host"]})
        triggers={t["triggerid"]:", ".join(h["host"] for h in t.get("hosts",[]) if h["host"] in NAMES) for t in ts}
    routers=[]; selected={}; groups={"0":[],"3":[]}; itemids=set()
    for name,ip in NAMES.items():
        h=byname.get(name); own=[i for i in items if h and i["hostid"]==h["hostid"]]
        metrics={}
        for m in METRICS+["ping"]:
            i=item_for(own,m)
            metrics[m]=latest(i,m,now)
            if m in PROTOCOL and EXPECTED[name][m] is None:
                metrics[m]={"value":None,"state":"n/a","clock":0}; continue
            if i and m!="ping":
                selected[(name,m)]=i
                if i["itemid"] not in itemids:
                    groups[i["value_type"]].append(i["itemid"]); itemids.add(i["itemid"])
        snmp=[a for a in (h or {}).get("interfaces",[]) if str(a["type"])=="2"]
        main=next((a for a in snmp if str(a["main"])=="1"),snmp[0] if snmp else {})
        snmpstate={"1":"up","2":"down"}.get(str(main.get("available")),"unknown")
        ping=metrics["ping"]; reach="up" if ping["state"]=="ok" and ping["value"]==1 else ("down" if ping["state"]=="ok" and ping["value"]==0 else "unknown")
        if h and str(h["status"])!="0": reach="unknown"; snmpstate="unknown"
        routers.append({"name":name,"ip":main.get("ip") or ip,"reach":reach,"snmp":snmpstate,"metrics":metrics,"expected":EXPECTED[name],"unsupported":sum(i["state"]!="0" for i in own),"ports":interface_status(own,now,snmpstate)})
    history={}; truncated=False
    for typ,ids2 in groups.items():
        if not ids2: continue
        data=z.rpc("history.get",{"history":int(typ),"itemids":ids2,"time_from":now-span,"time_till":now,"output":["itemid","clock","value"],"sortfield":"clock","sortorder":"DESC","limit":100000})
        if len(data)>=100000: truncated=True
        for p in reversed(data): history.setdefault(p["itemid"],[]).append([int(p["clock"]),p["value"]])
    charts={m:[] for m in METRICS}
    for (name,m),i in selected.items():
        points=[[t,converted(i,m,v)] for t,v in history.get(i["itemid"],[]) if converted(i,m,v) is not None]
        if len(points)>600:
            step=math.ceil(len(points)/599); points=points[::step]+([points[-1]] if points[-1] not in points[::step] else [])
        charts[m].append({"name":name,"item":i["name"],"points":points})
    return {"timestamp":now,"span":span,"routers":routers,"charts":charts,"problems":[{"id":p["eventid"],"name":p["name"],"severity":int(p["severity"]),"clock":int(p["clock"]),"host":triggers.get(p["objectid"],"—"),"suppressed":str(p.get("suppressed"))=="1"} for p in problems[:100]],"problem_count":len(problems) if len(hosts)==len(NAMES) else None,"visible_hosts":len(hosts),"truncated":truncated}

class Monitor:
    def __init__(self,cfg): self.cfg=cfg; self.z=Zabbix(cfg); self.cache={}; self.lock=threading.Lock()
    def data(self,span):
        with self.lock:
            old=self.cache.get(span)
            if old and time.time()-old["timestamp"]<25: return old
            fresh=collect(self.z,span); self.cache[span]=fresh; return fresh

def main():
    import argparse
    p=argparse.ArgumentParser(); p.add_argument("--config",default=str(ROOT/"config.json")); p.add_argument("--check",action="store_true"); args=p.parse_args()
    cfg=json.loads(Path(args.config).read_text())
    monitor=Monitor(cfg)
    if args.check:
        d=monitor.data(3600); print("Zabbix API connected: %s/11 hosts visible" % d["visible_hosts"])
        for r in d["routers"]: print(r["name"],r["reach"],r["snmp"],"metrics:",sum(x["state"]=="ok" for x in r["metrics"].values()))
        if d["visible_hosts"]!=len(NAMES): raise SystemExit(1)
        return
    credential=base64.b64encode(("noc:"+cfg["dashboard_password"]).encode()).decode()
    class Handler(BaseHTTPRequestHandler):
        def reply(self,status,kind,body,challenge=False):
            self.send_response(status); self.send_header("Content-Type",kind); self.send_header("Content-Length",str(len(body)))
            self.send_header("Cache-Control","no-store"); self.send_header("X-Content-Type-Options","nosniff"); self.send_header("X-Frame-Options","DENY")
            self.send_header("Content-Security-Policy","default-src 'self'; script-src 'self'; style-src 'self'; connect-src 'self'; img-src 'self' data:; frame-ancestors 'none'")
            if challenge: self.send_header("WWW-Authenticate",'Basic realm="ISP NOC"')
            self.end_headers(); self.wfile.write(body)
        def do_GET(self):
            token=self.headers.get("Authorization","")
            if not hmac.compare_digest(token.encode(),("Basic "+credential).encode()):
                self.reply(401,"text/plain",b"Authentication required.",True); return
            u=urlsplit(self.path)
            if u.path=="/api/dashboard":
                try:
                    span=int(parse_qs(u.query).get("span",["3600"])[0])
                    if span not in (3600,10800,21600): raise ValueError()
                except ValueError: self.reply(400,"text/plain",b"Invalid range"); return
                try: result=monitor.data(span); self.reply(200,"application/json",json.dumps(result,allow_nan=False).encode())
                except Exception as e:
                    logging.warning("Dashboard read failed: %s",type(e).__name__)
                    msg=str(e) if isinstance(e,ApiError) else "Cannot retrieve Zabbix data. Verify API availability and service logs."
                    self.reply(503,"application/json",json.dumps({"error":msg}).encode())
            elif u.path in ("/","/index.html","/style.css","/dashboard.js"):
                fn={" /":"index.html","/":"index.html","/index.html":"index.html","/style.css":"style.css","/dashboard.js":"dashboard.js"}[u.path]
                kind={"index.html":"text/html; charset=utf-8","style.css":"text/css; charset=utf-8","dashboard.js":"application/javascript; charset=utf-8"}[fn]
                self.reply(200,kind,(ROOT/"static"/fn).read_bytes())
            else: self.reply(404,"text/plain",b"Not found")
        def log_message(self,*args): pass
    server=ThreadingHTTPServer((cfg["bind"],cfg.get("port",8080)),Handler)
    print("NOC dashboard service listening",flush=True); server.serve_forever()
if __name__=="__main__": main()
