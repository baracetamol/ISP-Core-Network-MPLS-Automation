#!/usr/bin/env bash
set -euo pipefail
umask 077
[[ $EUID != 0 ]] || { echo "Run as the dedicated Ubuntu lab user, not root"; exit 1; }
here=$(cd "$(dirname "$0")/../.." && pwd)
dest="$HOME/.local/share/isp-lab"
[[ ! -e $dest ]] || { echo "Installation directory already exists; review before upgrading"; exit 1; }
mkdir -p "$dest" "$HOME/.config/isp-lab" "$HOME/.config/systemd/user"
chmod 700 "$dest" "$HOME/.config/isp-lab"
cp -a "$here/automation/." "$dest/"
cp -a "$here/deployment/scripts" "$dest/"
python3 -m venv "$dest/venv"
"$dest/venv/bin/pip" install 'ansible-core==2.18.*' 'paramiko>=3.4,<5'
"$dest/venv/bin/ansible-galaxy" collection install -r "$dest/requirements.yml" -p "$dest/collections"
sed 's/ansible_user=automation-deploy/ansible_user=isp-kit-read/' "$dest/inventory.example.ini" > "$dest/inventory.ini"
cp "$here/deployment/systemd/"isp-lab-{backup,retention,protocol}.{service,timer} "$HOME/.config/systemd/user/"
systemctl --user daemon-reload
echo "Installed AUTO-SRV scripts. Generate credentials, enroll SSH keys, and test before enabling timers."
