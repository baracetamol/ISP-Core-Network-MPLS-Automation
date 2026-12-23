# V3.0 isolated lab installation

## 1. Requirements

- PNETLab with sufficient CPU/RAM and virtualization; MikroTik CHR RouterOS 7.6, the matching template, legally obtained Cisco IOL L2 image, and VPCS. Images and licenses are not included. Review the node memory/port settings in the UNL.
- Two dedicated Ubuntu test VMs (AUTO-SRV, MON-SRV) for operations, separate from the 19 PNETLab devices.
- Console access to every router. Create fresh isolated instances with unique local admin credentials, no conflicting config and no production connectivity. Take a private snapshot first.

## 2. Import and prepare

Import [PNETLab ZIP](pnetlab/ISP-Core-Network-V3.0-PNETLab.zip) using the lab import interface. Choose compatible image identifiers if yours differ. The standalone UNL is also provided. Review [port map](port-map.csv) and [addressing](addressing.csv). In particular, PNETLab eth1 corresponds to RouterOS ether1; confirm the mapping in the console before applying configs.

The original external attachments are deliberately converted to three isolated bridges. Do not attach them to a real organization network. For Internet-specific tests, provision permitted lab NAT/DHCP services on ISOLATED-WAN-ISP and ISOLATED-WAN-ISP2. Both upstream WAN DHCP clients need valid gateways; the border-to-upstream links use documentation IP prefixes 203.0.113.0/30 and 198.51.100.0/30 only within the lab. Alternatively use simulated upstreams and adapt probes/policies. Leave ISOLATED-MANAGEMENT detached until the management hosts are ready.

## 3. Router bring-up

Use **configs/**, not snapshots/**, for the import reference. The latter records the observed configuration, including job settings and original management security scope. Review the [changes](PUBLICATION-CHANGES.md). Before importing, check available Ethernet/serial interfaces, default menus and dependencies against your CHR build. Where a locally absent wireless/serial menu or a reference to an interface/filter causes an error, review and adapt it before continuing. Never blindly retry an import that partially succeeded.

Recommended order:
1. ISP and ISP2.
2. BGP-EDGE and BGP-EDGE2.
3. P1, P2; then PE1, PE2.
4. CE1–CE4.
5. NOC-RTR.

Transfer the matching .rsc to each clean console-accessible router, inspect it and import once (example P1):

    /import file-name=P1.rsc

Verify identity and interface addresses after each import. Use the original RouterOS 7.6 image for compatibility testing. These import references are not an unattended installation script. Check for any error; if one occurs, identify the failing command, correct locally and continue from the failed block rather than creating duplicate objects. Start both core paths and verify OSPF, LDP and VPNv4 before customer traffic.

Apply [SW1/SW2](access/) in the corresponding Cisco switch configuration mode, adapting Ethernet port names. The original access-port mapping is unchanged from V0.0; those configs and [VPCS commands](access/vpcs.txt) are baseline examples, not newly captured final states.

| Client | Address | Gateway | VPN |
|---|---|---|---|
| PC1 | 192.168.10.100/24 | 192.168.10.1 | VRF-A |
| PC2 | 192.168.30.100/24 | 192.168.30.1 | VRF-B |
| PC3 | 192.168.20.100/24 | 192.168.20.1 | VRF-A |
| PC4 | 192.168.40.100/24 | 192.168.40.1 | VRF-B |

## 4. Upstream health and failover

The import references retain the UPSTREAM-HEALTH script logic on both border routers, but the scheduler is initially disabled. Provision valid upstream routes, confirm both WANs and eBGP sessions independently, and inspect the script and UPSTREAM-CHECK table. Confirm that the lab is allowed to reach the public ICMP targets 8.8.8.8 and 1.1.1.1 (or intentionally substitute controlled lab targets and matching routes). On each border router, from its local console, test the script only after confirming the expected routing state and access for recovery. Then enable its scheduler deliberately:

    /system scheduler enable [find where name="UPSTREAM-HEALTH-SCHEDULER"]

It controls the VRF default-route state. Never run the original one-time rollback timer or disable both upstreams. Use a controlled primary-loss test only after baseline and backup-path checks; see VERIFY.md.

## 5. AUTO-SRV / MON-SRV management

The original private lab address references are retained: AUTO-SRV 192.168.245.136, MON-SRV 192.168.245.146, NOC-RTR management-side address 192.168.245.143 (original DHCP lease). Use these only on an isolated lab segment where they are available; otherwise substitute your own authorized addresses consistently in the configuration references, routing policies, filters, SSH/SNMP restrictions and inventory. Connect the management bridge to a dedicated host-only network with both Ubuntu VMs. NOC-RTR ether3 uses DHCP without a default route; arrange a predictable reservation or an appropriate static address. Do not route the isolated segment into production.

Configure persistent host routes to the core/transit prefixes (10.0.0.0/24, 10.100.0.0/30, 10.100.0.4/30 and 10.255.0.0/24) and each CE host (172.16.0.2/32, .6/32, .10/32, .14/32) via the management-side NOC-RTR address, adapting the operating system's network configuration. The CE management anchors and scoped routing marks are in the PE configuration exports. Do not broaden those rules to permit unrelated sources or customer LANs. Verify return routing and identity before provisioning management accounts.

Set up the restricted local automation identity and credentials in your own Ansible Vault. Existing user groups are present in the reference configuration, but user accounts and passwords must be created locally. Bind account access and any firewall changes to the permitted management source only.

SNMP is initially disabled; configure authPriv for the MON-SRV IP, using freshly generated locally stored authentication and encryption passphrases, then enable SNMP. The snapshot records the SNMPv3 community configuration metadata, not its secret values. Default public access remains disabled. See the [advanced operations guide](https://github.com/baracetamol/ISP-Core-Network-MPLS-Automation/blob/main/lab-reproduction/docs/ADVANCED-SETUP.md) for Zabbix, Ansible and dashboard dependencies, health checks and backup workflow. The package does not contain original Ubuntu OS images, a Zabbix database, secrets or a full server installer.

## 6. Validate and schedule

Complete [VERIFY.md](VERIFY.md). Only after a successful controlled lab validation, schedule scoped central exports and retention with local private credentials. Store backups outside the public Git repository. Verify exported hashes and test restoration separately on disposable clones.
