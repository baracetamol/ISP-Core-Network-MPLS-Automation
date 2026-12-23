#!/usr/bin/env bash
set -euo pipefail
umask 077
home="$HOME/.local/share/isp-lab"
cfg="$HOME/.config/isp-lab"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
"$home/scripts/ansible-run.sh" "$home/playbooks/protocol_audit.yml" -e "collection_dir=$tmp"
# Dedicated SSH alias must be configured and host key verified first.
ssh -o BatchMode=yes -o StrictHostKeyChecking=yes -o ExitOnForwardFailure=yes -o ConnectTimeout=8 -S "$tmp/control" -M -fNT -L 127.0.0.1:18081:127.0.0.1:8081 isp-mon
trap 'ssh -S "$tmp/control" -O exit isp-mon >/dev/null 2>&1 || true; rm -rf -- "$tmp"' EXIT
python3 "$home/scripts/collect-protocols.py" "$tmp" --token-file "$cfg/collector-token"
