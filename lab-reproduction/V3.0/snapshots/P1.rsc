# Sanitized observed V3.0 snapshot; reference only, not an import script.
# dec/22/2026 19:08:33 by RouterOS 7.6
#
/interface bridge add name=Loopback protocol-mode=none
/interface ethernet set [ find default-name=ether1 ] mtu=1600 name=ether1-EDGE
/interface ethernet set [ find default-name=ether2 ] mtu=1600 name=ether2-P2
/interface ethernet set [ find default-name=ether3 ] mtu=1600 name=ether3-PE1
/interface ethernet set [ find default-name=ether4 ] mtu=1600 name=ether4-PE2
/interface ethernet set [ find default-name=ether5 ] mtu=1600 name=ether5-EDGE2
/interface list add name=SEC-CORE
/interface wireless security-profiles set [ find default=yes ] supplicant-identity=MikroTik
/port set 0 name=serial0
/port set 1 name=serial1
/routing ospf instance add disabled=no name=ISP-OSPF router-id=10.255.0.1
/routing ospf area add disabled=no instance=ISP-OSPF name=Backbone
/snmp community set [ find default=yes ] read-access=no
/snmp community add addresses=192.168.245.146/32 authentication-protocol=SHA1 encryption-protocol=AES name=zabbix-monitor security=private
/user group add name=automation-read policy=ssh,read,!local,!telnet,!ftp,!reboot,!write,!policy,!test,!winbox,!password,!web,!sniff,!sensitive,!api,!romon,!rest-api
/user group add name=automation-write policy=ssh,read,write,policy,test,!local,!telnet,!ftp,!reboot,!winbox,!password,!web,!sniff,!sensitive,!api,!romon,!rest-api
/user group add name=backup-group policy=ssh,ftp,read,sensitive,!local,!telnet,!reboot,!write,!policy,!test,!winbox,!password,!web,!sniff,!api,!romon,!rest-api
# Source scope excluded: /interface/bridge/calea
/ip neighbor discovery-settings set discover-interface-list=none
/ip settings set send-redirects=no tcp-syncookies=yes
/interface list member add interface=ether1-EDGE list=SEC-CORE
/interface list member add interface=ether2-P2 list=SEC-CORE
/interface list member add interface=ether3-PE1 list=SEC-CORE
/interface list member add interface=ether4-PE2 list=SEC-CORE
/interface list member add interface=ether5-EDGE2 list=SEC-CORE
/ip address add address=10.0.0.2/30 comment="Link to BGP-EDGE" interface=ether1-EDGE network=10.0.0.0
/ip address add address=10.0.0.9/30 comment="Link to P2" interface=ether2-P2 network=10.0.0.8
/ip address add address=10.0.0.13/30 comment="Link to PE1" interface=ether3-PE1 network=10.0.0.12
/ip address add address=10.0.0.17/30 comment="Link to PE2" interface=ether4-PE2 network=10.0.0.16
/ip address add address=10.255.0.1 comment="Router ID" interface=Loopback network=10.255.0.1
/ip address add address=10.0.0.30/30 comment="Link to BGP-EDGE2" interface=ether5-EDGE2 network=10.0.0.28
/ip dhcp-client add interface=ether1-EDGE
# Source scope excluded: /ip/firewall/calea
/ip firewall filter add action=log chain=input comment=SEC-SSH-LOG connection-state=new dst-port=22 limit=5,10:packet log-prefix="SEC-SSH " protocol=tcp src-address=!192.168.245.136
/ip firewall filter add action=drop chain=input comment=SEC-SSH-DROP dst-port=22 protocol=tcp src-address=!192.168.245.136
/ip firewall filter add action=log chain=input comment=SEC-WINBOX-LOG connection-state=new dst-port=8291 limit=5,10:packet log-prefix="SEC-WINBOX " protocol=tcp src-address=!192.168.245.136
/ip firewall filter add action=drop chain=input comment=SEC-WINBOX-DROP dst-port=8291 protocol=tcp src-address=!192.168.245.136
/ip firewall filter add action=drop chain=input comment=SEC-BGP-DROP dst-port=179 protocol=tcp src-address-list=!SEC-BGP-PEERS
/ip firewall filter add action=drop chain=input comment=SEC-OSPF-DROP in-interface-list=!SEC-CORE protocol=ospf
/ip firewall filter add action=drop chain=input comment=SEC-LDP-UDP-DROP dst-port=646 in-interface-list=!SEC-CORE protocol=udp
/ip firewall filter add action=drop chain=input comment=SEC-LDP-TCP-DROP dst-port=646 in-interface-list=!SEC-CORE protocol=tcp
/ip service set telnet disabled=yes
/ip service set ftp disabled=yes
/ip service set www disabled=yes
/ip service set ssh address=192.168.245.136/32
/ip service set api disabled=yes
/ip service set api-ssl disabled=yes
/ip ssh set strong-crypto=yes
/mpls interface add interface=ether1-EDGE mpls-mtu=1508
/mpls interface add interface=ether2-P2 mpls-mtu=1508
/mpls interface add interface=ether3-PE1 mpls-mtu=1508
/mpls interface add interface=ether4-PE2 mpls-mtu=1508
/mpls interface add interface=ether5-EDGE2 mpls-mtu=1508
/mpls ldp add afi=ip lsr-id=10.255.0.1 transport-addresses=10.255.0.1
/mpls ldp interface add interface=ether1-EDGE
/mpls ldp interface add interface=ether2-P2
/mpls ldp interface add interface=ether3-PE1
/mpls ldp interface add interface=ether4-PE2
/mpls ldp interface add interface=ether5-EDGE2
/routing ospf interface-template add area=Backbone cost=10 disabled=no interfaces=ether1-EDGE networks=10.0.0.0/30 type=ptp
/routing ospf interface-template add area=Backbone cost=10 disabled=no interfaces=ether2-P2 networks=10.0.0.8/30 type=ptp
/routing ospf interface-template add area=Backbone cost=10 disabled=no interfaces=ether3-PE1 networks=10.0.0.12/30 type=ptp
/routing ospf interface-template add area=Backbone cost=10 disabled=no interfaces=ether4-PE2 networks=10.0.0.16/30 type=ptp
/routing ospf interface-template add area=Backbone cost=10 disabled=no interfaces=Loopback networks=10.255.0.1/32 passive
/routing ospf interface-template add area=Backbone cost=10 disabled=no interfaces=ether5-EDGE2 networks=10.0.0.28/30 type=ptp
/snmp set contact=NOC enabled=yes location=ISP-LAB
/system identity set name=P1
/system scheduler add interval=1d name=AUTO-DAILY-EXPORT on-event="/system script run AUTO-CONFIG-EXPORT" policy=ftp,read,write,policy,test,password,sensitive start-date=dec/21/2026 start-time=02:00:00
/system script add dont-require-permissions=no name=AUTO-CONFIG-EXPORT owner=admin policy=ftp,read,write,policy,test,password,sensitive source="\
    \n    :local routerName [/system identity get name];\
    \n    :local fileName (\$routerName . \"-AUTO\");\
    \n    /export file=\$fileName;\
    \n    :log info (\"AUTO-EXPORT completed: \" . \$routerName);\
    \n"
/tool mac-server set allowed-interface-list=none
/tool mac-server mac-winbox set allowed-interface-list=none
/tool mac-server ping set enabled=no
