#!/usr/bin/env bash
set -euo pipefail
umask 077
[[ $EUID != 0 ]] || { echo "Run as the dedicated Ubuntu lab user"; exit 1; }
here=$(cd "$(dirname "$0")/../.." && pwd)
dest="$HOME/.local/share/isp-lab-mon"
cfg="$HOME/.config/isp-lab"
[[ ! -e $dest ]] || { echo "Installation directory exists; review before upgrade"; exit 1; }
docker compose version
mkdir -p "$dest" "$cfg" "$HOME/.config/systemd/user"
chmod 700 "$dest" "$cfg"
cp -a "$here/monitoring/V3.0-dashboard" "$dest/dashboard"
cp -a "$here/deployment/scripts" "$dest/"
cp "$here/deployment/compose.yml" "$dest/"
python3 - "$dest/.env" <<'PY'
import os,secrets,sys
os.umask(0o077)
with open(sys.argv[1],"x") as f: f.write("DB_PASSWORD="+secrets.token_hex(32)+"\n")
PY
cp "$here/deployment/systemd/isp-lab-dashboard.service" "$HOME/.config/systemd/user/"
systemctl --user daemon-reload
cd "$dest"
docker compose up -d
echo "Zabbix launching on loopback port 8081: use SSH tunnel, change default admin password immediately."
