# ISP Core Network - Lab reproduction kit

Companion to the [versioned portfolio](https://github.com/baracetamol/ISP-Core-Network-MPLS-Automation). Intended for isolated, authorized training labs, not production.

| Milestone | Included | Status |
|---|---|---|
| V0.0 | PNETLab topology, 10 RouterOS publication-copy configs, 2 L2 switch configs, 4 VPCS startup examples, IP plan and verification screenshots | Baseline rebuild inputs; import not executed in a new PNETLab instance |
| V1.0 | Dual-upstream architecture, actual failover evidence and verification guide | Later milestone evidence; final network source now available in V3.0, not a frozen V1.0 snapshot |
| V2.0 | Seven-router NOC dashboard, documented Zabbix/Ansible setup | Reference application; configure against your own Zabbix and reachable routers |
| V3.0 | Final 19-node PNETLab topology, 13 router configuration snapshots and import references, eleven-router dashboard, example automation and final report | Network rebuild inputs provided; clean import and full restore not independently performed |

## Start here — latest V3.0

- **[Download V3.0 Complete Deployment Kit (ZIP)](ISP-Core-Network-V3.0-Complete-Deployment-Kit.zip)** — includes the network, server bootstrap, telemetry, and schedules. [Start the deployment runbook](deployment/INSTALL.md).

- [Download V3.0 network lab ZIP](V3.0/ISP-Core-Network-V3.0-Network-Lab.zip)
- [PNETLab import ZIP](V3.0/pnetlab/ISP-Core-Network-V3.0-PNETLab.zip) · [installation guide](V3.0/INSTALL.md) · [router configurations](V3.0/configs/) · [addressing and port map](V3.0/port-map.csv)
- [Verification](V3.0/VERIFY.md) · [publication changes](V3.0/PUBLICATION-CHANGES.md) · [complete V3.0 network source](V3.0/)

The topology and exports were captured from the original final lab. Public copies keep the internal link graph and routing logic, isolate WAN/management attachments, and defer credential setup. Switch/VPCS files are reused baseline examples; original management-server images and Zabbix data are not distributed. A fresh import has not been tested.

## Start here — original V0.0 baseline
1. Read [V0.0 lab installation](baseline/INSTALL.md).
2. Import [the isolated PNETLab topology](baseline/pnetlab/ISP-Core-Network-V0.0.unl).
3. Apply [baseline configurations](baseline/configs/) manually on clean, console-accessible virtual devices and use [VPCS commands](baseline/vpcs.txt).
4. Run the [baseline verification checklist](baseline/VERIFY.md). Compare with [original screenshots](evidence/V0.0/).
5. For subsequent milestones, read [V1.0 failover evidence](evidence/V1.0/verification.md) and [V2.0/V3.0 setup](docs/ADVANCED-SETUP.md).

## Technical evidence
- [Complete version-by-version visual evidence index](evidence/): original screenshots and explanatory captions.
- [V2.0 monitoring gallery](../versions/V2.0/evidence/) · [V3.0 monitoring and CE gallery](../versions/V3.0/evidence/) · [Final terminal acceptance](../versions/V3.0/evidence/acceptance-transcript.md)
- [V0.0 technical screenshots](evidence/V0.0/)
- [V1.0 actual failover terminal capture](evidence/V1.0/controlled-failover.webp)
- [V1.0 visual case study](evidence/V1.0/V1.0-failover-carousel.pdf)
- [V3.0 final technical report (PDF)](docs/ISP-Core-Network-V3-Final-Report.pdf) · [Editable Word report](docs/ISP-Core-Network-V3-Final-Report.docx)
- [V3.0 verification](docs/verification.md)
- [V3.0 operations](docs/operations.md)

The baseline source predates the later 11-managed-router environment, whose two upstream devices are separate from the managed inventory. Later dashboards and Ansible examples are not a full snapshot of the live AUTO-SRV or MON-SRV. Results in the final report come from the original lab, not a new install.

## Safety and dependencies
No operating system images, CHR/IOL binaries, licenses, credentials, binary backups, personal access tokens, Vault files or live secret configuration are distributed. Obtain virtual device images and licenses lawfully. Public-looking upstream documentation prefixes are used only in the simulated lab. Keep the lab isolated; use intentional, authorized upstream NAT only. Never import into existing production routers. No rights to proprietary third-party images are granted.
