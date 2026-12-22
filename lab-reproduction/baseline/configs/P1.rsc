# RouterOS 7.6 - publication copy
/interface bridge
add name=Loopback protocol-mode=none
/interface ethernet
set [ find default-name=ether1 ] mtu=1600 name=ether1-EDGE
set [ find default-name=ether2 ] mtu=1600 name=ether2-P2
set [ find default-name=ether3 ] mtu=1600 name=ether3-PE1
set [ find default-name=ether4 ] mtu=1600 name=ether4-PE2
/ip address
add address=10.0.0.2/30 interface=ether1-EDGE
add address=10.0.0.9/30 interface=ether2-P2
add address=10.0.0.13/30 interface=ether3-PE1
add address=10.0.0.17/30 interface=ether4-PE2
add address=10.255.0.1/32 interface=Loopback
/routing ospf instance
add disabled=no name=ISP-OSPF router-id=10.255.0.1
/routing ospf area
add disabled=no instance=ISP-OSPF name=Backbone
/mpls interface
add interface=ether1-EDGE mpls-mtu=1508
add interface=ether2-P2 mpls-mtu=1508
add interface=ether3-PE1 mpls-mtu=1508
add interface=ether4-PE2 mpls-mtu=1508
/mpls ldp
add afi=ip lsr-id=10.255.0.1 transport-addresses=10.255.0.1
/mpls ldp interface
add interface=ether1-EDGE
add interface=ether2-P2
add interface=ether3-PE1
add interface=ether4-PE2
/routing ospf interface-template
add area=Backbone cost=10 disabled=no interfaces=ether1-EDGE networks=10.0.0.0/30 type=ptp
add area=Backbone cost=10 disabled=no interfaces=ether2-P2 networks=10.0.0.8/30 type=ptp
add area=Backbone cost=10 disabled=no interfaces=ether3-PE1 networks=10.0.0.12/30 type=ptp
add area=Backbone cost=10 disabled=no interfaces=ether4-PE2 networks=10.0.0.16/30 type=ptp
add area=Backbone cost=10 disabled=no interfaces=Loopback networks=10.255.0.1/32 passive
/system identity
set name=P1
