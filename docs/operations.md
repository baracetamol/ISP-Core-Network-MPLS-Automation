# Operations and handover

## Lab roles

- AUTO-SRV: Ansible inventory, dedicated deployment account, encrypted vault, automated backup routines and reports.
- MON-SRV: Zabbix server, SNMPv3 polls, read-only NOC dashboard.
- NOC-RTR: Management transit to the ISP infrastructure.
- CE1–CE4: Customer-edge management over restricted routed paths; VRF-A for CE1/CE3, VRF-B for CE2/CE4.

## Observed schedules

| Task | Schedule |
|---|---|
| Protocol collection | Every 5 minutes |
| Daily scoped configuration backup | 02:00 EAT |
| Backup retention | 03:30 EAT |

On AUTO-SRV, verify the existing deployment (units and paths are not installed by this repository):

```bash
cd ~/network-automation
ansible managed_routers --list-hosts
systemctl is-active isp-daily-backup.timer isp-backup-retention.timer ce-management-routes.service cron.service
systemctl list-timers isp-daily-backup.timer isp-backup-retention.timer --all
LATEST=$(ls -dt backups/daily-v2/*/ | head -n 1)
test -f "$LATEST/.complete" && (cd "$LATEST" && sha256sum -c SHA256SUMS)
```

Ansible collection counters are device endpoint counts, not unique adjacencies. The active Internet path cannot be inferred from SNMP port state alone.

## Security checklist before publication

- Never publish the real Vault, Vault password, SNMP passphrases, Zabbix tokens, API configuration, real router exports or binary backups.
- Keep deployment and monitoring identities separate and scoped to the authorized management sources.
- Use independently verified SSH host keys.
- Keep this dashboard on a trusted lab network; production access requires HTTPS, least-privilege access and further hardening.
- Review every staged file before committing. Rotate any credential that has been disclosed.
- Test restoration in an isolated lab and maintain an encrypted off-host backup.
