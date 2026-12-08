"""Scan deliverables for privacy leaks: names, host names, user paths, secrets.

Add your own identifiers to PERSONAL_NEEDLES before publishing. The strings
listed there are what the scanner looks FOR, so keeping them generic in the
repository avoids naming anyone in public.

Usage:  python privacyscan.py [path ...]
"""
import os
import re
import sys
import zipfile

# ---------------------------------------------------------------------------
# Add the values that must never appear in anything you publish, for example:
#   PERSONAL_NEEDLES = ['your-user-name', 'YOUR-HOST-NAME']
# The default list is intentionally free of anyone's real identity.
# ---------------------------------------------------------------------------
PERSONAL_NEEDLES = [
    # '<your windows user name>',
    # '<your machine name>',
]

# Machine-independent fragments that should not ship either. Add the folder
# names and build paths of your own environment.
PATH_NEEDLES = [
    # 'your-workspace-folder',
    # 'C:/path/to/your/build',
    'strawberry-1.2.31',
]

# Constant NAMES that appear in documentation and in this very script; their
# presence is expected and is not treated as a leak. The scan only flags the
# VALUES, checked by credscan.py.
SECRET_PATTERNS = [
    re.compile(rb'API_CREDENTIALS_ENCRYPTION_KEY\s*=\s*"?([0-9a-f]{16,})'),
    re.compile(rb'ENC:[A-Za-z0-9+/=]{20,}'),
]


def scan_bytes(label, data):
    hits = []
    for n in PERSONAL_NEEDLES + PATH_NEEDLES:
        for enc, blob in (('utf8', n.encode('utf-8')),
                          ('utf16', n.encode('utf-16-le'))):
            if blob in data:
                hits.append('%s [%s]' % (n, enc))
    for p in SECRET_PATTERNS:
        m = p.search(data)
        if m:
            hits.append('SECRET-PATTERN -> %s' % m.group(0)[:40])
    return hits


def main():
    if len(sys.argv) > 1:
        targets = sys.argv[1:]
    else:
        targets = []
        for root, _, files in os.walk('.'):
            for f in files:
                targets.append(os.path.join(root, f))

    for path in targets:
        if path.lower().endswith('.zip'):
            bad = []
            with zipfile.ZipFile(path) as z:
                for info in z.infolist():
                    try:
                        data = z.read(info)
                    except Exception:
                        continue
                    h = scan_bytes(info.filename, data)
                    if h:
                        bad.append('%s -> %s' % (info.filename, '; '.join(h)))
            print('[%s] zip entries scanned=%d' % (path, len(z.infolist())))
            for b in bad[:20]:
                print('    !! %s' % b)
            if not bad:
                print('    CLEAN')
        else:
            with open(path, 'rb') as f:
                data = f.read()
            h = scan_bytes(path, data)
            print('[%s] %d bytes' % (path, len(data)))
            if h:
                for x in h:
                    print('    !! %s' % x)
            else:
                print('    CLEAN')


if __name__ == '__main__':
    main()
