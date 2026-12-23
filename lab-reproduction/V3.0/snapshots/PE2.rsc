# Sanitized observed V3.0 snapshot; reference only, not an import script.
# dec/22/2026 19:08:47 by RouterOS 7.6
#
/interface bridge add name=Loopback protocol-mode=none
/interface ethernet set [ find default-name=ether1 ] mtu=1600 name=ether1-P1
/interface ethernet set [ find default-name=ether2 ] mtu=1600 name=ether2-P2
/interface ethernet set [ find default-name=ether3 ] name=ether3-CE3
/interface ethernet set [ find default-name=ether4 ] name=ether4-CE4
/interface list add name=SEC-CORE
/interface wireless security-profiles set [ find default=yes ] supplicant-identity=MikroTik
/ip vrf add interfaces=ether3-CE3 name=VRF-A
/ip vrf add interfaces=ether4-CE4 name=VRF-B
/port set 0 name=serial0
/port set 1 name=serial1
/routing ospf instance add disabled=no name=ISP-OSPF out-filter-chain=CE-MGMT-OSPF-OUT redistribute=static router-id=10.255.0.4
/routing ospf area add disabled=no instance=ISP-OSPF name=Backbone
/snmp community set [ find default=yes ] read-access=no
/snmp community add addresses=192.168.245.146/32 authentication-protocol=SHA1 encryption-protocol=AES name=zabbix-monitor security=private
/user group add name=automation-read policy=ssh,read,!local,!telnet,!ftp,!reboot,!write,!policy,!test,!winbox,!password,!web,!sniff,!sensitive,!api,!romon,!rest-api
/user group add name=automation-write policy=ssh,read,write,policy,test,!local,!telnet,!ftp,!reboot,!winbox,!password,!web,!sniff,!sensitive,!api,!romon,!rest-api
/user group add name=backup-group policy=ssh,ftp,read,sensitive,!local,!telnet,!reboot,!write,!policy,!test,!winbox,!password,!web,!sniff,!api,!romon,!rest-api
# Source scope excluded: /interface/bridge/calea
/ip neighbor discovery-settings set discover-interface-list=none
/ip settings set send-redirects=no tcp-syncookies=yes
/interface list member add interface=ether1-P1 list=SEC-CORE
/interface list member add interface=ether2-P2 list=SEC-CORE
/ip address add address=10.0.0.18/30 comment="Link to P1" interface=ether1-P1 network=10.0.0.16
/ip address add address=10.0.0.26/30 comment="Link to P2" interface=ether2-P2 network=10.0.0.24
/ip address add address=172.16.0.9/30 comment="Customer A - CE3" interface=ether3-CE3 network=172.16.0.8
/ip address add address=172.16.0.13/30 comment="Customer B - CE4" interface=ether4-CE4 network=172.16.0.12
/ip address add address=10.255.0.4 comment="Router ID" interface=Loopback network=10.255.0.4
/ip dhcp-client add interface=ether1-P1
/ip firewall address-list add address=192.168.10.0/24 list=CUSTOMER-A
/ip firewall address-list add address=192.168.20.0/24 list=CUSTOMER-A
/ip firewall address-list add address=172.16.0.0/30 list=CUSTOMER-A
/ip firewall address-list add address=172.16.0.8/30 list=CUSTOMER-A
/ip firewall address-list add address=192.168.30.0/24 list=CUSTOMER-B
/ip firewall address-list add address=192.168.40.0/24 list=CUSTOMER-B
/ip firewall address-list add address=172.16.0.4/30 list=CUSTOMER-B
/ip firewall address-list add address=172.16.0.12/30 list=CUSTOMER-B
/ip firewall address-list add address=10.0.0.0/24 list=PROVIDER-NETWORK
/ip firewall address-list add address=10.255.0.0/24 list=PROVIDER-NETWORK
/ip firewall address-list add address=203.0.113.0/30 list=PROVIDER-NETWORK
/ip firewall address-list add address=172.16.0.10 list=CE3-VALID-SOURCE
/ip firewall address-list add address=192.168.20.0/24 list=CE3-VALID-SOURCE
/ip firewall address-list add address=172.16.0.14 list=CE4-VALID-SOURCE
/ip firewall address-list add address=192.168.40.0/24 list=CE4-VALID-SOURCE
/ip firewall address-list add address=10.255.0.3 list=SEC-BGP-PEERS
/ip firewall address-list add address=10.255.0.5 list=SEC-BGP-PEERS
/ip firewall address-list add address=10.255.0.6 list=SEC-BGP-PEERS
# Source scope excluded: /ip/firewall/calea
/ip firewall filter add action=log chain=input comment=SEC-SSH-LOG connection-state=new dst-port=22 limit=5,10:packet log-prefix="SEC-SSH " protocol=tcp src-address=!192.168.245.136
/ip firewall filter add action=drop chain=input comment=SEC-SSH-DROP dst-port=22 protocol=tcp src-address=!192.168.245.136
/ip firewall filter add action=log chain=input comment=SEC-WINBOX-LOG connection-state=new dst-port=8291 limit=5,10:packet log-prefix="SEC-WINBOX " protocol=tcp src-address=!192.168.245.136
/ip firewall filter add action=drop chain=input comment=SEC-WINBOX-DROP dst-port=8291 protocol=tcp src-address=!192.168.245.136
/ip firewall filter add action=drop chain=input comment=SEC-BGP-DROP dst-port=179 protocol=tcp src-address-list=!SEC-BGP-PEERS
/ip firewall filter add action=drop chain=input comment=SEC-OSPF-DROP in-interface-list=!SEC-CORE protocol=ospf
/ip firewall filter add action=drop chain=input comment=SEC-LDP-UDP-DROP dst-port=646 in-interface-list=!SEC-CORE protocol=udp
/ip firewall filter add action=drop chain=input comment=SEC-LDP-TCP-DROP dst-port=646 in-interface-list=!SEC-CORE protocol=tcp
/ip firewall filter add action=accept chain=forward comment=CE3-ALLOW-AUTO connection-state=established,related dst-address=192.168.245.136 in-interface=ether3-CE3 src-address=172.16.0.10
/ip firewall filter add action=drop chain=forward comment=CE3-BLOCK-AUTO dst-address=192.168.245.136 in-interface=ether3-CE3
/ip firewall filter add action=accept chain=forward comment=CE3-ALLOW-MON connection-state=established,related dst-address=192.168.245.146 in-interface=ether3-CE3 src-address=172.16.0.10
/ip firewall filter add action=drop chain=forward comment=CE3-BLOCK-MON dst-address=192.168.245.146 in-interface=ether3-CE3
/ip firewall filter add action=accept chain=forward comment=CE4-ALLOW-AUTO connection-state=established,related dst-address=192.168.245.136 in-interface=ether4-CE4 src-address=172.16.0.14
/ip firewall filter add action=drop chain=forward comment=CE4-BLOCK-AUTO dst-address=192.168.245.136 in-interface=ether4-CE4
/ip firewall filter add action=accept chain=forward comment=CE4-ALLOW-MON connection-state=established,related dst-address=192.168.245.146 in-interface=ether4-CE4 src-address=172.16.0.14
/ip firewall filter add action=drop chain=forward comment=CE4-BLOCK-MON dst-address=192.168.245.146 in-interface=ether4-CE4
/ip firewall mangle add action=mark-routing chain=prerouting comment=CE3-SSH-ether1-P1 dst-address=172.16.0.10 dst-port=22 in-interface=ether1-P1 new-routing-mark=VRF-A passthrough=no protocol=tcp src-address=192.168.245.136
/ip firewall mangle add action=mark-routing chain=prerouting comment=CE3-ICMP-ether1-P1 dst-address=172.16.0.10 in-interface=ether1-P1 new-routing-mark=VRF-A passthrough=no protocol=icmp src-address=192.168.245.136
/ip firewall mangle add action=mark-routing chain=prerouting comment=CE3-SSH-ether2-P2 dst-address=172.16.0.10 dst-port=22 in-interface=ether2-P2 new-routing-mark=VRF-A passthrough=no protocol=tcp src-address=192.168.245.136
/ip firewall mangle add action=mark-routing chain=prerouting comment=CE3-ICMP-ether2-P2 dst-address=172.16.0.10 in-interface=ether2-P2 new-routing-mark=VRF-A passthrough=no protocol=icmp src-address=192.168.245.136
/ip firewall mangle add action=mark-routing chain=prerouting comment=CE4-SSH-ether1-P1 dst-address=172.16.0.14 dst-port=22 in-interface=ether1-P1 new-routing-mark=VRF-B passthrough=no protocol=tcp src-address=192.168.245.136
/ip firewall mangle add action=mark-routing chain=prerouting comment=CE4-ICMP-ether1-P1 dst-address=172.16.0.14 in-interface=ether1-P1 new-routing-mark=VRF-B passthrough=no protocol=icmp src-address=192.168.245.136
/ip firewall mangle add action=mark-routing chain=prerouting comment=CE4-SSH-ether2-P2 dst-address=172.16.0.14 dst-port=22 in-interface=ether2-P2 new-routing-mark=VRF-B passthrough=no protocol=tcp src-address=192.168.245.136
/ip firewall mangle add action=mark-routing chain=prerouting comment=CE4-ICMP-ether2-P2 dst-address=172.16.0.14 in-interface=ether2-P2 new-routing-mark=VRF-B passthrough=no protocol=icmp src-address=192.168.245.136
/ip firewall mangle add action=mark-routing chain=prerouting comment=CE3-SNMP-ether1-P1 dst-address=172.16.0.10 dst-port=161 in-interface=ether1-P1 new-routing-mark=VRF-A passthrough=no protocol=udp src-address=192.168.245.146
/ip firewall mangle add action=mark-routing chain=prerouting comment=CE3-MON-ICMP-ether1-P1 dst-address=172.16.0.10 in-interface=ether1-P1 new-routing-mark=VRF-A passthrough=no protocol=icmp src-address=192.168.245.146
/ip firewall mangle add action=mark-routing chain=prerouting comment=CE3-SNMP-ether2-P2 dst-address=172.16.0.10 dst-port=161 in-interface=ether2-P2 new-routing-mark=VRF-A passthrough=no protocol=udp src-address=192.168.245.146
/ip firewall mangle add action=mark-routing chain=prerouting comment=CE3-MON-ICMP-ether2-P2 dst-address=172.16.0.10 in-interface=ether2-P2 new-routing-mark=VRF-A passthrough=no protocol=icmp src-address=192.168.245.146
/ip firewall mangle add action=mark-routing chain=prerouting comment=CE4-SNMP-ether1-P1 dst-address=172.16.0.14 dst-port=161 in-interface=ether1-P1 new-routing-mark=VRF-B passthrough=no protocol=udp src-address=192.168.245.146
/ip firewall mangle add action=mark-routing chain=prerouting comment=CE4-MON-ICMP-ether1-P1 dst-address=172.16.0.14 in-interface=ether1-P1 new-routing-mark=VRF-B passthrough=no protocol=icmp src-address=192.168.245.146
/ip firewall mangle add action=mark-routing chain=prerouting comment=CE4-SNMP-ether2-P2 dst-address=172.16.0.14 dst-port=161 in-interface=ether2-P2 new-routing-mark=VRF-B passthrough=no protocol=udp src-address=192.168.245.146
/ip firewall mangle add action=mark-routing chain=prerouting comment=CE4-MON-ICMP-ether2-P2 dst-address=172.16.0.14 in-interface=ether2-P2 new-routing-mark=VRF-B passthrough=no protocol=icmp src-address=192.168.245.146
/ip firewall mangle add action=mark-routing chain=prerouting comment=CE3-RETURN-AUTO connection-state=established,related dst-address=192.168.245.136 in-interface=ether3-CE3 new-routing-mark=main passthrough=no src-address=172.16.0.10
/ip firewall mangle add action=mark-routing chain=prerouting comment=CE3-RETURN-MON connection-state=established,related dst-address=192.168.245.146 in-interface=ether3-CE3 new-routing-mark=main passthrough=no src-address=172.16.0.10
/ip firewall mangle add action=mark-routing chain=prerouting comment=CE4-RETURN-AUTO connection-state=established,related dst-address=192.168.245.136 in-interface=ether4-CE4 new-routing-mark=main passthrough=no src-address=172.16.0.14
/ip firewall mangle add action=mark-routing chain=prerouting comment=CE4-RETURN-MON connection-state=established,related dst-address=192.168.245.146 in-interface=ether4-CE4 new-routing-mark=main passthrough=no src-address=172.16.0.14
/ip firewall raw add action=drop chain=prerouting comment="CE3 Anti-Spoofing" in-interface=ether3-CE3 src-address-list=!CE3-VALID-SOURCE
/ip firewall raw add action=drop chain=prerouting comment="CE4 Anti-Spoofing" in-interface=ether4-CE4 src-address-list=!CE4-VALID-SOURCE
/ip firewall raw add action=drop chain=prerouting comment="Block Customer A to B" dst-address-list=CUSTOMER-B in-interface=ether3-CE3
/ip firewall raw add action=drop chain=prerouting comment="Block Customer B to A" dst-address-list=CUSTOMER-A in-interface=ether4-CE4
/ip firewall raw add action=drop chain=prerouting comment="Protect Provider from CE3" dst-address-list=PROVIDER-NETWORK in-interface=ether3-CE3
/ip firewall raw add action=drop chain=prerouting comment="Protect Provider from CE4" dst-address-list=PROVIDER-NETWORK in-interface=ether4-CE4
/ip route add dst-address=192.168.20.0/24 gateway=172.16.0.10@VRF-A routing-table=VRF-A
/ip route add dst-address=192.168.40.0/24 gateway=172.16.0.14@VRF-B routing-table=VRF-B
/ip route add blackhole comment=CE3-MGMT-ANCHOR dst-address=172.16.0.10/32 routing-table=main
/ip route add blackhole comment=CE4-MGMT-ANCHOR dst-address=172.16.0.14/32 routing-table=main
/ip service set telnet disabled=yes
/ip service set ftp disabled=yes
/ip service set www disabled=yes
/ip service set ssh address=192.168.245.136/32
/ip service set api disabled=yes
/ip service set api-ssl disabled=yes
/ip ssh set strong-crypto=yes
/mpls interface add interface=ether1-P1 mpls-mtu=1508
/mpls interface add interface=ether2-P2 mpls-mtu=1508
/mpls ldp add afi=ip lsr-id=10.255.0.4 transport-addresses=10.255.0.4
/mpls ldp interface add interface=ether1-P1
/mpls ldp interface add interface=ether2-P2
/routing bgp connection add address-families=vpnv4 as=65000 local.address=10.255.0.4 .role=ibgp name=VPNv4-TO-PE1 remote.address=10.255.0.3/32 .as=65000 router-id=10.255.0.4
/routing bgp connection add address-families=vpnv4 as=65000 disabled=no input.filter="" local.address=10.255.0.4 .role=ibgp name=VPNv4-TO-EDGE remote.address=10.255.0.5/32 .as=65000 router-id=10.255.0.4
/routing bgp connection add address-families=vpnv4 as=65000 disabled=no input.filter="" local.address=10.255.0.4 .role=ibgp name=VPNv4-TO-BGP-EDGE2 remote.address=10.255.0.6/32 .as=65000 router-id=10.255.0.4 routing-table=main
/routing bgp vpn add export-route-targets=65000:100 import-route-targets=65000:100 label-allocation-policy=per-vrf redistribute=connected,static route-distinguisher=65000:102 vrf=VRF-A
/routing bgp vpn add export-route-targets=65000:200 import-route-targets=65000:200 label-allocation-policy=per-vrf redistribute=connected,static route-distinguisher=65000:202 vrf=VRF-B
/routing filter rule add chain=VPN-PRIMARY-IN rule="if (dst == 0.0.0.0/0) { set distance 200; set bgp-local-pref 200; accept }"
/routing filter rule add chain=VPN-PRIMARY-IN rule=accept
/routing filter rule add chain=VPN-BACKUP-IN rule="if (dst == 0.0.0.0/0) { set distance 210; set bgp-local-pref 100; accept }"
/routing filter rule add chain=VPN-BACKUP-IN rule=accept
/routing filter rule add chain=CE-MGMT-OSPF-OUT comment=CE3-MGMT-EXPORT rule="if (dst == 172.16.0.10/32) { accept }"
/routing filter rule add chain=CE-MGMT-OSPF-OUT comment=CE4-MGMT-EXPORT rule="if (dst == 172.16.0.14/32) { accept }"
/routing filter rule add chain=CE-MGMT-OSPF-OUT rule=reject
/routing ospf interface-template add area=Backbone cost=10 disabled=no interfaces=ether1-P1 networks=10.0.0.16/30 type=ptp
/routing ospf interface-template add area=Backbone cost=10 disabled=no interfaces=ether2-P2 networks=10.0.0.24/30 type=ptp
/routing ospf interface-template add area=Backbone cost=10 disabled=no interfaces=Loopback networks=10.255.0.4/32 passive
/snmp set contact=NOC enabled=yes location=ISP-LAB
/system identity set name=PE2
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
