# V3.0 deployment — operator runbook

## 0. Prerequisites and boundaries

Use a disposable, isolated lab with PNETLab, lawfully obtained CHR RouterOS 7.6 and Cisco IOL L2 images, VPCS and two Ubuntu 24.04 VMs. Suggested starting allocation for each VM: 2 vCPU, 4 GiB RAM, 20 GiB disk (increase MON-SRV for history). PNETLab resources depend on the actual node images. Allow controlled Internet access only to obtain dependencies or test authorized upstream NAT. Never attach this topology to a corporate or production LAN. Do not install over a working deployment. All new services are local to the dedicated lab user or loopback; the Docker daemon is privileged. Inspect the scripts before executing. Keep console access and snapshots throughout.

**Fixed management subnet:** AUTO-SRV 192.168.245.136/24, MON-SRV 192.168.245.146/24, NOC-RTR 192.168.245.143/24. Use a dedicated host-only segment, distinct from Docker 172.31.240.0/24 and all LAN/VPN networks. Reserve NOC-RTR's existing DHCP address or set an appropriate static address after removing its DHCP client intentionally. The original PE routing marks and management restrictions require these exact source IPs. To change them, review all router configs, firewall source matches, route anchors, SNMP setup and scripts first. Do not create a conflicting route or change your Internet default gateway. The external WAN links are isolated by default.

## 1. Network first

Follow [V3.0 network installation](../V3.0/INSTALL.md), including import from the standalone PNETLab ZIP, interface mapping, 13 router references, SW1/SW2 and PC examples. Read [publication changes](../V3.0/PUBLICATION-CHANGES.md). On fresh routers, confirm names, interface IPs, OSPF/LDP, MP-BGP and customer isolation. Obtain the expected active WAN routes before enabling the health script schedulers as described there. Use licensed local images; never import into production. The two upstream routers are not in the managed inventory.

