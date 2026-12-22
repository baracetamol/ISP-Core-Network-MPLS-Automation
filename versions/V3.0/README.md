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

See [verification](verification.md) and [operations](operations.md). The repository contains reference code and example inventory, not full private live-router configurations.

![V3.0 logical topology](topology.png)

## Version files

- [Eleven-router dashboard reference](dashboard/)
- [Ansible example inventory and read-only audit](ansible/)

## Reproduction resources

- [Lab reproduction kit](../../lab-reproduction/)
- [Advanced setup guide](../../lab-reproduction/docs/ADVANCED-SETUP.md)
- [Eleven-router monitoring reference](../../lab-reproduction/monitoring/V3.0-dashboard/)
- [Scoped backup and read-only automation reference](../../lab-reproduction/automation/)
- [Final technical report (Word)](../../lab-reproduction/docs/ISP-Core-Network-V3-Final-Report.docx)

A complete fresh V3.0 build still requires the latest 11 managed-router exports, two upstream-router exports and final topology. The report records original lab results; it is not a new deployment test.
