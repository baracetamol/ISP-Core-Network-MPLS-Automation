#!/usr/bin/env python3
"""Parse RouterOS detail output; unknown syntax fails the entire batch rather than inventing health."""
import argparse,json,re,time
from pathlib import Path
from lab_data import EXPECTED,KEYS
from zbx import Zabbix
def parse(proto,data):
    if re.search(r"(?im)^\s*(?:failure:|bad command|syntax error|expected end|not enough permissions|input does not match)",data):
        raise ValueError("Router command failed")
    if "-- [Q" in data or "\x1b" in data: raise ValueError("Paging/control sequence")
    if proto=="ospf":
        lines=re.findall(r"(?im)^\s*\d+\s+(?:[A-Z]+\s+)?(?:area|instance|address|router-id)=",data)
        states=re.findall(r"(?i)\bstate=(?:\"([^\"]+)\"|([^\s]+))",data)
        if not lines or len(lines)!=len(states): raise ValueError("Unknown/empty OSPF format")
        return sum((a or b).lower()=="full" for a,b in states)
    flag,word=("E","established") if proto=="bgp" else ("O","operational")
    if not re.search(r"(?im)^Flags:.*\b"+flag+r"\s*-\s*"+word,data):
        # LDP sometimes wraps the flag legend on multiple lines.
        if not re.search(r"(?m)^Flags:",data) or not re.search(r"\b"+flag+r"\s*-\s*"+word,data,re.I):
            raise ValueError("Unrecognized flag legend")
    rows=re.findall(r"(?m)^\s*\d+\s+(?:([A-Za-z]+)\s+)?[a-zA-Z.][\w.-]*=",data)
    if not rows: raise ValueError("No recognizable rows; inspect empty/down format manually")
    return sum(flag in flags for flags in rows)
def build(root):
    out=[]
    for h,expected in EXPECTED.items():
        raw=json.loads((root/(h+".json")).read_text())
        protos=["ospf","ldp"]+(["bgp"] if expected["bgp"] is not None else [])
        if len(raw)!=len(protos): raise ValueError("Wrong command result count")
        for proto,data in zip(protos,raw):
            out.append({"host":h,"key":KEYS[proto],"value":str(parse(proto,data)),"clock":int(time.time())})
    return out
def main():
    p=argparse.ArgumentParser()
    p.add_argument("directory",type=Path);p.add_argument("--token-file");p.add_argument("--url",default="http://127.0.0.1:18081/api_jsonrpc.php")
    a=p.parse_args()
    values=build(a.directory)
    assert len(values)==16
    if a.token_file:
        z=Zabbix(a.url,a.token_file)
        r=z.rpc("history.push",values)
        if len(r.get("data",[]))!=len(values) or any(x.get("error") or not x.get("itemid") for x in r["data"]):
            raise SystemExit("Zabbix did not accept complete protocol batch; inspect item/role permissions")
        print("Zabbix accepted all 16 protocol observations")
    else:
        for x in values: print(x["host"],x["key"],x["value"])
if __name__=="__main__": main()
