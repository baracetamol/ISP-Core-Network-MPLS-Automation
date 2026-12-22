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

No full historical router configuration archive or actual V0/V1 source tree is provided. Version-specific documentation reflects the supplied validation records rather than manufactured chronological tags.
