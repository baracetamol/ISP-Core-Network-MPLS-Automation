# V2.0 — Seven-router automation and monitoring evidence

Actual Zabbix and custom NOC dashboard captures from 22 December 2026, before CE1–CE4 were added to centralized management. Values are measurements at capture time; the screenshots are not simulated or recreated.

[Return to V2.0 project overview](../README.md)

## Enhanced live NOC dashboard

Seven routers available, seven SNMP endpoints, zero active problems, two WAN indicators up, BGP 14/14, OSPF 18/18 and LDP 18/18. Port/link status does not independently prove Internet reachability.

![Enhanced live NOC dashboard](03-noc-topology-and-protocols.webp)

[Open full-resolution screenshot](03-noc-topology-and-protocols.webp)

## Native Zabbix monitoring

Zabbix reports seven available hosts and seven available SNMP endpoints. No active problems visible at capture time.

![Native Zabbix monitoring](01-zabbix-seven-routers.webp)

[Open full-resolution screenshot](01-zabbix-seven-routers.webp)

## Initial custom metrics dashboard

Live resource usage, traffic, network latency, loss and seven-router status. Historical graphs reflect the available measurements.

![Initial custom metrics dashboard](02-live-metrics-dashboard.webp)

[Open full-resolution screenshot](02-live-metrics-dashboard.webp)

