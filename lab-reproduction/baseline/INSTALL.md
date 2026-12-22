# V0.0 setup - single-ISP baseline

## Requirements
- PNETLab with virtualization enabled.
- MikroTik CHR RouterOS 7.6 (originally used), compatible MikroTik template, a legally obtained Cisco IOL Layer 2 image compatible with the template, and VPCS.
- 10 CHR routers, 2 Layer 2 switches, 4 VPCS nodes. Use the source topology's CPU/RAM allocations and ensure adequate resources on the host.
- Console access to all nodes. No credentials or device image binaries are embedded.

These are the original December 13 publication-copy configs, with nonessential device-specific port/wireless settings removed and switch passwords removed. They have not been imported again into an independently running PNETLab instance. Check commands against your selected RouterOS build.

## 1. Import the topology
Import the [PNETLab ZIP](pnetlab/ISP-Core-Network-V0.0-PNETLab.zip) using your PNETLab version's lab import interface; the standalone UNL is also included. If the image names differ, choose your own matching templates before starting nodes.

The topology preserves the source's 16 nodes and internal links, but disables embedded startup configs, clears share/credential metadata, regenerates CHR virtual MAC bases and isolates the ISP WAN segment by default.

Review the network before starting. ISOLATED-WAN has no external connection or DHCP server initially. To test Internet connectivity, intentionally connect only that ISP WAN segment to an authorized isolated NAT/DHCP network. Do not attach customer LANs or provider transit links to a production network. A local simulated upstream can also be used; adapt targets and default routes.

## 2. Prepare clean devices
Create dedicated clean instances without conflicting config and with console access. Secure each local admin account with a unique credential before enabling external networking. Do not expose management services to the Internet. Confirm ether1 to ether4 names with /interface ethernet print before importing. PNETLab interface names may be eth1 to eth4, while RouterOS names are ether1 to ether4.

Review each .rsc before applying; the files may rely on original RouterOS 7.6 behavior. Upload each file to its corresponding router via an authorized local method, then import once from its console (example for P1):

    /import file-name=P1.rsc

Check the output for errors. If an import fails, stop and inspect the failing section instead of repeatedly importing and creating duplicates. Preserve a pre-change snapshot in your private lab. No reset command is included.

Suggested order: ISP, BGP-EDGE, P1/P2, PE1/PE2, CE1–CE4. Wait for OSPF/LDP convergence before testing VPNv4. Apply SW1.txt and SW2.txt in the switch configuration modes (review interface mappings and ignore display headers like version 15.2 when manually pasting). Set VPCS addresses using vpcs.txt.

## 3. Addressing and expected paths
- [Transit IP addressing CSV](addressing.csv)
- [Logical topology](v0-topology.png)
- [VPN services](services.md)

| VPCS | Local IP / prefix | Gateway | VPN |
|---|---|---|---|
| PC1 | 192.168.10.100/24 | 192.168.10.1 | VRF-A |
| PC2 | 192.168.30.100/24 | 192.168.30.1 | VRF-B |
| PC3 | 192.168.20.100/24 | 192.168.20.1 | VRF-A |
| PC4 | 192.168.40.100/24 | 192.168.40.1 | VRF-B |

Provider AS 65000; simulated ISP AS 65001. Core OSPF area 0 and MPLS LDP transport support MP-BGP VPNv4. PE–CE routing is static. Customer A is CE1/CE3; Customer B is CE2/CE4. Only the ISP WAN should have upstream DHCP; Internet tests require a permitted upstream.

## 4. Verify
Follow [VERIFY.md](VERIFY.md) before expanding the topology. If defaults or VPNv4 sessions are missing, investigate route advertisements instead of disabling security filters. The baseline is single-upstream; ISP redundancy was added later.
