# V1.0 — Dual ISP failover evidence

Original captures from 22 December 2026, recorded during later integration of the dual-upstream feature. The earlier fault-recovery and final controlled test are intentionally distinguished.

[Return to V1.0 project overview](../README.md)

## Final controlled failover test

Ansible confirms an ISP2 default, arms rollback and simulates ISP1 failure. PC1 receives replies with one visible timeout. Exact failover duration and alternate hop-by-hop path are not established.

![Final controlled failover test](03-controlled-failover.webp)

[Open full-resolution screenshot](03-controlled-failover.webp)

## Upstream disruption: NOC alert

Seven-router dashboard shows one active problem; ISP1 WAN state is unknown while the backup WAN is up. This is observability during the test, not proof of successful data-plane failover.

![Upstream disruption: NOC alert](02-upstream-alert.webp)

[Open full-resolution screenshot](02-upstream-alert.webp)

## Earlier failure and subsequent primary recovery

The earlier test exhibits repeated network-unreachable replies before replies return as primary restoration proceeds. This is troubleshooting evidence, not a successful backup-path test.

![Earlier failure and subsequent primary recovery](01-primary-restoration.webp)

[Open full-resolution screenshot](01-primary-restoration.webp)

[Control-plane failover verification notes](../failover-verification.md).
