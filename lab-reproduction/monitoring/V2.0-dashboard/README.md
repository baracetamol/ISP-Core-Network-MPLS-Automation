# Seven-router NOC dashboard reference

This is the retained earlier Pro dashboard code for the seven-router management scope. It is provided without production configuration, credentials or installation scripts.

Use Python 3, an existing Zabbix API and a least-privilege API account. Copy config.example.json to config.json, chmod 600, and edit the placeholders locally. Then run:

```bash
python3 app.py --check
python3 app.py
```

The default example listens on loopback. HTTP Basic authentication is suitable only on a trusted isolated lab or behind a properly configured HTTPS proxy. Do not expose this service directly to untrusted networks. Never commit config.json.
