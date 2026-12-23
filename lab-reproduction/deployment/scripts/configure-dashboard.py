#!/usr/bin/env python3
"""Generate private dashboard settings from separately provisioned read-only API token."""
import json,os,secrets
from pathlib import Path
os.umask(0o077)
cfg=Path.home()/".config/isp-lab"
token=cfg/"dashboard-token"
if token.stat().st_mode & 0o077: raise SystemExit("Insecure token file")
t=token.read_text().strip()
if not t: raise SystemExit("Empty token")
with (cfg/"dashboard.json").open("x") as f:
    json.dump({"api_url":"http://127.0.0.1:8081/api_jsonrpc.php","api_token":t,"dashboard_password":secrets.token_hex(24),"bind":"127.0.0.1","port":8080},f,indent=2)
print("Dashboard configured; view password locally in protected dashboard.json. Do not share.")
