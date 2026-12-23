# Controlled dual-ISP failover verification

Only in the isolated lab. First capture default routes, known-good customer connectivity (all four PCs), BGP/OSPF/LDP state and WAN counters. Confirm ISP2 can actually reach the authorized test target, PE1/PE2 have backup VRF defaults, and the primary restoration console is working. Compare both edges with `/ip route print detail without-paging where dst-address=0.0.0.0/0`. Test the two upstream-health schedulers using the network installation guide. Verify their behavior before any outage. An operator must be at the primary router's local console with a recovery plan.

1. Start repeated customer pings to a controlled external target; record baseline and timestamp.
2. Confirm the secondary WAN remains enabled. From primary BGP-EDGE local console only, disable the primary WAN: `/interface disable ether1-ISP`.
3. Observe the NOC alert, re-check both PEs' default routes, verify actual traffic/ping through the surviving upstream and count dropped pings. If routes disappear or connectivity does not recover promptly, restore immediately. Do not disable both WANs.
4. Restore primary: `/interface enable ether1-ISP`. Verify routing convergence, primary preference, customer connectivity and alert clearance.
5. Record actual outcomes and elapsed time; do not label a test successful based on SSH/ICMP router availability alone.

The original project evidence documents earlier default-route loss and a later PC1 recovery with a short interruption. This runbook is intentionally operator-controlled: no unattended destructive WAN task is scheduled. All-site failover and backup-restoration validation require a fresh live test.
