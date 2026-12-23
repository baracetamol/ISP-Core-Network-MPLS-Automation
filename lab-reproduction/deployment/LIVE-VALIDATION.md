# Live validation and disaster-recovery sign-off — V3.0

This is an **unexecuted operator runbook** for a newly imported, disposable isolated lab. The original evidence is not substituted for a new deployment result. Never perform outage or restore tests on production or the original working project. Use a separate lab copy, console access and recovery snapshot.

## A. Fresh deployment

1. Import the [final PNETLab package](../V3.0/INSTALL.md) with legally obtained compatible images. Use all 13 router references, 2 switch examples and 4 VPCS startup examples. Verify every port and subnet against the supplied maps.
2. Follow the [deployment runbook](INSTALL.md) on new dedicated AUTO-SRV and MON-SRV VMs. Confirm 11/11 distinct SSH identities, authPriv SNMP observations, live protocol metrics, interface telemetry and fresh Zabbix data. Compare direct console observations with dashboard values.
3. Verify PC1 to PC3 and PC2 to PC4 (same customer VPN); confirm cross-tenant probes fail without affecting permitted traffic. Test an authorized upstream destination from each PC. Verify both upstreams independently carry intended traffic before an outage.
4. Test scheduled scoped backup and retention after the read-only audit passes. Record the actual .complete and SHA-256 manifest check results. Review the first automatic backup and telemetry service logs, not merely timer state.

## B. All-site failover measurement

Follow the safety checks and primary-only console procedure in [FAILOVER.md](FAILOVER.md). Open all four VPCS consoles and have a second primary-router console ready. Use an authorized controlled destination reachable via both upstream paths; use the same destination and probe rate throughout. Start timed repeated pings before the failure, continue while primary is disabled and through restoration. Capture all four terminal outputs. Record wall-clock times of primary disable and restore, first successful post-loss and post-restoration probes, packet totals, PE1/PE2 routes and actual upstream traffic observation. A successful test on one PC is not proof all sites recovered. Restore immediately if backup path fails or management becomes unstable. Never disable both WANs. Repeat secondary-only loss separately if required, only with primary restored and stable.

| Site | Baseline sent/received | Primary-down sent/received | Observed recovery time | Restored sent/received | Pass/fail |
|---|---|---|---|---|---|
| PC1 | Pending | Pending | Not measured | Pending | Pending |
| PC2 | Pending | Pending | Not measured | Pending | Pending |
| PC3 | Pending | Pending | Not measured | Pending | Pending |
| PC4 | Pending | Pending | Not measured | Pending | Pending |

## C. Separate configuration recovery drill

Automated backups are scoped terminal text captures, not guaranteed importable files or full secret/binary backups. The read-only export checker is an integrity and scope check, not a recovery test.

1. On the source **disposable** router use its local authorized administrator and create a private export-file: /export file=restore-test. Transfer securely via an approved local method. Review for missing configuration or wrapped lines; keep sensitive material out of GitHub.
2. For binary recovery, make an encrypted system backup from the same disposable router using the RouterOS local backup interface, with a unique password stored only in your private credential store. Verify and hash the private backup file on the backup host. Never publish it. Use the matching RouterOS version and a compatible disposable clone.
3. Start a clean clone with comparable interfaces and the same RouterOS version. Keep clone links detached to prevent duplicate IP/MAC identities. Record clone identity, source and restore versions and checksums. Review import order and interfaces. From the clone console import the reviewed export-file using /import file-name=restore-test.rsc, or restore the encrypted binary using the local RouterOS backup interface. Never import wrapped scoped text automatically. Preserve console access and rollback snapshot.
4. Verify identity, addressing, routes, routing instances, policies, interface names and management restrictions. Compare configuration intent and required sections against source; check omitted or regenerated credentials separately. For complete network recovery clone the entire isolated topology, not a duplicate router attached to the original lab. Re-run [network verification](../V3.0/VERIFY.md) and all-site checks.
5. Repeat per critical device role, and all 11 managed routers if claiming 11-router recovery coverage. Record import errors and recovery times. Stop on unexpected settings. Delete only disposable recovery instances once evidence is securely recorded. Keep private recovery artifacts off GitHub.

| Recovery test | Device / version | Hash verified | Config restored | Functional checks | Result |
|---|---|---|---|---|---|
| Text export-file | Pending | Pending | Pending | Pending | Pending |
| Encrypted binary (optional) | Pending | Pending | Pending | Pending | Pending |
| Complete isolated network | Pending | Pending | Pending | Pending | Pending |

## D. Acceptance record

Record date/time zone, operator, fresh topology identity, software versions, targets, actual measurements, log locations and any unresolved issues. Share only redacted evidence, never credentials, binary backups or raw secret files. Update the [acceptance checklist](ACCEPTANCE.md) only when each gate passes.
