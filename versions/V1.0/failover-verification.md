# Dual-upstream failover verification

These are non-destructive checks that help document a controlled test. They are not a deployment playbook.

1. Establish a baseline: ping an authorized reachable target from every customer site; record the active default routes and relevant VRF defaults.
2. Verify the backup edge has an active, valid upstream default before any interruption.
3. In an isolated lab and during an authorized test window, prepare and independently verify the rollback plan. Leave the management path intact.
4. Simulate only the primary WAN interruption. Record timestamped customer ping results, active main and VRF default routes, and edge operational state. Verify the actual alternate forwarding path.
5. Restore the primary WAN and verify routing and customer connectivity. Record the complete loss/convergence interval and any unexpected results.

Read-only commands observed in the lab:

```routeros
/ip route print detail without-paging where dst-address=0.0.0.0/0
/routing bgp session print without-paging
/interface print without-paging
```

The recorded final test demonstrated PC1 connectivity recovery. The preceding failed test is important evidence: dual cabling did not establish actual failover until routing behavior was corrected. Do not claim exact convergence time or success across every site without separate measurements.
