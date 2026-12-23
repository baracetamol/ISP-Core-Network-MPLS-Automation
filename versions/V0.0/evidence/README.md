# V0.0 — Core MPLS L3VPN evidence

Original 13 December 2026 lab screenshots. These images document the baseline before dual-upstream and centralized operations integrations. They are not generic diagrams or fresh V3.0 measurements.

[Return to V0.0 project overview](../README.md)

## Original PNETLab topology

Baseline running-lab layout: upstream, core, service edge and customers.

![Original PNETLab topology](01-PNETLab-Topology.png)

[Open full-resolution screenshot](01-PNETLab-Topology.png)

## OSPF and MPLS LDP

P1 routing and label-distribution neighbor state.

![OSPF and MPLS LDP](02-P1-OSPF-LDP.png)

[Open full-resolution screenshot](02-P1-OSPF-LDP.png)

## PE1 addressing, MPLS and VRFs

Provider-edge configuration/state showing interface addressing and VPN separation.

![PE1 addressing, MPLS and VRFs](03-PE1-Addressing-MPLS-VRF.png)

[Open full-resolution screenshot](03-PE1-Addressing-MPLS-VRF.png)

## MP-BGP VPN forwarding

PE1 VPN routes and associated customer forwarding data.

![MP-BGP VPN forwarding](04-PE1-VPN-Routing.png)

[Open full-resolution screenshot](04-PE1-VPN-Routing.png)

## Ingress controls

PE1 input/forward filtering evidence from the baseline.

![Ingress controls](05-PE1-Ingress-Security.png)

[Open full-resolution screenshot](05-PE1-Ingress-Security.png)

## Internet access and NAT return routing

Original edge NAT/return-path evidence.

![Internet access and NAT return routing](07-NAT-Return-Path.png)

[Open full-resolution screenshot](07-NAT-Return-Path.png)

## Core-path recovery

P2 protocol recovery evidence; this does not measure the exact convergence interval.

![Core-path recovery](12-P2-Protocol-Recovery.png)

[Open full-resolution screenshot](12-P2-Protocol-Recovery.png)

