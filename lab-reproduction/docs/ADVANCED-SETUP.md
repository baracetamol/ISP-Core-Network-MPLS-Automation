# V1.0–V3.0 advanced operations reference

For the full V3.0 reproduction implementation, use the [complete deployment runbook](../deployment/INSTALL.md) and [downloadable kit](https://github.com/baracetamol/ISP-Core-Network-MPLS-Automation/blob/main/lab-reproduction/ISP-Core-Network-V3.0-Complete-Deployment-Kit.zip). The following material remains historical/reference context. The four supporting links to the download, historical verification, monitoring overview and final report open the public GitHub repository; those files are not bundled again in this standalone ZIP.
This guide documents the later functionality. The portfolio contains actual dated verification evidence, and the [final V3.0 network lab package](../V3.0/) now includes the dual-upstream PNETLab topology and all 13 sanitized router configuration extracts. Do not use the V0.0 import as a complete V3.0 deployment.

## V1.0 - dual ISP
The later topology has ISP1, ISP2, BGP-EDGE, BGP-EDGE2, P1, P2, PE1, PE2 and four CEs. NOC-RTR provides management transit. Both edges connect to both P routers. Consult [failover evidence](https://github.com/baracetamol/ISP-Core-Network-MPLS-Automation/blob/main/lab-reproduction/evidence/V1.0/verification.md). The later test showed active PE defaults during simulated primary loss and PC1 Internet connectivity recovery, not zero packet loss or full all-site validation.

## V2.0 / V3.0 - management prerequisites
On a dedicated Ubuntu AUTO-SRV prepare a Python virtual environment and Ansible collections in automation/requirements.yml. Use your own authorized management subnet, routed access and independently verified SSH host keys. Do not turn off SSH host-key checking. Adapt the example inventory to your authorized network.

On each router create a restricted management identity, constrain source to the automation server and configure SNMPv3 authPriv (SHA1/AES in the observed lab) with unique strong passphrases, permitted only from MON-SRV. Do not configure a public community. Confirm ICMP, SSH and SNMP reachability. Explicitly permit the necessary management-plane paths without compromising customer VRF isolation.

On a dedicated MON-SRV deploy a compatible Zabbix server/frontend and register each router by its exact technical host name. Use SNMPv3 and applicable SNMP templates for that server version, plus numeric ICMP items. Consult the official documentation for your selected OS and version:
- https://www.zabbix.com/download
- https://help.mikrotik.com/docs/
- https://docs.ansible.com/

Confirm hosts collect recent values. The dashboard looks for the keys/types documented in [monitoring/README.md](https://github.com/baracetamol/ISP-Core-Network-MPLS-Automation/blob/main/lab-reproduction/monitoring/README.md). Create protocol items from actual read-only routing measurements, not fixed expected numbers.

### V2.0 monitoring scope
BGP-EDGE, BGP-EDGE2, P1, P2, PE1, PE2, NOC-RTR (7).

### V3.0 monitoring scope
The seven above plus CE1–CE4 (11 managed routers). The two simulated upstream ISP devices are separate. See [example inventory](../automation/inventory.example.ini). Once all routers are reachable, use the health audit and reference scoped backup procedure.

### Final testing
Run the audit and verify SNMP/ICMP telemetry for all intended routers. Inspect expected BGP/OSPF/LDP endpoints (14/18/18 in the original lab). Configure alert triggers, validate a controlled event and restore. Test backup restoration only on a disposable clone using separate secure backups. See the [final technical report](https://github.com/baracetamol/ISP-Core-Network-MPLS-Automation/blob/main/lab-reproduction/docs/ISP-Core-Network-V3-Final-Report.docx).

The reference application and scripts do not automatically set up routing, VRFs, management leaks or full Zabbix configuration. Use the [V3.0 installation guide](../V3.0/INSTALL.md) and [router configuration reference](../V3.0/configs/) for the original network-specific routing and VRF behavior. A fresh import has not yet been executed; original server images and Zabbix data are not distributed.
