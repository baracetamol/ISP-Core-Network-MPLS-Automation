# Reference NOC dashboard
Choose V2.0-dashboard for seven managed routers or V3.0-dashboard for eleven. Each contains the Python and browser reference files. Deploy on a dedicated trusted lab machine with Python 3 and existing Zabbix. An API account with least-privilege read access to the intended hosts, items, problems, triggers and history is required.

    cd V3.0-dashboard
    umask 077
    cp config.example.json config.json
    chmod 600 config.json
    # Edit locally: API URL, token, unique dashboard password, bind.
    python3 app.py --check
    python3 app.py

Do not commit local config.json. It binds to 127.0.0.1:8080 by default. Access locally or through a secured SSH tunnel, for example ssh -L 8080:127.0.0.1:8080 user@YOUR_MON_SRV. Dashboard username: noc; password: the one you chose. Do not expose HTTP Basic authentication publicly; HTTPS and hardening are required for wider access.

## Monitoring keys
The dashboard uses live data and marks missing/stale values unknown. Host technical names must match the inventory.

| Metric | Zabbix key / expectation |
|---|---|
| Router availability | icmpping (numeric 0 or 1) |
| Latency / loss | icmppingsec, icmppingloss |
| CPU and memory utilization | system.cpu.util*, vm.memory.util* (percent) |
| Interface traffic | net.if.in[], net.if.out[] (bps) |
| Operational status | net.if.status[ifOperStatus.N] (real ifOperStatus; discovered names must match physical interface names) |
| BGP established endpoints | isp.bgp.established |
| OSPF full endpoints | isp.ospf.full |
| LDP operational endpoints | isp.ldp.operational |

Provide protocol items from measured state, not manual constants. Missing metrics are expected until actual items are configured. The original private collectors/templates are not included. WAN port status alone does not prove Internet reachability or active path.
