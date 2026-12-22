# ISP Core Network — MPLS, Automation & Monitoring

A service-provider networking portfolio built with MikroTik CHR, PNETLab, Ansible, Zabbix and a custom Python/JavaScript NOC dashboard. The project evolved from a baseline MPLS L3VPN lab into dual-upstream resilience and centralized network operations covering eleven managed routers.

## Project versions

| Version | Engineering milestone | Open |
|---|---|---|
| V0.0 | ISP core, MPLS L3VPN and isolated customer VPNs | [V0.0 — Foundation](versions/V0.0/) |
| V1.0 | Dual ISP and network resilience | [V1.0 — Failover](versions/V1.0/) |
| V2.0 | Network automation and seven-router NOC monitoring | [V2.0 — Automation](versions/V2.0/) |
| V3.0 | Customer edge integration and scheduled backups | [V3.0 — Advanced operations](versions/V3.0/) |

Each version has its own README and architecture/evidence. The version folders organize the engineering milestones retrospectively; they are not claims of old Git commits. V0 and V1 contain documented design and validation, V2 includes the retained seven-router dashboard reference, and V3 contains the reconstructed eleven-router dashboard and example automation source. The root's original V3 reference files remain available.

## Download and reproduce the lab

**[Download the complete public repository (ZIP)](https://github.com/baracetamol/ISP-Core-Network-MPLS-Automation/archive/refs/heads/main.zip)** · **[Open the lab reproduction kit](lab-reproduction/)**

The kit provides a practical starting point for an isolated PNETLab environment, plus the documentation and reference applications for the later milestones.

- [V0.0 PNETLab import package](lab-reproduction/baseline/pnetlab/ISP-Core-Network-V0.0-PNETLab.zip) — isolated lab topology.
- [V0.0 installation and addressing](lab-reproduction/baseline/INSTALL.md) · [Router and switch configs](lab-reproduction/baseline/configs/) · [Validation checklist](lab-reproduction/baseline/VERIFY.md).
- [V1.0 failover verification and evidence](lab-reproduction/evidence/V1.0/).
- [V2.0/V3.0 Zabbix and Ansible setup](lab-reproduction/docs/ADVANCED-SETUP.md) · [Automation reference](lab-reproduction/automation/) · [NOC dashboards](lab-reproduction/monitoring/).
- [V3.0 final technical report (Word)](lab-reproduction/docs/ISP-Core-Network-V3-Final-Report.docx) · [Evidence](lab-reproduction/evidence/) · [File checksums](lab-reproduction/SHA256SUMS).

**Reproduction scope:** V0.0 includes sanitized baseline configurations and topology; a fresh lab import has not been independently executed. V1.0–V3.0 include recorded evidence and reference code, not complete historical deployable snapshots. The latest dual-upstream topology and 13 router exports (11 managed routers plus two upstreams) are still required for a complete V3.0 rebuild. No licensed device images, passwords or live private configuration are distributed.

## Latest architecture — V3.0

![Logical network architecture](docs/topology.png)

- Dual upstream connectivity via BGP-EDGE and BGP-EDGE2.
- Redundant OSPF/MPLS LDP core.
- MP-BGP VPNv4 and separate customer VRFs.
- Four customer edges, centralized device management and live telemetry.
- Ansible automation, Zabbix and scheduled scoped configuration backups.

## Final verified results

| Metric | Result |
|---|---:|
| Centralized inventory | 11/11 |
| Final full telemetry audit | 11/11 |
| Established BGP session endpoints | 14/14 |
| Full OSPF neighbor endpoints | 18/18 |
| Operational MPLS LDP endpoints | 18/18 |
| Daily scoped backup / SHA-256 verification | 11/11 |
| Routing-protocol triggers created | 32 |

An earlier failover test exposed default-route loss; later testing showed PC1 customer connectivity recovery after correction. Full all-site failover timing and an actual backup restoration were not established. This is a validated lab and portfolio—not a production deployment.

## Latest reference code

- [NOC dashboard](dashboard/)
- [Ansible inventory and health audit](ansible/)
- [Operational notes](docs/operations.md)
- [Verification record](docs/verification.md)

To run the latest reference dashboard on an authorized test host, create a local config.json from dashboard/config.example.json, use a least-privilege Zabbix token, set a unique dashboard password, restrict access, and run `python3 app.py --check` from the dashboard folder before starting the service. Do not commit any local credentials, production exports, Vault material or binary backups.

The reproduction kit now includes sanitized baseline publication copies. Version-specific documentation reflects the supplied validation records rather than manufactured chronological tags; complete later-stage router configuration snapshots remain unavailable.
