# V0.0 — ISP Core Network & MPLS L3VPN

**Baseline implementation — 13 December 2026 (documented validation date).**

The initial lab uses MikroTik CHR RouterOS 7.6, PNETLab, Cisco Layer 2 access switches and VPCS. A single upstream ISP (AS 65001) connects to the provider border (AS 65000). The provider uses redundant P1/P2 paths, OSPF area 0, MPLS LDP and MP-BGP VPNv4 between the border and PE1/PE2. This supports two customer VRFs, four sites, centralized Internet access and controlled customer isolation.

![Baseline logical topology](v0-topology.png)

## Scope

- 10 routers, 2 Layer 2 switches and 4 PCs.
- 7 provider OSPF adjacencies and 7 LDP peerings.
- 4 BGP peerings: 1 external and 3 VPNv4 internal peerings.
- VRF-A and VRF-B, with separate route targets and customer forwarding paths.
- Static PE–CE routing, centralized source NAT and return-path routing marks.
- Tested core-path redundancy and ingress filtering.

## Recorded validation

| Test | Result |
|---|---|
| Customer Internet ICMP, CE and PC tests | 100/100 successful |
| Customer gateway and same-VPN ICMP | 40/40 replies |
| Cross-customer CE/PC probes | 80/80 attempts without replies |
| P1 isolation, after alternate path selected | 20/20 customer pings |
| P2 isolation, after alternate path selected | 20/20 customer pings |

Source: the 13 December 2026 technical implementation report (document revision 2.0) and contemporaneous portfolio presentation. Report revision numbers are distinct from the project milestone labels.

## Limitations at this milestone

The upstream ISP and BGP-EDGE were single points of failure. Dual ISP failover was not implemented. Tests after path selection did not establish transition packet loss or exact convergence time. DNS, applications, throughput and backup restoration were not independently validated.

The [lab reproduction kit](../../lab-reproduction/) now includes sanitized baseline source inputs for a new isolated lab. The publication copies are not an exact frozen historical archive; a fresh PNETLab import has not been independently executed.


## Original visual evidence

[Open the complete V0.0 evidence gallery →](evidence/)

### Original PNETLab topology

![Original PNETLab topology](evidence/01-PNETLab-Topology.png)

Baseline running-lab layout: upstream, core, service edge and customers.

### OSPF and MPLS LDP

![OSPF and MPLS LDP](evidence/02-P1-OSPF-LDP.png)

P1 routing and label-distribution neighbor state.

## Version files
- [Baseline link addressing](addressing.csv)
- [Customer VPN service design](services.md)

## Rebuild V0.0

- [PNETLab import ZIP](../../lab-reproduction/baseline/pnetlab/ISP-Core-Network-V0.0-PNETLab.zip)
- [Installation guide](../../lab-reproduction/baseline/INSTALL.md)
- [Router and switch configuration files](../../lab-reproduction/baseline/configs/)
- [Verification checklist](../../lab-reproduction/baseline/VERIFY.md) and [original evidence](../../lab-reproduction/evidence/V0.0/)
