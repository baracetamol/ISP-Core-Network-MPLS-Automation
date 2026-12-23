# Sanitized observed V3.0 snapshot; reference only, not an import script.
# dec/22/2026 19:08:33 by RouterOS 7.6
#
/interface bridge add name=Loopback protocol-mode=none
/interface bridge add name=VRF-A-Loopback protocol-mode=none
/interface bridge add name=VRF-B-Loopback protocol-mode=none
/interface ethernet set [ find default-name=ether1 ] name=ether1-ISP
/interface ethernet set [ find default-name=ether2 ] mtu=1600 name=ether2-P1
/interface ethernet set [ find default-name=ether3 ] mtu=1600 name=ether3-P2
/interface ethernet set [ find default-name=ether4 ] name=ether4-NOC
/interface list add name=SEC-CORE
/interface wireless security-profiles set [ find default=yes ] supplicant-identity=MikroTik
/ip vrf add interfaces=VRF-A-Loopback name=VRF-A
/ip vrf add interfaces=VRF-B-Loopback name=VRF-B
/port set 0 name=serial0
/port set 1 name=serial1
/routing ospf instance add disabled=no in-filter-chain=NOC-UPSTREAM-IN name=ISP-OSPF originate-default=if-installed out-filter-chain=NOC-OSPF-OUT redistribute=static router-id=10.255.0.5
/routing ospf area add disabled=no instance=ISP-OSPF name=Backbone
/routing table add fib name=UPSTREAM-CHECK
/snmp community set [ find default=yes ] read-access=no
/snmp community add addresses=192.168.245.146/32 authentication-protocol=SHA1 encryption-protocol=AES name=zabbix-monitor security=private
/user group add name=automation-read policy=ssh,read,!local,!telnet,!ftp,!reboot,!write,!policy,!test,!winbox,!password,!web,!sniff,!sensitive,!api,!romon,!rest-api
/user group add name=automation-write policy=ssh,read,write,policy,test,!local,!telnet,!ftp,!reboot,!winbox,!password,!web,!sniff,!sensitive,!api,!romon,!rest-api
/user group add name=backup-group policy=ssh,ftp,read,sensitive,!local,!telnet,!reboot,!write,!policy,!test,!winbox,!password,!web,!sniff,!api,!romon,!rest-api
# Source scope excluded: /interface/bridge/calea
/ip neighbor discovery-settings set discover-interface-list=none
/ip settings set send-redirects=no tcp-syncookies=yes
/interface list member add interface=ether2-P1 list=SEC-CORE
/interface list member add interface=ether3-P2 list=SEC-CORE
/ip address add address=203.0.113.2/30 comment="Link to ISP" interface=ether1-ISP network=203.0.113.0
/ip address add address=10.0.0.1/30 comment="Link to P1" interface=ether2-P1 network=10.0.0.0
/ip address add address=10.0.0.5/30 comment="Link to P2" interface=ether3-P2 network=10.0.0.4
/ip address add address=10.255.0.5 comment="Router ID" interface=Loopback network=10.255.0.5
/ip address add address=10.100.0.1/30 comment="NOC Transit" interface=ether4-NOC network=10.100.0.0
/ip dhcp-client add interface=ether1-ISP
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
/ip firewall address-list add address=203.0.113.1 list=SEC-BGP-PEERS
/ip firewall address-list add address=10.255.0.3 list=SEC-BGP-PEERS
/ip firewall address-list add address=10.255.0.4 list=SEC-BGP-PEERS
/ip firewall address-list add address=10.255.0.6 list=SEC-BGP-PEERS
# Source scope excluded: /ip/firewall/calea
/ip firewall filter add action=drop chain=forward comment="Block Customer A to Customer B" dst-address-list=CUSTOMER-B src-address-list=CUSTOMER-A
/ip firewall filter add action=drop chain=forward comment="Block Customer B to Customer A" dst-address-list=CUSTOMER-A src-address-list=CUSTOMER-B
/ip firewall filter add action=drop chain=forward comment="Protect Provider from Customer A" dst-address-list=PROVIDER-NETWORK src-address-list=CUSTOMER-A
/ip firewall filter add action=drop chain=forward comment="Protect Provider from Customer B" dst-address-list=PROVIDER-NETWORK src-address-list=CUSTOMER-B
/ip firewall filter add action=drop chain=input comment="Protect EDGE from Customer A" src-address-list=CUSTOMER-A
/ip firewall filter add action=drop chain=input comment="Protect EDGE from Customer B" src-address-list=CUSTOMER-B
/ip firewall filter add action=log chain=input comment=SEC-SSH-LOG connection-state=new dst-port=22 limit=5,10:packet log-prefix="SEC-SSH " protocol=tcp src-address=!192.168.245.136
/ip firewall filter add action=drop chain=input comment=SEC-SSH-DROP dst-port=22 protocol=tcp src-address=!192.168.245.136
/ip firewall filter add action=log chain=input comment=SEC-WINBOX-LOG connection-state=new dst-port=8291 limit=5,10:packet log-prefix="SEC-WINBOX " protocol=tcp src-address=!192.168.245.136
/ip firewall filter add action=drop chain=input comment=SEC-WINBOX-DROP dst-port=8291 protocol=tcp src-address=!192.168.245.136
/ip firewall filter add action=drop chain=input comment=SEC-BGP-DROP dst-port=179 protocol=tcp src-address-list=!SEC-BGP-PEERS
/ip firewall filter add action=drop chain=input comment=SEC-OSPF-DROP in-interface-list=!SEC-CORE protocol=ospf
/ip firewall filter add action=drop chain=input comment=SEC-LDP-UDP-DROP dst-port=646 in-interface-list=!SEC-CORE protocol=udp
/ip firewall filter add action=drop chain=input comment=SEC-LDP-TCP-DROP dst-port=646 in-interface-list=!SEC-CORE protocol=tcp
/ip firewall mangle add action=mark-connection chain=postrouting comment="Mark Customer A Internet Connections" connection-mark=no-mark new-connection-mark=CONN-CUSTOMER-A out-interface=ether1-ISP passthrough=yes src-address-list=CUSTOMER-A
/ip firewall mangle add action=mark-connection chain=postrouting comment="Mark Customer B Internet Connections" connection-mark=no-mark new-connection-mark=CONN-CUSTOMER-B out-interface=ether1-ISP passthrough=yes src-address-list=CUSTOMER-B
/ip firewall mangle add action=mark-routing chain=prerouting comment="Return Traffic to VRF-A" connection-mark=CONN-CUSTOMER-A in-interface=ether1-ISP new-routing-mark=VRF-A passthrough=no
/ip firewall mangle add action=mark-routing chain=prerouting comment="Return Traffic to VRF-B" connection-mark=CONN-CUSTOMER-B in-interface=ether1-ISP new-routing-mark=VRF-B passthrough=no
/ip firewall nat add action=src-nat chain=srcnat comment="Loopback Internet NAT" out-interface=ether1-ISP src-address=10.255.0.0/24 to-addresses=203.0.113.2
/ip firewall nat add action=src-nat chain=srcnat comment="Core Internet NAT" out-interface=ether1-ISP src-address=10.0.0.0/24 to-addresses=203.0.113.2
/ip firewall nat add action=src-nat chain=srcnat comment="Customer A Internet NAT" out-interface=ether1-ISP src-address-list=CUSTOMER-A to-addresses=203.0.113.2
/ip firewall nat add action=src-nat chain=srcnat comment="Customer B Internet NAT" out-interface=ether1-ISP src-address-list=CUSTOMER-B to-addresses=203.0.113.2
/ip route add comment="VRF-A Internet Default" disabled=no distance=1 dst-address=0.0.0.0/0 gateway=203.0.113.1@main routing-table=VRF-A
/ip route add comment="VRF-B Internet Default" disabled=no distance=1 dst-address=0.0.0.0/0 gateway=203.0.113.1@main routing-table=VRF-B
/ip route add comment="Automation Server" dst-address=192.168.245.136/32 gateway=10.100.0.2
/ip route add comment=Health-Probe-8.8.8.8 dst-address=8.8.8.8/32 gateway=203.0.113.1@main routing-table=UPSTREAM-CHECK
/ip route add comment=Health-Probe-1.1.1.1 dst-address=1.1.1.1/32 gateway=203.0.113.1@main routing-table=UPSTREAM-CHECK
/ip route add comment=MON-SRV-RETURN dst-address=192.168.245.146/32 gateway=10.100.0.2
/ip service set telnet disabled=yes
/ip service set ftp disabled=yes
/ip service set www disabled=yes
/ip service set ssh address=192.168.245.136/32
/ip service set api disabled=yes
/ip service set api-ssl disabled=yes
/ip ssh set strong-crypto=yes
/mpls interface add interface=ether2-P1 mpls-mtu=1508
/mpls interface add interface=ether3-P2 mpls-mtu=1508
/mpls ldp add afi=ip lsr-id=10.255.0.5 transport-addresses=10.255.0.5
/mpls ldp interface add interface=ether2-P1
/mpls ldp interface add interface=ether3-P2
/routing bgp connection add address-families=ip as=65000 input.filter=EDGE-IN local.address=203.0.113.2 .role=ebgp name=eBGP-TO-ISP output.filter-chain=EDGE-OUT remote.address=203.0.113.1/32 .as=65001 router-id=10.255.0.5
/routing bgp connection add address-families=vpnv4 as=65000 disabled=no input.filter=VPN-EDGE-IN local.address=10.255.0.5 .role=ibgp name=VPNv4-TO-PE1 output.filter-chain=VPN-DEFAULT-OUT remote.address=10.255.0.3/32 .as=65000 router-id=10.255.0.5
/routing bgp connection add address-families=vpnv4 as=65000 disabled=no input.filter=VPN-EDGE-IN local.address=10.255.0.5 .role=ibgp name=VPNv4-TO-PE2 output.filter-chain=VPN-DEFAULT-OUT remote.address=10.255.0.4/32 .as=65000 router-id=10.255.0.5
/routing bgp connection add address-families=vpnv4 as=65000 disabled=no input.filter=VPN-EDGE-IN local.address=10.255.0.5 .role=ibgp name=VPNv4-TO-BGP-EDGE2 output.filter-chain=VPN-DEFAULT-OUT remote.address=10.255.0.6/32 .as=65000 router-id=10.255.0.5 routing-table=main
/routing bgp vpn add export-route-targets=65000:100 import-route-targets=65000:100 label-allocation-policy=per-vrf redistribute=static route-distinguisher=65000:103 vrf=VRF-A
/routing bgp vpn add export-route-targets=65000:200 import-route-targets=65000:200 label-allocation-policy=per-vrf redistribute=static route-distinguisher=65000:203 vrf=VRF-B
/routing filter rule add chain=EDGE-IN rule="if (dst == 0.0.0.0/0 && bgp-as-path ^65001\$) { append bgp-communities 65000:1000; accept }"
/routing filter rule add chain=EDGE-IN rule=reject
/routing filter rule add chain=EDGE-OUT rule=reject
/routing filter rule add chain=NOC-OSPF-OUT comment=MON-SRV-OSPF rule="if (dst == 192.168.245.146/32) { accept }"
/routing filter rule add chain=NOC-OSPF-OUT rule="if (dst == 192.168.245.136/32) { accept }"
/routing filter rule add chain=NOC-OSPF-OUT comment=NOC-DEFAULT-METRIC rule="if (dst == 0.0.0.0/0) { set ospf-ext-type type1; set ospf-ext-metric 10; accept }"
/routing filter rule add chain=NOC-OSPF-OUT rule=reject
/routing filter rule add chain=VPN-DEFAULT-OUT rule="if (dst == 0.0.0.0/0) { set bgp-local-pref 200; accept }"
/routing filter rule add chain=VPN-DEFAULT-OUT rule=accept
/routing filter rule add chain=VPN-EDGE-IN rule="if (dst == 0.0.0.0/0) { reject }"
/routing filter rule add chain=VPN-EDGE-IN rule=accept
/routing filter rule add chain=NOC-UPSTREAM-IN rule="if (dst == 0.0.0.0/0) { reject }"
/routing filter rule add chain=NOC-UPSTREAM-IN rule=accept
/routing ospf interface-template add area=Backbone cost=10 disabled=no interfaces=ether2-P1 networks=10.0.0.0/30 type=ptp
/routing ospf interface-template add area=Backbone cost=10 disabled=no interfaces=ether3-P2 networks=10.0.0.4/30 type=ptp
/routing ospf interface-template add area=Backbone cost=10 disabled=no interfaces=Loopback networks=10.255.0.5/32 passive
/routing rule add action=lookup-only-in-table comment=Health-Probe-8.8.8.8 dst-address=8.8.8.8/32 src-address=203.0.113.2/32 table=UPSTREAM-CHECK
/routing rule add action=lookup-only-in-table comment=Health-Probe-1.1.1.1 dst-address=1.1.1.1/32 src-address=203.0.113.2/32 table=UPSTREAM-CHECK
/snmp set contact=NOC enabled=yes location=ISP-LAB
/system identity set name=BGP-EDGE
/system scheduler add interval=10s name=UPSTREAM-HEALTH-SCHEDULER on-event="/system script run UPSTREAM-HEALTH" policy=read,write,test start-time=startup
/system scheduler add interval=1d name=AUTO-DAILY-EXPORT on-event="/system script run AUTO-CONFIG-EXPORT" policy=ftp,read,write,policy,test,password,sensitive start-date=dec/21/2026 start-time=02:00:00
/system scheduler add name=NOC-FINAL-ROLLBACK on-event="/interface enable ether1-ISP" policy=read,write,test start-date=dec/22/2026 start-time=18:02:10
/system script add dont-require-permissions=no name=UPSTREAM-HEALTH owner=automation-deploy policy=read,write,test source=" :local gw \"203.0.113.1\"; :local src \"203.0.113.2\"; :local wan \"ether1-ISP\"; :local healthy false; :local bgpDefault [/ip route find where dst-address=\"0.0.0.0/0\" and routing-table=\"main\" and bgp=yes and active=yes and gateway=\$gw]; :if ([:len \$bgpDefault] > 0) do={ :local probe1 [/ping address=8.8.8.8 src-address=\$src interface=\$wan count=2]; :local probe2 [/ping address=1.1.1.1 src-address=\$src interface=\$wan count=2]; :if ((\$probe1 > 0) || (\$probe2 > 0)) do={ :set healthy true; }; }; :foreach vrf in={\"VRF-A\";\"VRF-B\"} do={ :local routeID [/ip route find where comment=(\$vrf . \" Internet Default\")]; :if ([:len \$routeID] = 1) do={ :if (\$healthy = true) do={ :if ([/ip route get \$routeID disabled] = true) do={ /ip route enable \$routeID; :log warning (\"UPSTREAM-UP: \" . \$vrf); }; } else={ :if ([/ip route get \$routeID disabled] = false) do={ /ip route disable \$routeID; :log warning (\"UPSTREAM-DOWN: \" . \$vrf); }; }; }; }; "
/system script add dont-require-permissions=no name=AUTO-CONFIG-EXPORT owner=admin policy=ftp,read,write,policy,test,password,sensitive source="\
    \n    :local routerName [/system identity get name];\
    \n    :local fileName (\$routerName . \"-AUTO\");\
    \n    /export file=\$fileName;\
    \n    :log info (\"AUTO-EXPORT completed: \" . \$routerName);\
    \n"
/tool mac-server set allowed-interface-list=none
/tool mac-server mac-winbox set allowed-interface-list=none
/tool mac-server ping set enabled=no
