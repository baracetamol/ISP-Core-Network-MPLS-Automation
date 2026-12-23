# V3.0 — Complete Deployment Kit

ISP core MPLS L3VPN, dual upstream connectivity, customer-edge integration and centralized network operations.

## Included

- Isolated final 19-node PNETLab topology (13 CHR routers, two L2 switches, four VPCS), 49 connected interfaces and 26 network segments.
- Final 13 sanitized configuration references and separate observed snapshots, addressing and port map.
- AUTO-SRV Ansible setup, restricted bootstrap credentials, routing-protocol collection, scoped backups and retention schedules for 11 managed routers.
- MON-SRV Zabbix 7.0 reference provisioning, SNMPv3 and read-only NOC dashboard.
- Final technical report and original evidence in the full repository, plus deployment and operator-validation guides.
- The four historical/supporting links in the standalone kit now point directly to their public GitHub locations.

## Validation and limitations

Offline tests cover archive integrity, relative documentation links, topology/port-map agreement, point-to-point addressing, embedded PNETLab import file, text backup integrity and simulated routing counters. The original lab results recorded 11/11 monitored hosts, 11/11 verified scoped backups and later PC1 primary-loss recovery. A separately imported live deployment, all-four-site failover timing and clean backup restoration have not yet been independently performed. See [live validation and sign-off](LIVE-VALIDATION.md). This is a lab reference, not a production certification.

Vendor images, private secrets, live Ubuntu images, binary backups and proprietary licenses are excluded. V0.0–V2.0 remain historical portfolio milestones, and V1.0/V2.0 are not exact frozen historical configurations. No new project license has been granted.
