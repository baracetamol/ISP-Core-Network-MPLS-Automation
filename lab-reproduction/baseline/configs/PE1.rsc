# RouterOS 7.6 - publication copy
/interface bridge
add name=Loopback protocol-mode=none
/interface ethernet
set [ find default-name=ether1 ] mtu=1600 name=ether1-P1
set [ find default-name=ether2 ] mtu=1600 name=ether2-P2
set [ find default-name=ether3 ] name=ether3-CE1
set [ find default-name=ether4 ] name=ether4-CE2
/ip vrf
add interfaces=ether3-CE1 name=VRF-A
add interfaces=ether4-CE2 name=VRF-B
/ip address
add address=10.0.0.14/30 interface=ether1-P1
add address=10.0.0.22/30 interface=ether2-P2
add address=172.16.0.1/30 interface=ether3-CE1
add address=172.16.0.5/30 interface=ether4-CE2
add address=10.255.0.3/32 interface=Loopback
/routing ospf instance
add disabled=no name=ISP-OSPF router-id=10.255.0.3
/routing ospf area
add disabled=no instance=ISP-OSPF name=Backbone
/mpls interface
add interface=ether1-P1 mpls-mtu=1508
add interface=ether2-P2 mpls-mtu=1508
/mpls ldp
add afi=ip lsr-id=10.255.0.3 transport-addresses=10.255.0.3
/mpls ldp interface
add interface=ether1-P1
add interface=ether2-P2
/routing ospf interface-template
add area=Backbone cost=10 disabled=no interfaces=ether1-P1 networks=10.0.0.13/30 type=ptp
add area=Backbone cost=10 disabled=no interfaces=ether2-P2 networks=10.0.0.21/30 type=ptp
add area=Backbone cost=10 disabled=no interfaces=Loopback networks=10.255.0.3/32 passive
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
add address=172.16.0.2 list=CE1-VALID-SOURCE
add address=192.168.10.0/24 list=CE1-VALID-SOURCE
add address=172.16.0.6 list=CE2-VALID-SOURCE
add address=192.168.30.0/24 list=CE2-VALID-SOURCE
/ip firewall raw
add action=drop chain=prerouting comment="CE1 Anti-Spoofing" in-interface=ether3-CE1 src-address-list=!CE1-VALID-SOURCE
add action=drop chain=prerouting comment="CE2 Anti-Spoofing" in-interface=ether4-CE2 src-address-list=!CE2-VALID-SOURCE
add action=drop chain=prerouting comment="Block Customer A to B" dst-address-list=CUSTOMER-B in-interface=ether3-CE1
add action=drop chain=prerouting comment="Block Customer B to A" dst-address-list=CUSTOMER-A in-interface=ether4-CE2
add action=drop chain=prerouting comment="Protect Provider from CE1" dst-address-list=PROVIDER-NETWORK in-interface=ether3-CE1
add action=drop chain=prerouting comment="Protect Provider from CE2" dst-address-list=PROVIDER-NETWORK in-interface=ether4-CE2
/ip route
add dst-address=192.168.10.0/24 gateway=172.16.0.2@VRF-A routing-table=VRF-A
add dst-address=192.168.30.0/24 gateway=172.16.0.6@VRF-B routing-table=VRF-B
/routing bgp connection
add address-families=vpnv4 as=65000 local.address=10.255.0.3 .role=ibgp name=VPNv4-TO-PE2 remote.address=10.255.0.4/32 .as=65000 router-id=10.255.0.3
add address-families=vpnv4 as=65000 local.address=10.255.0.3 .role=ibgp name=VPNv4-TO-EDGE remote.address=10.255.0.5/32 .as=65000 router-id=10.255.0.3
/routing bgp vpn
add export-route-targets=65000:100 import-route-targets=65000:100 label-allocation-policy=per-vrf redistribute=connected,static route-distinguisher=65000:101 vrf=VRF-A
add export-route-targets=65000:200 import-route-targets=65000:200 label-allocation-policy=per-vrf redistribute=connected,static route-distinguisher=65000:201 vrf=VRF-B
/system identity
set name=PE1
