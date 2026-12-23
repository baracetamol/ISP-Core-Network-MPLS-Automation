# V3.0 Complete Deployment Kit

A clean-room, credential-free deployment companion for the captured ISP MPLS L3VPN network. The original final lab had 19 PNETLab nodes (13 CHR, 2 IOL, 4 VPCS), two external Ubuntu servers and 11 managed routers. This kit packages the topology, addressing, router configuration references, Ansible bootstrap, Zabbix server setup, protocol collection, telemetry dashboard and scheduled configuration backups.

**Start with [INSTALL.md](INSTALL.md).** See [network import](../V3.0/INSTALL.md), [verification](../V3.0/VERIFY.md), [controlled failover](FAILOVER.md) and [deployment acceptance](ACCEPTANCE.md), [live validation and recovery sign-off](LIVE-VALIDATION.md), and [release notes](RELEASE-NOTES.md).

| Stage | Software / source |
|---|---|
| PNETLab | Original V3.0 isolated topology and 13 sanitized configuration references |
| AUTO-SRV | Ubuntu, Ansible, independent SSH key enrollment, per-router vaulted credentials |
| MON-SRV | Ubuntu, Docker Compose Zabbix 7.0 LTS/PostgreSQL reference, SNMPv3 |
| Operations | 16 routing-protocol counters, 32 trigger definitions, live dashboard, telemetry audit |
| Backups | 11 scoped text exports, checked identity and SHA-256, daily 02:00 EAT, 30-day retention at 03:30 EAT |

The new scripts are reproduction implementations, **not the exact live AUTO-SRV/MON-SRV files**. The network configuration extracts and published evidence come from the original lab. Offline validation is documented in [ACCEPTANCE.md](ACCEPTANCE.md). Full new PNETLab import, container deployment, actual SNMP discovery, live routing collection and restoration remain to be performed by the lab operator. No vendor images, software licenses, passwords, tokens, VM images, database snapshots or binary backups are included. No additional project license has been granted.
