#!/usr/bin/env python3
"""Conservative integrity check for private scoped exports; not a secret scanner."""
import hashlib
import os
import re
import sys
from pathlib import Path

HOSTS = ('BGP-EDGE', 'BGP-EDGE2', 'P1', 'P2', 'PE1', 'PE2',
         'NOC-RTR', 'CE1', 'CE2', 'CE3', 'CE4')
ALLOWED_ERRORS = {'/interface/bridge/calea', '/ip/firewall/calea'}
MARKER = 'ISP-SCOPED-EXPORT-END'

def export_body(data, host):
    if any(ord(c) < 32 and c not in "\n\r\t" for c in data):
        raise ValueError("unexpected terminal control codes")
    lines = data.splitlines()
    start = next((i for i, line in enumerate(lines)
                  if re.match(r'^#.*RouterOS\b', line)), None)
    if start is None or not lines or lines[-1].strip() != MARKER:
        raise ValueError('missing header or completion marker')
    body = '\n'.join(lines[start:-1]) + '\n'
    if '-- [Q' in body or any(ord(c) < 32 and c not in '\n\t' for c in body):
        raise ValueError('unexpected pager/control codes')
    if not re.search(r'(?m)^/ip address(?:[ \t]+add\b|[ \t]*$)', body):
        raise ValueError('missing IP address section')
    if not re.search(r'(?m)^/system identity(?:[ \t]*\n[ \t]*|[ \t]+)set[ \t]+name="?'
                     + re.escape(host) + r'"?\s*$', body):
        raise ValueError('missing matching identity')
    errors = re.findall(r'^\s*#error exporting\s+(\S+)\s*$', body, re.M | re.I)
    if len(re.findall(r'^\s*#error exporting', body, re.M | re.I)) != len(errors):
        raise ValueError('unrecognized export error')
    if not set(errors).issubset(ALLOWED_ERRORS):
        raise ValueError('unexpected export error')
    return body

def main():
    if len(sys.argv) != 2:
        raise SystemExit('usage: verify_exports.py PRIVATE_BACKUP_DIR')
    root = Path(sys.argv[1]).resolve()
    if not root.is_dir() or root.stat().st_mode & 0o077:
        raise SystemExit('backup directory must exist with permissions 0700')
    if any((root/x).exists() for x in ('.complete', 'SHA256SUMS', 'BACKUP_SCOPE.txt')):
        raise SystemExit('use a fresh backup directory')
    originals = {}
    for host in HOSTS:
        try:
            p = root / (host + '.raw')
            if p.is_symlink() or not p.is_file():
                raise ValueError('missing raw export')
            originals[host] = export_body(p.read_text(), host)
        except (OSError, UnicodeError, ValueError) as exc:
            print(f'FAIL {host}: {type(exc).__name__}', file=sys.stderr)
    if len(originals) != len(HOSTS):
        raise SystemExit('incomplete backup; no completion marker written')
    scope = ('Private scoped RouterOS text exports. CALEA sections may be unavailable.\n'
             'Terminal-wrapped text may need repair; do not directly import.\n'
             'No binary recovery, secret completeness or restore test is claimed.\n')
    files = {host + '.rsc': data.encode() for host, data in originals.items()}
    files['BACKUP_SCOPE.txt'] = scope.encode()
    os.umask(0o077)
    for name, data in files.items():
        with (root / name).open('xb') as out:
            out.write(data)
    sums = ''.join(f'{hashlib.sha256(data).hexdigest()}  {name}\n'
                   for name, data in files.items())
    with (root/'SHA256SUMS').open('x') as f:
        f.write(sums)
    for name, data in files.items():
        if hashlib.sha256((root/name).read_bytes()).digest() != hashlib.sha256(data).digest():
            raise SystemExit('checksum failure')
    with (root/'.complete').open('x') as f:
        f.write('verified scoped text exports\n')
    print(f'Verified {len(originals)}/{len(HOSTS)} scoped exports')

if __name__ == '__main__':
    main()
