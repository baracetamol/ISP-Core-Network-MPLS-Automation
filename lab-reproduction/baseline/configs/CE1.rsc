# RouterOS 7.6 - publication copy
/interface ethernet
set [ find default-name=ether1 ] name=ether1-PE1
set [ find default-name=ether2 ] name=ether2-LAN
set [ find default-name=ether3 ] name=ether3-UNUSED
set [ find default-name=ether4 ] name=ether4-UNUSED
/ip address
add address=172.16.0.2/30 interface=ether1-PE1
add address=192.168.10.1/24 interface=ether2-LAN
/ip route
add comment="Customer A Remote Site" dst-address=192.168.20.0/24 gateway=172.16.0.1
add comment="Customer A Internet Default" distance=1 dst-address=0.0.0.0/0 gateway=172.16.0.1
/system identity
set name=CE1
