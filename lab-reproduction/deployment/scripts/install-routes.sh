#!/usr/bin/env bash
set -euo pipefail
[[ $EUID == 0 && $# == 2 ]] || { echo "Usage: sudo install-routes.sh INTERFACE LAB_IP"; exit 1; }
here=$(cd "$(dirname "$0")" && pwd)
"$here/setup-routes.sh" "$@"
install -m 0755 "$here/setup-routes.sh" /usr/local/sbin/isp-lab-routes
cat > /etc/systemd/system/isp-lab-management-routes.service <<EOF
[Unit]
Description=Isolated ISP lab management routes
Wants=network-online.target
After=network-online.target
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/isp-lab-routes $1 $2
RemainAfterExit=yes
[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable --now isp-lab-management-routes.service
