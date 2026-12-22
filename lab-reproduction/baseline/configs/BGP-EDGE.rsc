# RouterOS 7.6 - BGP-EDGE
# Lab configuration, exported 2026-12-13; formatting normalized.
/interface bridge
add name=Loopback protocol-mode=none
add name=VRF-A-Loopback protocol-mode=none
add name=VRF-B-Loopback protocol-mode=none
/interface ethernet
set [ find default-name=ether1 ] name=ether1-ISP
set [ find default-name=ether2 ] mtu=1600 name=ether2-P1
set [ find default-name=ether3 ] mtu=1600 name=ether3-P2
set [ find default-name=ether4 ] name=ether4-UNUSED
/ip vrf
add interfaces=VRF-A-Loopback name=VRF-A
add interfaces=VRF-B-Loopback name=VRF-B
/routing ospf instance
add disabled=no name=ISP-OSPF originate-default=if-installed router-id=10.255.0.5
/routing ospf area
add disabled=no instance=ISP-OSPF name=Backbone
/ip address
add address=203.0.113.2/30 comment="Link to ISP" interface=ether1-ISP network=203.0.113.0
add address=10.0.0.1/30 comment="Link to P1" interface=ether2-P1 network=10.0.0.0
add address=10.0.0.5/30 comment="Link to P2" interface=ether3-P2 network=10.0.0.4
add address=10.255.0.5 comment="Router ID" interface=Loopback network=10.255.0.5
/ip firewall address-list
add address=192.168.10.0/24 list=CUSTOMER-A
add address=192.168.20.0/24 list=CUSTOMER-A
add address=172.16.0.0/30 list=CUSTOMER-A
add address=172.16.0.8/30 list=CUSTOMER-A
add address=192.168.30.0/24 list=CUSTOMER-B
add address=192.168.40.0/24 list=CUSTOMER-B
add address=172.16.0.4/30 list=CUSTOMER-B
add address=172.16.0.12/30 list=CUSTOMER-B
add address=10.0.0.0/24 list=PROVIDER-NETWORK
add address=10.255.0.0/24 list=PROVIDER-NETWORK
add address=203.0.113.0/30 list=PROVIDER-NETWORK
/ip firewall filter
add action=drop chain=forward comment="Block Customer A to Customer B" dst-address-list=CUSTOMER-B src-address-list=CUSTOMER-A
add action=drop chain=forward comment="Block Customer B to Customer A" dst-address-list=CUSTOMER-A src-address-list=CUSTOMER-B
add action=drop chain=forward comment="Protect Provider from Customer A" dst-address-list=PROVIDER-NETWORK src-address-list=CUSTOMER-A
add action=drop chain=forward comment="Protect Provider from Customer B" dst-address-list=PROVIDER-NETWORK src-address-list=CUSTOMER-B
add action=drop chain=input comment="Protect EDGE from Customer A" src-address-list=CUSTOMER-A
add action=drop chain=input comment="Protect EDGE from Customer B" src-address-list=CUSTOMER-B
/ip firewall mangle
add action=mark-connection chain=postrouting comment="Mark Customer A Internet Connections" connection-mark=no-mark new-connection-mark=CONN-CUSTOMER-A out-interface=ether1-ISP passthrough=yes src-address-list=CUSTOMER-A
add action=mark-connection chain=postrouting comment="Mark Customer B Internet Connections" connection-mark=no-mark new-connection-mark=CONN-CUSTOMER-B out-interface=ether1-ISP passthrough=yes src-address-list=CUSTOMER-B
add action=mark-routing chain=prerouting comment="Return Traffic to VRF-A" connection-mark=CONN-CUSTOMER-A in-interface=ether1-ISP new-routing-mark=VRF-A passthrough=no
add action=mark-routing chain=prerouting comment="Return Traffic to VRF-B" connection-mark=CONN-CUSTOMER-B in-interface=ether1-ISP new-routing-mark=VRF-B passthrough=no
/ip firewall nat
add action=src-nat chain=srcnat comment="Loopback Internet NAT" out-interface=ether1-ISP src-address=10.255.0.0/24 to-addresses=203.0.113.2
add action=src-nat chain=srcnat comment="Core Internet NAT" out-interface=ether1-ISP src-address=10.0.0.0/24 to-addresses=203.0.113.2
add action=src-nat chain=srcnat comment="Customer A Internet NAT" out-interface=ether1-ISP src-address-list=CUSTOMER-A to-addresses=203.0.113.2
add action=src-nat chain=srcnat comment="Customer B Internet NAT" out-interface=ether1-ISP src-address-list=CUSTOMER-B to-addresses=203.0.113.2
/ip route
add comment="VRF-A Internet Default" distance=1 dst-address=0.0.0.0/0 gateway=203.0.113.1@main routing-table=VRF-A
add comment="VRF-B Internet Default" distance=1 dst-address=0.0.0.0/0 gateway=203.0.113.1@main routing-table=VRF-B
/mpls interface
add interface=ether2-P1 mpls-mtu=1508
add interface=ether3-P2 mpls-mtu=1508
/mpls ldp
add afi=ip lsr-id=10.255.0.5 transport-addresses=10.255.0.5
/mpls ldp interface
add interface=ether2-P1
add interface=ether3-P2
/routing bgp connection
add address-families=ip as=65000 input.filter=EDGE-IN local.address=203.0.113.2 .role=ebgp name=eBGP-TO-ISP output.filter-chain=EDGE-OUT remote.address=203.0.113.1/32 .as=65001 router-id=10.255.0.5
add address-families=vpnv4 as=65000 local.address=10.255.0.5 .role=ibgp name=VPNv4-TO-PE1 remote.address=10.255.0.3/32 .as=65000 router-id=10.255.0.5
add address-families=vpnv4 as=65000 local.address=10.255.0.5 .role=ibgp name=VPNv4-TO-PE2 remote.address=10.255.0.4/32 .as=65000 router-id=10.255.0.5
/routing bgp vpn
add export-route-targets=65000:100 import-route-targets=65000:100 label-allocation-policy=per-vrf redistribute=static route-distinguisher=65000:103 vrf=VRF-A
add export-route-targets=65000:200 import-route-targets=65000:200 label-allocation-policy=per-vrf redistribute=static route-distinguisher=65000:203 vrf=VRF-B
/routing filter rule
add chain=EDGE-IN rule="if (dst == 0.0.0.0/0) { accept }"
add chain=EDGE-IN rule=reject
add chain=EDGE-OUT rule=reject
/routing ospf interface-template
add area=Backbone cost=10 disabled=no interfaces=ether2-P1 networks=10.0.0.0/30 type=ptp
add area=Backbone cost=10 disabled=no interfaces=ether3-P2 networks=10.0.0.4/30 type=ptp
add area=Backbone cost=10 disabled=no interfaces=Loopback networks=10.255.0.5/32 passive
/system identity
set name=BGP-EDGE
