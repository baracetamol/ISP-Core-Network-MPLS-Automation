# Eleven-router dashboard reference

This is the reconstructed V3.0 reference implementation. The deployed MON-SRV has additional live configuration not included here. Use the example config, set a least-privilege token and a unique dashboard password locally, and keep the configuration outside public commits.

```bash
cp config.example.json config.json
chmod 600 config.json
# Edit locally before starting.
python3 app.py --check
python3 app.py
```

For trusted isolated lab use; production access requires HTTPS and additional hardening.
