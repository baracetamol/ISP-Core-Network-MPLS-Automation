# Sanitized observed V3.0 snapshot; reference only, not an import script.
# dec/22/2026 19:08:33 by RouterOS 7.6
#
/interface list add name=SEC-CORE
/interface wireless security-profiles set [ find default=yes ] supplicant-identity=MikroTik
/port set 0 name=serial0
/port set 1 name=serial1
/snmp community set [ find default=yes ] read-access=no
/snmp community add addresses=192.168.245.146/32 authentication-protocol=SHA1 encryption-protocol=AES name=zabbix-monitor security=private
/user group add name=automation-read policy=ssh,read,!local,!telnet,!ftp,!reboot,!write,!policy,!test,!winbox,!password,!web,!sniff,!sensitive,!api,!romon,!rest-api
/user group add name=automation-write policy=ssh,read,write,policy,test,!local,!telnet,!ftp,!reboot,!winbox,!password,!web,!sniff,!sensitive,!api,!romon,!rest-api
/user group add name=backup-group policy=ssh,ftp,read,sensitive,!local,!telnet,!reboot,!write,!policy,!test,!winbox,!password,!web,!sniff,!api,!romon,!rest-api
# Source scope excluded: /interface/bridge/calea
/ip neighbor discovery-settings set discover-interface-list=none
/ip settings set send-redirects=no tcp-syncookies=yes
/ip address add address=10.100.0.2/30 interface=ether1 network=10.100.0.0
/ip address add address=10.100.0.6/30 comment="BGP-EDGE2 Transit" interface=ether2 network=10.100.0.4
/ip dhcp-client add add-default-route=no interface=ether3 use-peer-dns=no
# Source scope excluded: /ip/firewall/calea
/ip firewall filter add action=log chain=input comment=SEC-SSH-LOG connection-state=new dst-port=22 limit=5,10:packet log-prefix="SEC-SSH " protocol=tcp src-address=!192.168.245.136
/ip firewall filter add action=drop chain=input comment=SEC-SSH-DROP dst-port=22 protocol=tcp src-address=!192.168.245.136
/ip firewall filter add action=log chain=input comment=SEC-WINBOX-LOG connection-state=new dst-port=8291 limit=5,10:packet log-prefix="SEC-WINBOX " protocol=tcp src-address=!192.168.245.136
/ip firewall filter add action=drop chain=input comment=SEC-WINBOX-DROP dst-port=8291 protocol=tcp src-address=!192.168.245.136
/ip firewall filter add action=drop chain=input comment=SEC-BGP-DROP dst-port=179 protocol=tcp src-address-list=!SEC-BGP-PEERS
/ip firewall filter add action=drop chain=input comment=SEC-OSPF-DROP in-interface-list=!SEC-CORE protocol=ospf
/ip firewall filter add action=drop chain=input comment=SEC-LDP-UDP-DROP dst-port=646 in-interface-list=!SEC-CORE protocol=udp
/ip firewall filter add action=drop chain=input comment=SEC-LDP-TCP-DROP dst-port=646 in-interface-list=!SEC-CORE protocol=tcp
/ip route add check-gateway=ping comment="ISP Core Network" distance=1 dst-address=10.0.0.0/24 gateway=10.100.0.1
/ip route add check-gateway=ping comment="Router Loopbacks" distance=1 dst-address=10.255.0.0/24 gateway=10.100.0.1
/ip route add check-gateway=ping comment="NOC Backup Core Route" distance=2 dst-address=10.0.0.0/24 gateway=10.100.0.5
/ip route add check-gateway=ping comment="NOC Backup Loopback Route" distance=2 dst-address=10.255.0.0/24 gateway=10.100.0.5
/ip route add check-gateway=ping comment=CE1-MGMT-PRIMARY distance=1 dst-address=172.16.0.2/32 gateway=10.100.0.1
/ip route add check-gateway=ping comment=CE1-MGMT-BACKUP distance=2 dst-address=172.16.0.2/32 gateway=10.100.0.5
/ip route add check-gateway=ping comment=CE2-MGMT-PRIMARY distance=1 dst-address=172.16.0.6/32 gateway=10.100.0.1
/ip route add check-gateway=ping comment=CE2-MGMT-BACKUP distance=2 dst-address=172.16.0.6/32 gateway=10.100.0.5
/ip route add check-gateway=ping comment=CE3-MGMT-PRIMARY distance=1 dst-address=172.16.0.10/32 gateway=10.100.0.1
/ip route add check-gateway=ping comment=CE3-MGMT-BACKUP distance=2 dst-address=172.16.0.10/32 gateway=10.100.0.5
/ip route add check-gateway=ping comment=CE4-MGMT-PRIMARY distance=1 dst-address=172.16.0.14/32 gateway=10.100.0.1
/ip route add check-gateway=ping comment=CE4-MGMT-BACKUP distance=2 dst-address=172.16.0.14/32 gateway=10.100.0.5
/ip service set telnet disabled=yes
/ip service set ftp disabled=yes
/ip service set www disabled=yes
/ip service set ssh address=192.168.245.136/32
/ip service set api disabled=yes
/ip service set api-ssl disabled=yes
/ip ssh set strong-crypto=yes
/snmp set contact=NOC enabled=yes location=ISP-LAB
/system identity set name=NOC-RTR
/system scheduler add interval=1d name=AUTO-DAILY-EXPORT on-event="/system script run AUTO-CONFIG-EXPORT" policy=ftp,read,write,policy,test,password,sensitive start-date=dec/21/2026 start-time=02:00:00
/system script add dont-require-permissions=no name=AUTO-CONFIG-EXPORT owner=admin policy=ftp,read,write,policy,test,password,sensitive source="    :local routerName [/system identity get name];    :local fileName (\$routerName . \"-AUTO\");    /export file=\$fileName;    :log info (\"AUTO-EXPORT completed: \" . \$routerName);"
/tool mac-server set allowed-interface-list=none
/tool mac-server mac-winbox set allowed-interface-list=none
/tool mac-server ping set enabled=no
