# RouterOS 7.6 - publication copy
/interface ethernet
set [ find default-name=ether1 ] name=ether1-PE1
set [ find default-name=ether2 ] name=ether2-LAN
set [ find default-name=ether3 ] name=ether3-UNUSED
set [ find default-name=ether4 ] name=ether4-UNUSED
/ip address
add address=172.16.0.6/30 interface=ether1-PE1
add address=192.168.30.1/24 interface=ether2-LAN
/ip route
add comment="Customer B Remote Site" dst-address=192.168.40.0/24 gateway=172.16.0.5
add comment="Customer B Internet Default" distance=1 dst-address=0.0.0.0/0 gateway=172.16.0.5
/system identity
set name=CE2
