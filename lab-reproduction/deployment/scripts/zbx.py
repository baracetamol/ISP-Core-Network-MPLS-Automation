"""Minimal Zabbix JSON-RPC over loopback or HTTPS; never log secrets."""
import json
from urllib.request import Request, urlopen
from urllib.parse import urlparse
from pathlib import Path
class Zabbix:
    def __init__(self, url, token_path):
        u=urlparse(url)
        if u.scheme not in ("http","https") or (u.scheme=="http" and u.hostname not in ("localhost","127.0.0.1","::1")):
            raise ValueError("Use HTTPS or a local SSH tunnel")
        p=Path(token_path)
        if not p.is_file() or p.stat().st_mode & 0o077: raise ValueError("Token file must be private")
        self.url=url
        self.token=p.read_text().strip()
        if not self.token: raise ValueError("Empty token")
    def rpc(self,method,params):
        req=Request(self.url,data=json.dumps({"jsonrpc":"2.0","id":1,"method":method,"params":params}).encode(),
                    headers={"Content-Type":"application/json-rpc","Authorization":"Bearer "+self.token})
        with urlopen(req,timeout=25) as r: result=json.load(r)
        if "error" in result: raise RuntimeError("Zabbix rejected "+method+"; review permissions/version/configuration")
        return result["result"]
