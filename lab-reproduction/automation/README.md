# Ansible examples - authorized lab only

For full V3.0 bootstrap, schedules, and protocol collection, follow the [deployment runbook](../deployment/INSTALL.md). Use the inventory and read-only health audit. The scoped export workflow is a new reference implementation, not the original AUTO-SRV script. It reads state only, and assumes management reachability and restricted credentials are configured.

    python3 -m venv .venv
    source .venv/bin/activate
    pip install ansible paramiko
    ansible-galaxy collection install -r requirements.yml
    cp inventory.example.ini inventory.ini

Edit inventory.ini privately. Independently verify SSH host keys. Create an encrypted local Vault using ansible-vault create vault.yml and define ansible_password there, not in shell history. Set ansible_user in the inventory to the restricted account. Never publish these credentials or Vault data.

    ansible-playbook -i inventory.ini playbooks/health_audit.yml -e @vault.yml --ask-vault-pass

## Scoped configuration export

    umask 077
    OUT="$(mktemp -d "$HOME/isp-scoped-backup.XXXXXXXX")"
    ansible-playbook -i inventory.ini playbooks/scoped_export.yml -e @vault.yml --ask-vault-pass -e "backup_dir=$OUT" &&
      python3 verify_exports.py "$OUT"

The validator requires 11 expected identities, a RouterOS header, IP-address section, matching identity and a completion marker. It rejects unexpected export errors and pager/control codes. The only tolerated export errors are the two CALEA sections observed in the original lab, explicitly outside this scoped export. SHA256SUMS and .complete are written only after validation. This is not a proof of semantic completeness or successful disaster recovery. Do not publish generated raw exports or binary backups, even if successfully verified.

Only schedule after a successful manual run using a private restricted Vault-password mechanism. Configure a systemd service which uses a unique directory per run and propagates failure, then a timer. Original observed backup schedule: 02:00 EAT and retention 03:30 EAT. The deployment kit provides opt-in timers and conservative retention. This standalone reference does not install them.
