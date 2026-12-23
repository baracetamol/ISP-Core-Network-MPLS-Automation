# Sanitized observed V3.0 snapshot; reference only, not an import script.
# dec/22/2026 20:22:30 by RouterOS 7.6
#
/interface bridge add name=Loopback protocol-mode=none
/interface ethernet set [ find default-name=ether1 ] name=ether1-WAN
/interface ethernet set [ find default-name=ether2 ] name=ether2-EDGE2
/interface wireless security-profiles set [ find default=yes ] supplicant-identity=MikroTik
/port set 0 name=serial0
/port set 1 name=serial1
/ip address add address=198.51.100.1/30 comment="Link to BGP-EDGE2" interface=ether2-EDGE2 network=198.51.100.0
/ip address add address=10.255.0.253 comment="Router ID" interface=Loopback network=10.255.0.253
/ip dhcp-client add interface=ether1-WAN
/ip firewall nat add action=masquerade chain=srcnat out-interface=ether1-WAN
/routing bgp connection add address-families=ip as=65002 input.filter=ISP2-IN local.address=198.51.100.1 .role=ebgp name=TO-EDGE2 output.default-originate=if-installed .filter-chain=ISP2-OUT remote.address=198.51.100.2/32 .as=65000 router-id=10.255.0.253
/routing filter rule add chain=ISP2-OUT rule="if (dst == 0.0.0.0/0) { accept }"
/routing filter rule add chain=ISP2-OUT rule=reject
/routing filter rule add chain=ISP2-IN rule=reject
/system identity set name=ISP2
