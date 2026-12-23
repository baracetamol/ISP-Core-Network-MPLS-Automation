#!/usr/bin/env python3
"""Create new private lab credentials once. No secrets are printed."""
import json, os, secrets, subprocess
from pathlib import Path
from lab_data import HOSTS
os.umask(0o077)
root = Path.home()/".config/isp-lab"
root.mkdir(mode=0o700, parents=True, exist_ok=True)
if root.is_symlink() or root.stat().st_mode & 0o077:
    raise SystemExit("Unsafe config directory permissions")
dest = root/"bootstrap"
dest.mkdir(mode=0o700)   # refuse overwrite
def write(p, data):
    with p.open("x") as f:
        f.write(data)
passwords={h:secrets.token_hex(24) for h in HOSTS}
snmp={h:{"auth":secrets.token_hex(16),"priv":secrets.token_hex(16)} for h in HOSTS}
for host in HOSTS:
    # Router-side values generated from hex only. Run once on a fresh reference router.
    write(dest/(host+".rsc"),f'''# Isolated lab: run from local console after checking identity.
:if ([/system identity get name] != "{host}") do={{ :error "Wrong router" }}
:if ([:len [/user find where name="isp-kit-read"]] != 0) do={{ :error "Account already exists" }}
:if ([:len [/user group find where name="isp-kit-read"]] != 0) do={{ :error "Group already exists" }}
/user group add name=isp-kit-read policy=ssh,read,!local,!telnet,!ftp,!reboot,!write,!policy,!test,!winbox,!password,!web,!sniff,!sensitive,!api,!romon,!rest-api
/user add name=isp-kit-read group=isp-kit-read address=192.168.245.136/32 password="{passwords[host]}"
/ip service set [find where name="ssh"] disabled=no address=192.168.245.136/32
:if ([:len [/snmp community find where name="zabbix-monitor"]] = 0) do={{ /snmp community add name="zabbix-monitor" addresses=192.168.245.146/32 security=private authentication-protocol=SHA1 authentication-password="{snmp[host]['auth']}" encryption-protocol=AES encryption-password="{snmp[host]['priv']}" read-access=yes write-access=no }} else={{ /snmp community set [find where name="zabbix-monitor"] addresses=192.168.245.146/32 security=private authentication-protocol=SHA1 authentication-password="{snmp[host]['auth']}" encryption-protocol=AES encryption-password="{snmp[host]['priv']}" read-access=yes write-access=no }}
/snmp community set [find default=yes] addresses=127.0.0.1/32 read-access=no write-access=no
/snmp set enabled=yes
''')
write(dest/"snmp.json",json.dumps(snmp,indent=2)+"\n")
write(root/"vault-pass",secrets.token_hex(32)+"\n")
# JSON also valid YAML; encrypt before writing persistent vault.
vault_exe=Path(__file__).resolve().parents[1]/"venv/bin/ansible-vault"
plain=dest/"vault.tmp"
try:
    write(plain,json.dumps({"router_passwords":passwords},indent=2))
    subprocess.run([str(vault_exe),"encrypt",str(plain),"--output",str(root/"vault.yml"),"--vault-password-file",str(root/"vault-pass")],check=True,stdout=subprocess.DEVNULL)
finally:
    plain.unlink(missing_ok=True)
# Private bootstrap remains until router import / MON transfer are finished.
print("Created encrypted vault and private per-router bootstrap files in ~/.config/isp-lab/bootstrap.")
