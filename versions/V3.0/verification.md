# Verification record — 22 December 2026

Evidence: operator-supplied terminal output and dashboard screenshots from AUTO-SRV and MON-SRV.

| Test | Observed result |
|---|---|
| Inventory | 11 hosts |
| CE SSH identity | 4/4 |
| Zabbix registered hosts | 11/11 |
| Final ICMP / CPU / memory / ports telemetry check | 11/11 |
| BGP established session endpoints | 14/14 |
| OSPF full neighbor endpoints | 18/18 |
| MPLS LDP operational neighbor endpoints | 18/18 |
| Protocol collection schedule | Every 5 minutes |
| Protocol alert triggers created | 32 |
| Daily scoped configuration exports | 11/11 |
| SHA-256 verification | All 11 exports and BACKUP_SCOPE.txt OK |
| Automatic backup and retention timers | Active |
| Controlled ISP1 interruption | PC1 regained external ping connectivity during the test; one timeout is visible in the final screenshot |

A previous failover test had sustained unreachable responses. The final screenshot shows connectivity returning during the controlled test, but exact convergence duration, complete all-site failover, backup-path tracing and a live restore test were not established by the supplied evidence.

The text backups exclude the unsupported CALEA export sections and sensitive values. They are not full-device images. Secure binary backups of the 7 core routers were checksum-verified earlier; a separate CE backup run produced a completion marker. No end-to-end restore was performed. Interface telemetry PASS is not a guarantee that every interface is healthy.
