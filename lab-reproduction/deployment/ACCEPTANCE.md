# Deployment acceptance

## Offline release checks

Run from the kit root:

```bash
sha256sum -c SHA256SUMS
python3 deployment/tests/test_offline.py
python3 deployment/tests/test_package.py
```

Offline coverage: two RouterOS text export formats, invalid/missing markers/identity/sections and unexpected errors, incomplete batch refusal, 11-file SHA-256 checks, mock routing CLI parsing and totals 14/18/18. The verifier was also run against the supplied original 11-router scoped exports using a simulated completion marker; all 11 passed. This establishes text integrity checks, not actual on-device export privilege or restore completeness. The command collector fails closed on unknown/empty syntax; confirm the actual RouterOS release's output before scheduling. The existing dashboard was previously exercised with mock Zabbix responses.

The additional package tests check topology inventory, interface/port-map agreement, 17 /30 link pairs, PNETLab ZIP/UNL identity, network checksums and relative Markdown links. They are static checks, not RouterOS boot or packet-forwarding tests.

## Fresh live deployment checklist (operator sign-off)

Use the [live validation and recovery sign-off](LIVE-VALIDATION.md) to record all four customer-site measurements and a separate restoration drill.

- [ ] Import clean PNETLab lab; verify 19 nodes, all interfaces and IPs. Verify four PCs and cross-VRF isolation.
- [ ] Verify 11/11 SSH identities from AUTO-SRV using newly enrolled keys and restricted users.
- [ ] Verify 11/11 SNMPv3 visibility from MON-SRV, real CPU, memory, interface statuses, traffic, ICMP and latency.
- [ ] Verify protocol totals 14/18/18 against console and dashboard; inspect all 32 triggers.
- [ ] Verify primary loss, backup traffic, recovery and packet loss at all four customer sites.
- [ ] Run 11/11 scoped backups and manifest check; verify timer next runs and inspect retention dry run.
- [ ] Perform separate private backup restoration on disposable clones (not claimed by this release).
- [ ] Review credentials and public files, maintain private offsite copies, revoke provisioning token.

The original lab evidence and final technical report are available in the main [repository](https://github.com/baracetamol/ISP-Core-Network-MPLS-Automation). The fresh deployment checklist must not be marked passed based only on those historical results. No actual PNETLab instance, RouterOS SSH endpoints or Docker/Zabbix deployment were available during packaging.
