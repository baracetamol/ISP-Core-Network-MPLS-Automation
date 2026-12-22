# ISP Core Network V3.0

**Dual-ISP resilience · MPLS L3VPN · Network automation · Live NOC monitoring**

An end-to-end service-provider lab built with MikroTik CHR, PNETLab, Ansible, Zabbix and a custom Python/JavaScript dashboard. The project extends the original ISP core to four customer edges, with management, telemetry and backups across 11 routers.

![Logical network architecture](docs/topology.png)

## Architecture

- Dual upstream connectivity using two BGP edge routers.
- Redundant OSPF/MPLS LDP core through P1 and P2.
- MP-BGP VPNv4 and separate VRF-A / VRF-B customer services on PE routers.
- Four customer edges connected to PE1 and PE2.
- Separate AUTO-SRV automation and MON-SRV monitoring roles.
- SNMPv3, constrained SSH automation, encrypted credentials and scheduled configuration backups.

## Verified lab results

| Capability | Result |
|---|---:|
| Centralized inventory | 11/11 |
| Full telemetry audit | 11/11 |
| BGP session endpoints | 14/14 |
| OSPF neighbor endpoints | 18/18 |
| MPLS LDP neighbor endpoints | 18/18 |
| Scoped configuration backups / SHA-256 | 11/11 |
| Protocol monitoring triggers | 32 |

Controlled failover testing showed customer connectivity recover after the primary WAN interruption. Exact convergence time, all-site failover and restore testing remain outside the verified scope. See [verification record](docs/verification.md).

## Repository contents

- `dashboard/` — read-only NOC dashboard reference source, reconstructed for the 11-router topology from the earlier dashboard code and the observed V3 changes.
- `ansible/` — example inventory, collection requirements and non-destructive SSH identity audit.
- `docs/` — architecture, operations and verification notes.

This repository is a sanitized portfolio reference, not a full production configuration or an exact export of the running V3 servers. No live credentials, raw router exports or private backups are included. Validate the reference against your own authorized lab before use.

## Run the reference dashboard

On a trusted test host with Python 3 and a reachable Zabbix API:

```bash
cd dashboard
cp config.example.json config.json
chmod 600 config.json
# Edit config.json locally: set a least-privilege Zabbix API token,
# verify the API URL, and replace the placeholder dashboard password.
python3 app.py --check
python3 app.py
```

Open http://127.0.0.1:8080 and use username `noc` with your locally configured password. Keep it bound to loopback unless you have set up appropriate protected access. The backend reads existing Zabbix hosts, items and problems; it does not provision those objects. The expected host names must match the lab.

## Run the read-only Ansible audit

```bash
cd ansible
ansible-galaxy collection install -r requirements.yml
ansible-playbook -i inventory.example.ini playbooks/health_audit.yml -k
```

Replace example addresses where required. Use verified SSH keys and authorized credentials. The installed lab already uses Vault-based authentication; do not upload the real Vault or password files.

## Operational notes

See [operations and handover](docs/operations.md). The lab's observed service roles, schedules and acceptance results are documented without exporting secrets.
