# Sanitized observed V3.0 snapshot; reference only, not an import script.
# dec/22/2026 19:08:59 by RouterOS 7.6
#
/interface ethernet set [ find default-name=ether1 ] name=ether1-PE2
/interface ethernet set [ find default-name=ether2 ] name=ether2-LAN
/interface ethernet set [ find default-name=ether3 ] name=ether3-UNUSED
/interface ethernet set [ find default-name=ether4 ] name=ether4-UNUSED
/interface wireless security-profiles set [ find default=yes ] supplicant-identity=MikroTik
/port set 0 name=serial0
/port set 1 name=serial1
/queue simple add max-limit=10M/30M name=QOS-CUSTOMER queue=pcq-upload-default/pcq-download-default target=192.168.40.0/24
/queue simple add max-limit=10M/30M name=QOS-REALTIME packet-marks=QOS-REALTIME parent=QOS-CUSTOMER priority=1/1 queue=pcq-upload-default/pcq-download-default
/queue simple add max-limit=10M/30M name=QOS-BUSINESS packet-marks=QOS-BUSINESS parent=QOS-CUSTOMER priority=3/3 queue=pcq-upload-default/pcq-download-default
/queue simple add max-limit=10M/30M name=QOS-STANDARD packet-marks=QOS-STANDARD parent=QOS-CUSTOMER queue=pcq-upload-default/pcq-download-default
/snmp community set [ find default=yes ] addresses=127.0.0.1/32 read-access=no
/snmp community add addresses=192.168.245.146/32 authentication-protocol=SHA1 encryption-protocol=AES name=zabbix-monitor security=private
/user group add name=automation-write policy=ssh,read,write,policy,test,!local,!telnet,!ftp,!reboot,!winbox,!password,!web,!sniff,!sensitive,!api,!romon,!rest-api
# Source scope excluded: /interface/bridge/calea
/ip address add address=172.16.0.14/30 comment="WAN Link to PE2" interface=ether1-PE2 network=172.16.0.12
/ip address add address=192.168.40.1/24 comment="Customer B Site 2 LAN" interface=ether2-LAN network=192.168.40.0
/ip dhcp-client add interface=ether1-PE2
# Source scope excluded: /ip/firewall/calea
/ip firewall mangle add action=mark-packet chain=forward comment="QoS Real-Time" dscp=46 new-packet-mark=QOS-REALTIME passthrough=no
/ip firewall mangle add action=mark-packet chain=forward comment="QoS Business" dscp=26 new-packet-mark=QOS-BUSINESS passthrough=no
/ip firewall mangle add action=mark-packet chain=forward comment="QoS Standard" new-packet-mark=QOS-STANDARD packet-mark=no-mark passthrough=no
/ip route add comment="Customer B Remote Site" dst-address=192.168.30.0/24 gateway=172.16.0.13
/ip route add comment="Customer B Internet Default" distance=1 dst-address=0.0.0.0/0 gateway=172.16.0.13
/snmp set enabled=yes
/system identity set name=CE4
