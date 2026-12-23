# Final V3.0 acceptance — terminal evidence

Selected verbatim excerpts from the operator's original AUTO-SRV and MON-SRV terminal output, 22 December 2026. These are text evidence, not generated screenshots. Password prompts, paths and unrelated output are omitted.

## Customer-edge registration

```text
API AUTHENTICATION: SUCCESS
CE1 | 172.16.0.2 | REGISTERED
CE2 | 172.16.0.6 | REGISTERED
CE3 | 172.16.0.10 | REGISTERED
CE4 | 172.16.0.14 | REGISTERED
TOTAL MONITORED HOSTS: 11/11
```

## Final telemetry audit

```text
BGP-EDGE | ICMP:PASS | CPU:PASS | MEM:PASS | PORTS:PASS
BGP-EDGE2 | ICMP:PASS | CPU:PASS | MEM:PASS | PORTS:PASS
CE1 | ICMP:PASS | CPU:PASS | MEM:PASS | PORTS:PASS
CE2 | ICMP:PASS | CPU:PASS | MEM:PASS | PORTS:PASS
CE3 | ICMP:PASS | CPU:PASS | MEM:PASS | PORTS:PASS
CE4 | ICMP:PASS | CPU:PASS | MEM:PASS | PORTS:PASS
NOC-RTR | ICMP:PASS | CPU:PASS | MEM:PASS | PORTS:PASS
P1 | ICMP:PASS | CPU:PASS | MEM:PASS | PORTS:PASS
P2 | ICMP:PASS | CPU:PASS | MEM:PASS | PORTS:PASS
PE1 | ICMP:PASS | CPU:PASS | MEM:PASS | PORTS:PASS
PE2 | ICMP:PASS | CPU:PASS | MEM:PASS | PORTS:PASS
REGISTERED HOSTS: 11 /11
FULL TELEMETRY: 11 /11
```

## Scoped configuration backup and automation schedule

```text
BACKUP_SCOPE.txt: OK
BGP-EDGE.rsc: OK
BGP-EDGE2.rsc: OK
P1.rsc: OK
P2.rsc: OK
PE1.rsc: OK
PE2.rsc: OK
NOC-RTR.rsc: OK
CE1.rsc: OK
CE2.rsc: OK
CE3.rsc: OK
CE4.rsc: OK
```

```text
ce-management-routes.service : active
isp-daily-backup.timer : active
isp-backup-retention.timer : active
cron.service : active
```

The scoped backups exclude sensitive values and unsupported CALEA sections. Checksums establish integrity, not successful restoration. Port telemetry PASS means that interface metrics are available; it does not imply all physical ports are up. The later terminal audit is the evidence for full telemetry, rather than the partially populated dashboard screenshot alone.
