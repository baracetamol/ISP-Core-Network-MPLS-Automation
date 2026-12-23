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

**[Download V3.0 Complete Deployment Kit (ZIP)](lab-reproduction/ISP-Core-Network-V3.0-Complete-Deployment-Kit.zip)** · [Full deployment runbook](lab-reproduction/deployment/INSTALL.md) · [Acceptance checklist](lab-reproduction/deployment/ACCEPTANCE.md) · [Release notes](lab-reproduction/deployment/RELEASE-NOTES.md) · [Live recovery and failover sign-off](lab-reproduction/deployment/LIVE-VALIDATION.md).

Includes the final PNETLab topology, 13 router configuration references, Ansible setup for AUTO-SRV, Zabbix provisioning for MON-SRV, routing-protocol collection, dashboard, and daily backup/retention services. New scripts are reproduction references checked offline, not a live server clone or independently validated fresh deployment.

**[Download the complete public repository (ZIP)](https://github.com/baracetamol/ISP-Core-Network-MPLS-Automation/archive/refs/heads/main.zip)** · **[Open the lab reproduction kit](lab-reproduction/)**

The kit provides both the original single-upstream baseline and the final dual-upstream V3.0 network inputs, plus the documentation and reference applications for centralized operations.

**[Download V3.0 network lab ZIP](lab-reproduction/V3.0/ISP-Core-Network-V3.0-Network-Lab.zip)** · [V3.0 PNETLab import ZIP](lab-reproduction/V3.0/pnetlab/ISP-Core-Network-V3.0-PNETLab.zip) · [V3.0 setup guide](lab-reproduction/V3.0/INSTALL.md) · [13 router configs](lab-reproduction/V3.0/configs/).

The final PNETLab export has 19 virtual devices, including 13 routers (11 managed and two simulated upstreams), 2 switches and 4 PCs. It retains all 49 connected interfaces and 26 network segments, with the external attachments isolated by default. The two Ubuntu management servers are provisioned separately.

- [V0.0 PNETLab import package](lab-reproduction/baseline/pnetlab/ISP-Core-Network-V0.0-PNETLab.zip) — isolated lab topology.
- [V0.0 installation and addressing](lab-reproduction/baseline/INSTALL.md) · [Router and switch configs](lab-reproduction/baseline/configs/) · [Validation checklist](lab-reproduction/baseline/VERIFY.md).
- [V1.0 failover verification and evidence](lab-reproduction/evidence/V1.0/).
- [V2.0/V3.0 Zabbix and Ansible setup](lab-reproduction/docs/ADVANCED-SETUP.md) · [Automation reference](lab-reproduction/automation/) · [NOC dashboards](lab-reproduction/monitoring/).
- [V3.0 final technical report (PDF)](lab-reproduction/docs/ISP-Core-Network-V3-Final-Report.pdf) · [Editable Word report](lab-reproduction/docs/ISP-Core-Network-V3-Final-Report.docx) · [Evidence](lab-reproduction/evidence/) · [File checksums](lab-reproduction/SHA256SUMS).

**Reproduction scope:** V0.0 and V3.0 now include sanitized topology and router configuration inputs. The V3.0 source is the 22 December 2026 final lab export, with all 11 scoped managed-router checksums verified and two separately supplied upstream exports. V1.0 and V2.0 remain documented milestone records, not frozen historical source trees. A clean installation and full restore have not been independently executed. The V3.0 import references isolate external connections, defer credential setup and scheduled jobs, and reuse baseline switch/PC examples. See [publication changes](lab-reproduction/V3.0/PUBLICATION-CHANGES.md). No licensed device images, passwords, original Ubuntu VM images or full private server configurations are distributed.

## Visual evidence — original lab screenshots

Every version now has its own `evidence/` gallery, with full-resolution screenshots and captions showing the actual test results.

| Version | Original screenshot gallery | Evidence |
|---|---|---|
| V0.0 | [View 7 screenshots](versions/V0.0/evidence/) | PNETLab, OSPF/LDP, VRFs, VPN routing, NAT, recovery |
| V1.0 | [View 3 screenshots](versions/V1.0/evidence/) | Dual-ISP controlled failure, alarm and earlier restoration |
| V2.0 | [View 3 screenshots](versions/V2.0/evidence/) | Zabbix and live seven-router NOC dashboards |
| V3.0 | [View 4 screenshots](versions/V3.0/evidence/) | Eleven-router NOC, CE integration and troubleshooting |

### V3.0 live NOC — 11 managed routers

![Original V3.0 dashboard showing 11 routers](versions/V3.0/evidence/01-final-eleven-router-dashboard.webp)

The dashboard capture shows 11/11 availability and SNMP. Some graphs are partial and WAN state is unknown in this capture; [subsequent final terminal checks](versions/V3.0/evidence/acceptance-transcript.md) establish 11/11 full telemetry and validated scoped backups.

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

The reproduction kit now includes both sanitized baseline publication copies and the final V3.0 topology and 13 router exports. Version-specific documentation reflects the supplied validation records rather than manufactured chronological tags.
