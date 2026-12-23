#!/usr/bin/env bash
set -euo pipefail
umask 077
home="$HOME/.local/share/isp-lab"
root="$HOME/.local/state/isp-lab/backups"
mkdir -p "$root"
chmod 700 "$root"
exec 9>"$root/.lock"
flock -n 9 || { echo "Backup/retention already running"; exit 1; }
backup=$(mktemp -d "$root/$(date -u +%Y%m%d-%H%M%S)-XXXXXX")
"$home/scripts/ansible-run.sh" "$home/playbooks/scoped_export.yml" -e "backup_dir=$backup"
python3 "$home/verify_exports.py" "$backup"
(cd "$backup" && sha256sum -c SHA256SUMS && test -f .complete)
echo "Verified backup directory: $backup"
