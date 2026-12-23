#!/usr/bin/env python3
"""Retain at least one complete export set. Dry run unless --apply."""
import fcntl, os, re, shutil, sys, time
from pathlib import Path
os.umask(0o077)
root=Path.home()/".local/state/isp-lab/backups"
root.mkdir(parents=True,exist_ok=True)
if root.is_symlink() or root.stat().st_mode & 0o077:
    raise SystemExit("Unsafe backup root")
if sys.argv[1:] not in ([],["--apply"]): raise SystemExit("Usage: retention.py [--apply]")
with (root/".lock").open("a") as lock:
    fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
    dirs=sorted((p for p in root.iterdir() if re.fullmatch(r"\d{8}-\d{6}-[A-Za-z0-9]{6}",p.name) and not p.is_symlink() and p.is_dir()
                and all((p/x).is_file() and not (p/x).is_symlink() for x in (".complete","SHA256SUMS"))),key=lambda p:p.name,reverse=True)
    for p in dirs[1:]:
        if time.time()-p.stat().st_mtime > 30*86400:
            print(("DELETE " if "--apply" in sys.argv else "WOULD DELETE ")+p.name)
            if "--apply" in sys.argv: shutil.rmtree(p)
