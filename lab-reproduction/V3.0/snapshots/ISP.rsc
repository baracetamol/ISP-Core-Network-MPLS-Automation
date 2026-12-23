# Sanitized observed V3.0 snapshot; reference only, not an import script.
# dec/22/2026 20:22:19 by RouterOS 7.6
#
/interface bridge add name=Loopback protocol-mode=none
/interface ethernet set [ find default-name=ether1 ] name=ether1-WAN
/interface ethernet set [ find default-name=ether2 ] name=ether2-EDGE
/interface ethernet set [ find default-name=ether3 ] name=ether3-UNUSED
/interface ethernet set [ find default-name=ether4 ] name=ether4-UNUSED
/interface wireless security-profiles set [ find default=yes ] supplicant-identity=MikroTik
/port set 0 name=serial0
/port set 1 name=serial1
/ip address add address=203.0.113.1/30 comment="Link to BGP-EDGE" interface=ether2-EDGE network=203.0.113.0
/ip address add address=10.255.0.254 interface=Loopback network=10.255.0.254
/ip dhcp-client add interface=ether1-WAN
/ip firewall nat add action=masquerade chain=srcnat comment="Upstream Internet NAT" out-interface=ether1-WAN
/routing bgp connection add address-families=ip as=65001 input.filter=ISP-IN local.address=203.0.113.1 .role=ebgp name=eBGP-TO-EDGE output.default-originate=if-installed .filter-chain=ISP-OUT remote.address=203.0.113.2/32 .as=65000 router-id=10.255.0.254
/routing filter rule add chain=ISP-OUT rule="if (dst == 0.0.0.0/0) { accept }"
/routing filter rule add chain=ISP-OUT rule=reject
/routing filter rule add chain=ISP-IN rule="if (dst == 203.0.113.2/32) { accept }"
/routing filter rule add chain=ISP-IN rule=reject
/system identity set name=ISP
