# ISP Core Network V3.0 — Network Lab

The final dual-upstream network source, captured from the author's working lab on 22 December 2026, is now available. This is an isolated reproduction package, not a clone of the live hosts or a production deployment.

## Downloads and setup

- [PNETLab import ZIP](pnetlab/ISP-Core-Network-V3.0-PNETLab.zip) and [standalone UNL](pnetlab/ISP-Core-Network-V3.0.unl).
- [Installation guide](INSTALL.md) and [verification checklist](VERIFY.md).
- [13 lab router configuration references](configs/) and [13 sanitized observed configuration snapshots](snapshots/).
- [Interface/port map](port-map.csv) (49 connected interfaces), [IP addressing](addressing.csv) (46 static router addresses), [access-layer examples](access/).
- [Publication and import changes](PUBLICATION-CHANGES.md), [integrity manifest](SHA256SUMS).

## Devices and services

| Role | Devices |
|---|---|
| Simulated upstream | ISP (ISP1), ISP2 |
| Provider border | BGP-EDGE, BGP-EDGE2 |
| MPLS core | P1, P2 |
| Service edge | PE1, PE2 |
| Customer edge | CE1, CE2, CE3, CE4 |
| NOC transit | NOC-RTR |
| Access and clients | SW1, SW2; PC1–PC4 |

19 PNETLab nodes: 13 MikroTik CHR routers, 2 Cisco IOL L2 switches, 4 VPCS hosts. The original 26 network segments and 49 interface-to-segment connections are retained. The 13 routers include 11 monitored/managed and two simulated upstream routers. Provider AS 65000; upstream AS 65001 and AS 65002. The two external Ubuntu management hosts are separate from the PNETLab node count.

## Full portfolio and operations

[Complete repository ZIP](https://github.com/baracetamol/ISP-Core-Network-MPLS-Automation/archive/refs/heads/main.zip) includes V0.0–V3.0, the NOC dashboard, Ansible references, technical report and recorded evidence. See the [advanced operations guide](https://github.com/baracetamol/ISP-Core-Network-MPLS-Automation/blob/main/lab-reproduction/docs/ADVANCED-SETUP.md) and [automation reference](https://github.com/baracetamol/ISP-Core-Network-MPLS-Automation/tree/main/lab-reproduction/automation).

The scoped managed-router exports were checked against the supplied SHA-256 manifest before processing; both upstream text exports and the final topology were supplied separately. For portability and safety, the public package clears share credentials, isolates external links, replaces synthetic virtual MAC/UUID identities, removes local SNMP credentials and legacy jobs from import references, and leaves health-check schedulers disabled for controlled bring-up. Original routing logic is retained. Read the publication changes for exact differences. Switch/PC startup examples are reused from the baseline, not final live exports.

No new end-to-end import or restore was performed. Recreate server credentials, Zabbix items and templates, and Linux services using your own isolated environment; the published management software is reference source, not an image of AUTO-SRV/MON-SRV.
