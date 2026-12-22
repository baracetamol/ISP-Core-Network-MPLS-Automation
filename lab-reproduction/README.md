# ISP Core Network - Lab reproduction kit

Companion to the [versioned portfolio](https://github.com/baracetamol/ISP-Core-Network-MPLS-Automation). Intended for isolated, authorized training labs, not production.

| Milestone | Included | Status |
|---|---|---|
| V0.0 | PNETLab topology, 10 RouterOS publication-copy configs, 2 L2 switch configs, 4 VPCS startup examples, IP plan and verification screenshots | Baseline rebuild inputs; import not executed in a new PNETLab instance |
| V1.0 | Dual-upstream architecture, actual failover evidence and verification guide | Later milestone evidence; final dual-upstream topology and router exports still needed |
| V2.0 | Seven-router NOC dashboard, documented Zabbix/Ansible setup | Reference application; configure against your own Zabbix and reachable routers |
| V3.0 | Eleven-router dashboard, example Ansible audit and scoped export workflow, final technical report | Reference operations kit; latest 13 router configurations and final topology still needed |

## Start here
1. Read [V0.0 lab installation](baseline/INSTALL.md).
2. Import [the isolated PNETLab topology](baseline/pnetlab/ISP-Core-Network-V0.0.unl).
3. Apply [baseline configurations](baseline/configs/) manually on clean, console-accessible virtual devices and use [VPCS commands](baseline/vpcs.txt).
4. Run the [baseline verification checklist](baseline/VERIFY.md). Compare with [original screenshots](evidence/V0.0/).
5. For subsequent milestones, read [V1.0 failover evidence](evidence/V1.0/verification.md) and [V2.0/V3.0 setup](docs/ADVANCED-SETUP.md).

## Technical evidence
- [V0.0 technical screenshots](evidence/V0.0/)
- [V1.0 actual failover terminal capture](evidence/V1.0/controlled-failover.webp)
- [V1.0 visual case study](evidence/V1.0/V1.0-failover-carousel.pdf)
- [V3.0 final report](docs/ISP-Core-Network-V3-Final-Report.docx)
- [V3.0 verification](docs/verification.md)
- [V3.0 operations](docs/operations.md)

The baseline source predates the later 11-managed-router environment, whose two upstream devices are separate from the managed inventory. Later dashboards and Ansible examples are not a full snapshot of the live AUTO-SRV or MON-SRV. Results in the final report come from the original lab, not a new install.

## Safety and dependencies
No operating system images, CHR/IOL binaries, licenses, credentials, binary backups, personal access tokens, Vault files or live secret configuration are distributed. Obtain virtual device images and licenses lawfully. Public-looking upstream documentation prefixes are used only in the simulated lab. Keep the lab isolated; use intentional, authorized upstream NAT only. Never import into existing production routers. No rights to proprietary third-party images are granted.
