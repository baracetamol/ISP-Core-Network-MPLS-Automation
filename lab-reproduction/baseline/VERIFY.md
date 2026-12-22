# Baseline verification checklist

Use only your own authorized lab. Record output and investigate deviations; original acceptance results are historical, not guaranteed on a fresh install.

## Router checks (read-only)

    /system identity print
    /ip address print
    /routing ospf neighbor print detail
    /mpls ldp neighbor print detail
    /routing bgp session print
    /ip route print detail

- On P1 and P2, confirm four expected OSPF neighbor relationships per node; there are seven unique OSPF links.
- On provider nodes, confirm MPLS LDP peers across those transport links.
- On BGP-EDGE and both PEs, confirm the VPNv4 sessions are established. BGP-EDGE also peers with ISP.
- On PE1 and PE2, inspect both VRF tables; remote LAN and Internet defaults should be present when upstream is available.
- Confirm edge NAT and ingress filtering counters.

    /ip route print detail where routing-table=VRF-A
    /ip route print detail where routing-table=VRF-B
    /ip firewall nat print stats
    /ip firewall raw print stats

## Customer tests

| Origin | Target | Expected result |
|---|---|---|
| PC1 | 192.168.10.1 | Reply (gateway) |
| PC1 | 192.168.20.100 | Reply (same VPN) |
| PC2 | 192.168.40.100 | Reply (same VPN) |
| PC1 | 192.168.30.100 | No reply (cross-VPN isolation) |
| PC3 | 192.168.40.100 | No reply (cross-VPN isolation) |
| PC1–PC4 | authorized reachable upstream target | Reply when upstream, routing and NAT are available |

Example at PC1: ping 192.168.20.100 -c 5. Use an external ICMP target only if your intended lab upstream permits it. A timeout alone does not prove isolation; verify both endpoints are otherwise reachable and inspect policy counters.

Core redundancy test: confirm alternate path, prepare rollback, isolate a single core path in a controlled window, inspect routes and traffic, restore the path and verify recovery. This single-ISP baseline is not an upstream failover lab.

Historical screenshots in ../evidence/V0.0 demonstrate observed lab state. They do not replace fresh verification.
