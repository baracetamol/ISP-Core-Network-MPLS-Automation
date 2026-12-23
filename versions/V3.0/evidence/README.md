# V3.0 — Eleven-router operations evidence

Original captures from 22 December 2026, covering the completed customer-edge integration and troubleshooting steps. The final terminal acceptance excerpts are preserved separately below.

[Return to V3.0 project overview](../README.md)

## Final live 11-router NOC dashboard

11/11 router availability and 11/11 SNMP status; zero active problems at capture time; CE1–CE4 are present on topology and inventory. WAN state is unknown and several chart series are still partial in this specific capture. The subsequent terminal audit confirmed full telemetry 11/11.

![Final live 11-router NOC dashboard](01-final-eleven-router-dashboard.webp)

[Open full-resolution screenshot](01-final-eleven-router-dashboard.webp)

## CE4 management connectivity investigation

CE4 and PE2 direct probes timed out and ARP was incomplete during investigation. This records an intermediate failure, not a final health assertion. CE4 later recovered with successful ping from AUTO-SRV.

![CE4 management connectivity investigation](02-ce4-arp-troubleshooting.webp)

[Open full-resolution screenshot](02-ce4-arp-troubleshooting.webp)

## Original PE2 customer-edge port layout

Original PNETLab crop showing PE2–CE3/CE4 and customer PC access links; the management solution retained the topology.

![Original PE2 customer-edge port layout](03-ce-access-topology.webp)

[Open full-resolution screenshot](03-ce-access-topology.webp)

## SSH host-key comparison

Four CE host-key fingerprints matched the previously recorded values. The screenshot ends at the password prompt, not at successful login; subsequent Ansible identity checks passed for all four CEs. No password value is shown.

![SSH host-key comparison](04-ce-ssh-host-key-check.webp)

[Open full-resolution screenshot](04-ce-ssh-host-key-check.webp)

## Final terminal verification

[Read the actual acceptance excerpts (11/11 monitoring, verified backups and timer)](acceptance-transcript.md).

[Complete V3.0 technical report (PDF)](../../../lab-reproduction/docs/ISP-Core-Network-V3-Final-Report.pdf).
