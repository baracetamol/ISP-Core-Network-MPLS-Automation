# V1.0 — Dual ISP & Network Resilience

**Retrospective feature milestone; later acceptance evidence from 22 December 2026.**

This stage extends the single-upstream baseline with a second upstream and border router, while retaining the redundant transport paths and customer VPN design. BGP-EDGE serves the preferred upstream role, and BGP-EDGE2 the backup role.

## Changes from V0.0

- Two upstream-facing WAN interfaces on separate edge routers.
- Redundant core connectivity via P1 and P2 retained.
- Route preference and withdrawal behavior refined to support upstream loss.
- A controlled fault-injection procedure with automatic rollback and primary restoration.

## Recorded verification

An earlier test that disabled the primary edge WAN showed customer network-unreachable responses and absent expected PE default routes. This revealed a real failover problem rather than a successful test.

After corrective routing work, a later Ansible-controlled test confirmed a backup upstream default, armed rollback and simulated the primary failure. A final PC1 screenshot showed replies from the Internet after an observed timeout. The primary restoration procedure was also included.

## Limitations

The final acceptance evidence was obtained during later integration, not on a separately captured V1.0 release date. The exact transition duration, all-site failover, upstream forwarding path for every packet and zero packet loss were not independently established. This is a feature milestone record, not a historical deployable snapshot.

![V1.0 dual-edge logical topology](topology.png)

[Controlled failover verification checklist](failover-verification.md)


## Original visual evidence

[Open the complete V1.0 evidence gallery →](evidence/)

### Final controlled failover test

![Final controlled failover test](evidence/03-controlled-failover.webp)

Ansible confirms an ISP2 default, arms rollback and simulates ISP1 failure. PC1 receives replies with one visible timeout. Exact failover duration and alternate hop-by-hop path are not established.

### Upstream disruption: NOC alert

![Upstream disruption: NOC alert](evidence/02-upstream-alert.webp)

Seven-router dashboard shows one active problem; ISP1 WAN state is unknown while the backup WAN is up. This is observability during the test, not proof of successful data-plane failover.

## Reproduction resources

- [V0.0 starter lab](../../lab-reproduction/baseline/INSTALL.md)
- [Failover evidence and visual case study](../../lab-reproduction/evidence/V1.0/)
- [Advanced setup guide](../../lab-reproduction/docs/ADVANCED-SETUP.md)

The [final V3.0 dual-upstream lab source](../../lab-reproduction/V3.0/) is now included for rebuilding the later integrated network; it is not a separately captured V1.0 snapshot.
