# Baseline service design

| Site | Routing instance | LAN |
|---|---|---|
| CE1 / PC1 | VRF-A | 192.168.10.0/24 |
| CE2 / PC2 | VRF-B | 192.168.30.0/24 |
| CE3 / PC3 | VRF-A | 192.168.20.0/24 |
| CE4 / PC4 | VRF-B | 192.168.40.0/24 |

| VPN | Import/export RT |
|---|---|
| VRF-A | 65000:100 |
| VRF-B | 65000:200 |

PE1, PE2 and BGP-EDGE form the baseline VPNv4 mesh. Customer static routes are scoped to their VRF. The border supplies shared Internet breakout and connection marking for VPN-aware return paths. The baseline has one upstream.

The 13 December report records provider Ethernet MTU 1600 and MPLS MTU 1508. The historical test restored 1500-byte DF connectivity across customer sites. Addressing shown here is the simulated lab plan; the upstream uses a documentation prefix.

Sanitized baseline configuration copies are available in the [reproduction kit](../../lab-reproduction/baseline/configs/). Rebuild only in an authorized, isolated test lab.
