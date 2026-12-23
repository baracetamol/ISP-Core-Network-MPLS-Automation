# V3.0 — Advanced ISP Network Operations

The four CE routers were integrated into the centralized management scope while retaining the existing topology and customer VRF segmentation.

## Changes from V2.0

- Restricted CE management reachability and SSH access from AUTO-SRV.
- CE SNMPv3 monitoring from MON-SRV.
- Expanded NOC topology, device inventory and KPIs for eleven managed routers.
- Automatic scoped configuration exports and checksum verification for all eleven routers.
- Daily backup and retention systemd timers.
- Final handover report and sanitized GitHub reference package.

## Final acceptance evidence — 22 December 2026

| Check | Recorded result |
|---|---|
| Managed router inventory | 11/11 |
| Registered Zabbix hosts | 11/11 |
| Final ICMP, CPU, memory and port telemetry audit | 11/11 |
| Daily scoped backup checksums | 11/11 |
| Management route service, backup/retention timers and cron | Active at handover |

The daily exports intentionally exclude sensitive data and the unsupported CALEA export sections. They are scoped configuration exports, not complete disaster-recovery images. Full restoration, offsite backup recovery and wider failover testing remain future work.

See [verification](verification.md) and [operations](operations.md). The repository contains reference code and example inventory plus sanitized final network configuration extracts; it excludes private credentials, raw binary backups and complete server images.

![V3.0 logical topology](topology.png)

## Version files

- **[Download V3.0 Complete Deployment Kit (ZIP)](../../lab-reproduction/ISP-Core-Network-V3.0-Complete-Deployment-Kit.zip)** and [full deployment guide](../../lab-reproduction/deployment/INSTALL.md). Offline-checked reproduction scripts; fresh lab validation remains required.

- [Eleven-router dashboard reference](dashboard/)
- [Ansible example inventory and read-only audit](ansible/)


## Original visual evidence

[Open the complete V3.0 evidence gallery →](evidence/)

### Final live 11-router NOC dashboard

![Final live 11-router NOC dashboard](evidence/01-final-eleven-router-dashboard.webp)

11/11 router availability and 11/11 SNMP status; zero active problems at capture time; CE1–CE4 are present on topology and inventory. WAN state is unknown and several chart series are still partial in this specific capture. The subsequent terminal audit confirmed full telemetry 11/11.

### CE4 management connectivity investigation

![CE4 management connectivity investigation](evidence/02-ce4-arp-troubleshooting.webp)

CE4 and PE2 direct probes timed out and ARP was incomplete during investigation. This records an intermediate failure, not a final health assertion. CE4 later recovered with successful ping from AUTO-SRV.

[Final terminal acceptance excerpts — 11/11 telemetry and backup verification](evidence/acceptance-transcript.md).

## Reproduction resources

- [Lab reproduction kit](../../lab-reproduction/)
- [Advanced setup guide](../../lab-reproduction/docs/ADVANCED-SETUP.md)
- [Eleven-router monitoring reference](../../lab-reproduction/monitoring/V3.0-dashboard/)
- [Scoped backup and read-only automation reference](../../lab-reproduction/automation/)
- [Final technical report (PDF)](../../lab-reproduction/docs/ISP-Core-Network-V3-Final-Report.pdf) · [Editable Word report](../../lab-reproduction/docs/ISP-Core-Network-V3-Final-Report.docx)

### Final network source — 22 December 2026

- [Download V3.0 network lab ZIP](../../lab-reproduction/V3.0/ISP-Core-Network-V3.0-Network-Lab.zip)
- [PNETLab import ZIP](../../lab-reproduction/V3.0/pnetlab/ISP-Core-Network-V3.0-PNETLab.zip) · [installation manual](../../lab-reproduction/V3.0/INSTALL.md)
- [13 router config references](../../lab-reproduction/V3.0/configs/) · [13 sanitized observed snapshots](../../lab-reproduction/V3.0/snapshots/)
- [Port map](../../lab-reproduction/V3.0/port-map.csv) · [addressing](../../lab-reproduction/V3.0/addressing.csv) · [publication changes](../../lab-reproduction/V3.0/PUBLICATION-CHANGES.md)

Included are 19 PNETLab nodes, 26 network segments and 49 connected interfaces. All 13 router identities match the final topology; the supplied manifest verifies the 11 managed-router exports and scope file. The two upstream exports were supplied separately. The setup is isolated by default and requires manual credential, management VM and authorized upstream configuration. A new deployment has not been executed; the report records original lab results. The switch/VPCS files are baseline examples and Linux/Zabbix components remain reference source rather than full server images.

- [V3.0 release notes](../../lab-reproduction/deployment/RELEASE-NOTES.md) · [Live validation and recovery sign-off](../../lab-reproduction/deployment/LIVE-VALIDATION.md).
