# RouterOS 7.6 - publication copy
/interface bridge
add name=Loopback protocol-mode=none
/interface ethernet
set [ find default-name=ether1 ] mtu=1600 name=ether1-P1
set [ find default-name=ether2 ] mtu=1600 name=ether2-P2
set [ find default-name=ether3 ] name=ether3-CE3
set [ find default-name=ether4 ] name=ether4-CE4
/ip vrf
add interfaces=ether3-CE3 name=VRF-A
add interfaces=ether4-CE4 name=VRF-B
/ip address
add address=10.0.0.18/30 interface=ether1-P1
add address=10.0.0.26/30 interface=ether2-P2
add address=172.16.0.9/30 interface=ether3-CE3
add address=172.16.0.13/30 interface=ether4-CE4
add address=10.255.0.4/32 interface=Loopback
/routing ospf instance
add disabled=no name=ISP-OSPF router-id=10.255.0.4
/routing ospf area
add disabled=no instance=ISP-OSPF name=Backbone
/mpls interface
add interface=ether1-P1 mpls-mtu=1508
add interface=ether2-P2 mpls-mtu=1508
/mpls ldp
add afi=ip lsr-id=10.255.0.4 transport-addresses=10.255.0.4
/mpls ldp interface
add interface=ether1-P1
add interface=ether2-P2
/routing ospf interface-template
add area=Backbone cost=10 disabled=no interfaces=ether1-P1 networks=10.0.0.17/30 type=ptp
add area=Backbone cost=10 disabled=no interfaces=ether2-P2 networks=10.0.0.25/30 type=ptp
add area=Backbone cost=10 disabled=no interfaces=Loopback networks=10.255.0.4/32 passive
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
add address=172.16.0.10 list=CE3-VALID-SOURCE
add address=192.168.20.0/24 list=CE3-VALID-SOURCE
add address=172.16.0.14 list=CE4-VALID-SOURCE
add address=192.168.40.0/24 list=CE4-VALID-SOURCE
/ip firewall raw
add action=drop chain=prerouting comment="CE3 Anti-Spoofing" in-interface=ether3-CE3 src-address-list=!CE3-VALID-SOURCE
add action=drop chain=prerouting comment="CE4 Anti-Spoofing" in-interface=ether4-CE4 src-address-list=!CE4-VALID-SOURCE
add action=drop chain=prerouting comment="Block Customer A to B" dst-address-list=CUSTOMER-B in-interface=ether3-CE3
add action=drop chain=prerouting comment="Block Customer B to A" dst-address-list=CUSTOMER-A in-interface=ether4-CE4
add action=drop chain=prerouting comment="Protect Provider from CE3" dst-address-list=PROVIDER-NETWORK in-interface=ether3-CE3
add action=drop chain=prerouting comment="Protect Provider from CE4" dst-address-list=PROVIDER-NETWORK in-interface=ether4-CE4
/ip route
add dst-address=192.168.20.0/24 gateway=172.16.0.10@VRF-A routing-table=VRF-A
add dst-address=192.168.40.0/24 gateway=172.16.0.14@VRF-B routing-table=VRF-B
/routing bgp connection
add address-families=vpnv4 as=65000 local.address=10.255.0.4 .role=ibgp name=VPNv4-TO-PE1 remote.address=10.255.0.3/32 .as=65000 router-id=10.255.0.4
add address-families=vpnv4 as=65000 local.address=10.255.0.4 .role=ibgp name=VPNv4-TO-EDGE remote.address=10.255.0.5/32 .as=65000 router-id=10.255.0.4
/routing bgp vpn
add export-route-targets=65000:100 import-route-targets=65000:100 label-allocation-policy=per-vrf redistribute=connected,static route-distinguisher=65000:102 vrf=VRF-A
add export-route-targets=65000:200 import-route-targets=65000:200 label-allocation-policy=per-vrf redistribute=connected,static route-distinguisher=65000:202 vrf=VRF-B
/system identity
set name=PE2
