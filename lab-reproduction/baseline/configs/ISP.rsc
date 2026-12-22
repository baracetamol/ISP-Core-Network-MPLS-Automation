# RouterOS 7.6 - publication copy
/interface bridge
add name=Loopback protocol-mode=none
/interface ethernet
set [ find default-name=ether1 ] name=ether1-WAN
set [ find default-name=ether2 ] name=ether2-EDGE
set [ find default-name=ether3 ] name=ether3-UNUSED
set [ find default-name=ether4 ] name=ether4-UNUSED
/ip address
add address=10.255.0.254/32 interface=Loopback
/ip address
add address=203.0.113.1/30 interface=ether2-EDGE
/ip dhcp-client
add interface=ether1-WAN
/ip firewall nat
add action=masquerade chain=srcnat comment="Upstream Internet NAT" out-interface=ether1-WAN
/routing filter rule
add chain=ISP-OUT rule="if (dst == 0.0.0.0/0) { accept }"
add chain=ISP-OUT rule=reject
add chain=ISP-IN rule="if (dst == 203.0.113.2/32) { accept }"
add chain=ISP-IN rule=reject
/routing bgp connection
add address-families=ip as=65001 input.filter=ISP-IN local.address=203.0.113.1 .role=ebgp name=eBGP-TO-EDGE output.default-originate=if-installed .filter-chain=ISP-OUT remote.address=203.0.113.2/32 .as=65000 router-id=10.255.0.254
/system identity
set name=ISP
