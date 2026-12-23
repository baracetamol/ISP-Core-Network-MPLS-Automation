# Publication and import adjustments

The 11 managed exports passed their supplied SHA-256 manifest, including the scope file. The two upstream exports are independently supplied text files. All 13 RouterOS identities match the actual 19-node PNETLab graph.

The original managed router output was wrapped at terminal width 80/81; logical command lines are reassembled, preserving explicit export script continuations. Device software ID lines are omitted. The two CALEA export-error comments per managed router are labeled as source-scope exclusions. The snapshots retain the observed command logic. The import references make the following intentional portability/safety changes.

| Device | Import reference adjustment |
|---|---|
| BGP-EDGE | SNMPv3 community excluded from import; configure unique credentials locally |
| BGP-EDGE | DHCP client on a statically addressed provider/customer port omitted: /ip dhcp-client add interface=ether1-ISP |
| BGP-EDGE | SNMP disabled until authPriv provisioning |
| BGP-EDGE | Upstream health scheduler created disabled; enable after upstream tests |
| BGP-EDGE | Historical scheduler omitted: AUTO-DAILY-EXPORT |
| BGP-EDGE | Historical scheduler omitted: NOC-FINAL-ROLLBACK |
| BGP-EDGE | Health script owner set by local importing operator; script logic retained |
| BGP-EDGE | Legacy on-device export script omitted; use centralized scoped backup |
| BGP-EDGE2 | SNMPv3 community excluded from import; configure unique credentials locally |
| BGP-EDGE2 | DHCP client on a statically addressed provider/customer port omitted: /ip dhcp-client add interface=*1 |
| BGP-EDGE2 | SNMP disabled until authPriv provisioning |
| BGP-EDGE2 | Upstream health scheduler created disabled; enable after upstream tests |
| BGP-EDGE2 | Historical scheduler omitted: AUTO-DAILY-EXPORT |
| BGP-EDGE2 | Health script owner set by local importing operator; script logic retained |
| BGP-EDGE2 | Legacy on-device export script omitted; use centralized scoped backup |
| P1 | SNMPv3 community excluded from import; configure unique credentials locally |
| P1 | DHCP client on a statically addressed provider/customer port omitted: /ip dhcp-client add interface=ether1-EDGE |
| P1 | SNMP disabled until authPriv provisioning |
| P1 | Historical scheduler omitted: AUTO-DAILY-EXPORT |
| P1 | Legacy on-device export script omitted; use centralized scoped backup |
| P2 | SNMPv3 community excluded from import; configure unique credentials locally |
| P2 | DHCP client on a statically addressed provider/customer port omitted: /ip dhcp-client add interface=*1 |
| P2 | SNMP disabled until authPriv provisioning |
| P2 | Historical scheduler omitted: AUTO-DAILY-EXPORT |
| P2 | Legacy on-device export script omitted; use centralized scoped backup |
| PE1 | SNMPv3 community excluded from import; configure unique credentials locally |
| PE1 | DHCP client on a statically addressed provider/customer port omitted: /ip dhcp-client add interface=ether1-P1 |
| PE1 | SNMP disabled until authPriv provisioning |
| PE1 | Historical scheduler omitted: AUTO-DAILY-EXPORT |
| PE1 | Legacy on-device export script omitted; use centralized scoped backup |
| PE2 | SNMPv3 community excluded from import; configure unique credentials locally |
| PE2 | DHCP client on a statically addressed provider/customer port omitted: /ip dhcp-client add interface=ether1-P1 |
| PE2 | SNMP disabled until authPriv provisioning |
| PE2 | Historical scheduler omitted: AUTO-DAILY-EXPORT |
| PE2 | Legacy on-device export script omitted; use centralized scoped backup |
| NOC-RTR | SNMPv3 community excluded from import; configure unique credentials locally |
| NOC-RTR | SNMP disabled until authPriv provisioning |
| NOC-RTR | Historical scheduler omitted: AUTO-DAILY-EXPORT |
| NOC-RTR | Legacy on-device export script omitted; use centralized scoped backup |
| CE1 | SNMPv3 community excluded from import; configure unique credentials locally |
| CE1 | DHCP client on a statically addressed provider/customer port omitted: /ip dhcp-client add interface=ether1-PE1 |
| CE1 | SNMP disabled until authPriv provisioning |
| CE2 | SNMPv3 community excluded from import; configure unique credentials locally |
| CE2 | DHCP client on a statically addressed provider/customer port omitted: /ip dhcp-client add interface=ether1-PE1 |
| CE2 | SNMP disabled until authPriv provisioning |
| CE3 | SNMPv3 community excluded from import; configure unique credentials locally |
| CE3 | DHCP client on a statically addressed provider/customer port omitted: /ip dhcp-client add interface=ether1-PE2 |
| CE3 | SNMP disabled until authPriv provisioning |
| CE4 | SNMPv3 community excluded from import; configure unique credentials locally |
| CE4 | DHCP client on a statically addressed provider/customer port omitted: /ip dhcp-client add interface=ether1-PE2 |
| CE4 | SNMP disabled until authPriv provisioning |

The topology retains every node ID, link endpoint and image/template label. Share metadata and credentials are cleared, virtual CHR identities regenerated, and three external cloud attachments replaced by isolated bridges. The two upstreams connect separately to authorized lab WAN services; the management bridge has no host attached until the operator connects dedicated AUTO-SRV and MON-SRV. Original device images are not included.

The V0.0 switch and VPCS examples are reused because the supplied V3.0 topology shows the same access-port layout; their V3.0 running states were not separately exported. No live import or fresh end-to-end failover test was performed. The original Ubuntu servers and Zabbix database are not part of the exports.