Unpack the downloadable kit on both Ubuntu VMs. Commands below run from the extracted kit root (or the repository's lab-reproduction directory).

## 2. Both Ubuntu VMs — routes

Ensure each VM has a real reachable management interface with its prescribed address; inspect `ip -br address`, `ip route` and confirm NOC-RTR's management-side address in its console. Replace ens33 with your actual interface.

AUTO-SRV:

```bash
sudo apt update
sudo apt install -y python3 python3-venv python3-pip openssh-client util-linux
sudo bash deployment/scripts/install-routes.sh ens33 192.168.245.136
```

MON-SRV:

```bash
sudo apt update
sudo apt install -y python3 openssh-server snmp
sudo bash deployment/scripts/install-routes.sh ens33 192.168.245.146
```

The route service adds eight specific routes via NOC-RTR, not a default route. It refuses conflicting routes. Test all 11 addresses from each VM; resolve L2/ARP and VRF return-path issues before proceeding. Refer to [inventory](../automation/inventory.example.ini) for exact targets.

## 3. AUTO-SRV — Ansible and private credentials

```bash
bash deployment/scripts/install-auto.sh
python3 ~/.local/share/isp-lab/scripts/init_credentials.py
```

This initializes a new local venv, collections and service definitions; the generated configuration is outside Git. The second command creates eleven separate random SSH passwords and separate SNMPv3 auth/privacy secrets, an encrypted Vault plus private local vault password file. Keep all of ~/.config/isp-lab mode 0700 and files mode 0600; back up the vault material securely off-repository. If initialization fails, review the private files before retrying; it intentionally refuses overwrite.

From local console, review and securely transfer **only the matching** generated file ~/.config/isp-lab/bootstrap/ROUTER.rsc to each router. These files contain plaintext secrets. Use a secure local file-transfer method, run once on each fresh lab router, verify identity, restricted SSH group and SNMPv3 settings, then remove the temporary router file. Do not paste credentials into chat, logs or shell arguments. The bootstrap creates a read-only SSH account restricted to AUTO-SRV; SNMPv3 SHA1/AES authPriv read access is restricted to MON-SRV (legacy RouterOS 7.6 compatibility). The default community remains disabled. It deliberately restricts the SSH service to AUTO-SRV. Verify local console recovery. If the site already has a custom account or active community, do not run this bootstrap; review individually.

Enroll keys **independently** before using Ansible: compare each router's SSH host key fingerprint against its trusted local console/secure source, then store the verified key in ~/.ssh/known_hosts. A scan alone is not verification. Do not disable host-key checking or accept unexpected changes. Confirm the matching address for each identity.

```bash
H="$HOME/.local/share/isp-lab"
"$H/scripts/ansible-run.sh" "$H/playbooks/health_audit.yml"
"$H/scripts/run-backup.sh"
python3 "$H/scripts/retention.py"
```

Confirm 11/11 identities and `.complete` plus all SHA-256 entries in the new mode-0700 backup directory. Read-only export on your CHR build may be incomplete: do not grant broad write/sensitive permissions to make a test pass. Investigate from console. These are scoped terminal text captures, potentially wrapped; not guaranteed restore-ready. For disaster recovery generate securely stored, device-specific export-file / encrypted binary backups using a separately authorized account; verify a clean disposable restore.

## 4. MON-SRV — Zabbix

Install Docker Engine and Compose plugin according to [Docker's Ubuntu instructions](https://docs.docker.com/engine/install/ubuntu/). Configure access for the dedicated trusted lab user (Docker group access is root-equivalent), then run:

```bash
bash deployment/scripts/install-mon.sh
cd ~/.local/share/isp-lab-mon
docker compose ps
```

The bundled Compose file uses official Zabbix 7.0 LTS images and PostgreSQL 16, with persistent database storage. Image tags track their maintenance series rather than immutable digests. Pin tested image digests for long-term exact reproducibility. The DB password is generated locally; the database and trapper are not published. The Zabbix web UI is only bound to MON-SRV loopback port 8081. Verify Docker packets to routers egress with MON-SRV source address .146, and permit only required SNMP/ICMP from it. If the bridge subnet overlaps your lab, change it and the web-source value consistently.

From your workstation create an SSH tunnel to MON-SRV (use the actual Ubuntu SSH user and independently verify its host key):

```bash
ssh -N -L 8081:127.0.0.1:8081 ubuntu@192.168.245.146
```

Open http://127.0.0.1:8081 and wait for first initialization. Change the default Zabbix administrator credentials immediately; do not expose the interface. In Zabbix create a temporary provisioning token with sufficient host, item, trigger and template permissions. Save the token locally on MON-SRV at ~/.config/isp-lab/provision-token (mode 0600). Securely copy AUTO-SRV's generated bootstrap/snmp.json to MON-SRV ~/.config/isp-lab/snmp.json (mode 0600) via SSH/SFTP after host-key verification. Never copy vault-pass or router password files to MON-SRV.

In Zabbix confirm the precise technical template names (default arguments: Mikrotik by SNMP and ICMP Ping). If the matching RouterOS template has a different technical name, specify `--snmp-template 'EXACT NAME'`; if ICMP is already inherited, supply `--icmp-template ''` only after confirming ICMP items. If absent, import the appropriate official Zabbix 7.0 templates, including dependencies, from the official Zabbix template repository or use the UI. Do not substitute an arbitrary template. Do a dry run before applying:

```bash
cd ~/.local/share/isp-lab-mon
python3 scripts/provision-zabbix.py --token-file ~/.config/isp-lab/provision-token --snmp-file ~/.config/isp-lab/snmp.json
python3 scripts/provision-zabbix.py --token-file ~/.config/isp-lab/provision-token --snmp-file ~/.config/isp-lab/snmp.json --apply
```

It creates the ISP V3 group, 11 SNMPv3 hosts, 16 trapper counters and 32 count/no-data triggers. It checks existing host/port-template identity and refuses incompatible objects, but does not replace existing host credential details. Review existing hosts separately. The frontend address 172.31.240.10 is the trapper allowed-source restriction for API history.push. If using a native Zabbix installation, specify its actual frontend source IP using --web-source and adjust API URL accordingly. Verify SNMPv3 using a private net-snmp configuration or the Zabbix UI, allow discovery/update cycles, then remove/revoke the temporary provisioning token.

## 5. Protocol counters (AUTO-SRV → MON-SRV)

Create a separate Zabbix API user/token restricted to the managed group, permitted to call history.push and no unnecessary configuration methods. On AUTO-SRV store this token as ~/.config/isp-lab/collector-token mode 0600. Use an independently verified MON-SRV SSH host key and a dedicated SSH key/account restricted to the necessary local forwarding. For the SSH alias isp-mon configure HostName 192.168.245.146, User (authorized Ubuntu user), IdentityFile (your private dedicated key), IdentitiesOnly yes and StrictHostKeyChecking yes. Ensure BatchMode succeeds; restrict forwarding on MON-SRV to 127.0.0.1:8081. Keep key material private.

```bash
H="$HOME/.local/share/isp-lab"
T=$(mktemp -d)
"$H/scripts/ansible-run.sh" "$H/playbooks/protocol_audit.yml" -e "collection_dir=$T"
python3 "$H/scripts/collect-protocols.py" "$T"
rm -rf -- "$T"
"$H/scripts/run-protocol.sh"
```

Compare printed counts against direct console `/routing bgp session print detail without-paging`, `/routing ospf neighbor print detail without-paging` and `/mpls ldp neighbor print detail without-paging`. Expected healthy endpoint totals: 14 BGP, 18 OSPF, 18 LDP. The parser accepts recognizable detail flag/state rows; empty or unknown output fails closed and no fabricated zero is submitted. If the format differs, inspect the private output and adapt/test parser before enabling the timer. API pushes are local through a temporary SSH tunnel and each response is checked. After an unsuccessful collection the dashboard must show stale/unknown, with nodata triggers. Test deliberate failures only in your disposable lab.

## 6. Dashboard and full acceptance

Create a separate least-privilege, read-only Zabbix API user/token with visibility of the 11 hosts, items, history and problems. On MON-SRV write token to ~/.config/isp-lab/dashboard-token mode 0600.

```bash
cd ~/.local/share/isp-lab-mon
python3 scripts/configure-dashboard.py
python3 dashboard/app.py --config ~/.config/isp-lab/dashboard.json --check
python3 scripts/verify-telemetry.py
systemctl --user enable --now isp-lab-dashboard.service
```

Dashboard binds to MON-SRV loopback 8080; connect via SSH tunnel:

```bash
ssh -N -L 8080:127.0.0.1:8080 ubuntu@192.168.245.146
```

Open http://127.0.0.1:8080. Username noc; read the unique generated password locally from protected dashboard.json. Never publish its contents. Use HTTPS for any non-loopback deployment. All counts must reflect real Zabbix items. WAN UP denotes an interface observation, not Internet path proof. Allow time for interface discovery, and examine missing/unsupported items rather than forcing healthy status.

## 7. Schedule only after successful tests

On AUTO-SRV:

```bash
systemctl --user enable --now isp-lab-backup.timer isp-lab-retention.timer isp-lab-protocol.timer
systemctl --user list-timers 'isp-lab-*'
journalctl --user -u isp-lab-backup.service -n 40 --no-pager
```

Backup: 02:00 EAT daily. Retention: 03:30 EAT daily; deletes only completed matching sets older than 30 days, always preserves the newest, and shares a lock with backup. Failed/incomplete sets are retained for manual review. Protocol sampling: every five minutes. Enable lingering on each VM only if desired for service operation without a login: `sudo loginctl enable-linger "$USER"`. Check previous cron/systemd schedules to avoid duplicates. Do not delete unrelated jobs. Run a controlled [failover test](FAILOVER.md) and [acceptance checklist](ACCEPTANCE.md), using the [live validation and disaster-recovery sign-off](LIVE-VALIDATION.md).

After successful bootstrap, remove plaintext router credential copies from the temporary transfer locations and from the generated bootstrap directory when no longer needed; retain encrypted vault, protected SNMP material as needed, and locally protected tokens. Safely rotate any accidentally disclosed secrets. Never add operational artifacts to the public repository.

## References
- [Zabbix 7.0 API history.push](https://www.zabbix.com/documentation/7.0/en/manual/api/reference/history/push)
- [Zabbix container installation](https://www.zabbix.com/documentation/7.0/en/manual/installation/containers)
- [Zabbix trapper items](https://www.zabbix.com/documentation/7.0/en/manual/config/items/itemtypes/trapper)
- [Ansible network_cli](https://docs.ansible.com/ansible/latest/collections/ansible/netcommon/network_cli_connection.html)
- [RouterOS OSPF](https://help.mikrotik.com/docs/spaces/ROS/pages/331612216/routing%20ospf)
