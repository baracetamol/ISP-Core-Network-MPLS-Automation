# V2.0 — Network Automation & NOC Monitoring

**Retrospective feature milestone — initial seven-router operations scope.**

The lab adds centralized management through AUTO-SRV and MON-SRV and a custom network operations dashboard backed by Zabbix. The initial management group comprises NOC-RTR, BGP-EDGE, BGP-EDGE2, P1, P2, PE1 and PE2.

## Changes from V1.0

- Ansible access using restricted automation accounts and Vault-managed credentials.
- Zabbix host registration, ICMP checks and SNMP-based resource/interface monitoring.
- SNMPv3 for network-device telemetry.
- Live topology and performance charts backed by actual Zabbix data.
- Collection of BGP, OSPF and MPLS LDP counts on the six applicable routers.
- Scheduled routing-protocol monitoring and alert triggers.
- Secure centralized binary backup of the seven-router management group.

## Recorded results

| Check | Observed result |
|---|---|
| Initial device registration | 7/7 |
| Ansible identity verification | 7/7 |
| Routing protocol monitoring items | 16 |
| BGP established endpoints | 14 |
| OSPF Full endpoints | 18 |
| MPLS LDP operational endpoints | 18 |
| Protocol degradation and missing-data triggers | 32 created |
| Secure binary backups | 7/7; checksums verified |

Protocol totals are endpoint counts, not unique adjacencies. Dashboard lines represent observed interface operational states, not independent end-to-end service verification.

## Limitations

At this management milestone, CE1–CE4 were customer service devices but not yet part of the centralized automation/monitoring scope. Full binary restores were not demonstrated. The record does not represent a frozen source tree from the date of the initial seven-router integration.

![V2.0 management scope](topology.png)

## Version files
- [Earlier seven-router dashboard source](dashboard/)
- [Seven-router Ansible inventory and health audit](ansible/)


## Original visual evidence

[Open the complete V2.0 evidence gallery →](evidence/)

### Enhanced live NOC dashboard

![Enhanced live NOC dashboard](evidence/03-noc-topology-and-protocols.webp)

Seven routers available, seven SNMP endpoints, zero active problems, two WAN indicators up, BGP 14/14, OSPF 18/18 and LDP 18/18. Port/link status does not independently prove Internet reachability.

### Native Zabbix monitoring

![Native Zabbix monitoring](evidence/01-zabbix-seven-routers.webp)

Zabbix reports seven available hosts and seven available SNMP endpoints. No active problems visible at capture time.

## Reproduction resources

- [Zabbix and Ansible setup](../../lab-reproduction/docs/ADVANCED-SETUP.md)
- [Seven-router dashboard reference](../../lab-reproduction/monitoring/V2.0-dashboard/)
- [Baseline lab installation](../../lab-reproduction/baseline/INSTALL.md)

- [Final V3.0 network lab](../../lab-reproduction/V3.0/) — later integrated topology and configurations, not a frozen V2.0 snapshot.
