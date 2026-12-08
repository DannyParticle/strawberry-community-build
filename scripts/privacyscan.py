"""Scan deliverables for privacy leaks: names, host names, user paths, secrets."""
import os
import re
import sys
import zipfile

# Things that must never appear in anything we publish.
NEEDLES = [
    '李自远',
    'LAPTOP-E6A5R4VR',
    'laptop-e6a5r4vr',
    'AppData\\\\Local\\\\Programs\\\\Strawberry',
    'AppData/Local/Programs/Strawberry',
    'deepseekharness',
    'C:\\\\tmp\\\\sb',
    'C:/tmp/sb',
    'API_CREDENTIALS_ENCRYPTION_KEY',
    'LASTFM_API_SECRET',
    'SPOTIFY_CLIENT_SECRET',
    'GENIUS_CLIENT_SECRET',
    'DISCOGS_CLIENT_SECRET',
    'MUSIXMATCH_APP_SECRET',
    'TIDAL_CLIENT_ID',
]

# Anything that looks like a credential value.
SECRET_PATTERNS = [
    re.compile(rb'API_CREDENTIALS_ENCRYPTION_KEY\s*=\s*"?([0-9a-f]{16,})'),
    re.compile(rb'ENC:[A-Za-z0-9+/=]{20,}'),
]


def scan_bytes(label, data):
    hits = []
    for n in NEEDLES:
        b = n.encode('utf-8')
        b16 = n.encode('utf-16-le')
        for enc, blob in (('utf8', b), ('utf16', b16)):
            if blob in data:
                hits.append('%s [%s]' % (n, enc))
    for p in SECRET_PATTERNS:
        m = p.search(data)
        if m:
            hits.append('SECRET-PATTERN %s -> %s' % (p.pattern[:28], m.group(0)[:40]))
    return hits


def main():
    targets = []
    g = r'C:\tmp\sb\github'
    for root, _, files in os.walk(g):
        for f in files:
            targets.append(os.path.join(root, f))
    for f in ['StrawberrySetup-1.2.31-win64.exe',
              'Strawberry-1.2.31-win64-portable.zip']:
        p = os.path.join(r'C:\tmp\sb\dist', f)
        if os.path.exists(p):
            targets.append(p)

    for path in targets:
        name = os.path.relpath(path, r'C:\tmp\sb')
        if path.lower().endswith('.zip'):
            # Scan the archive entry by entry.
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
            print('[%s] zip entries scanned=%d' % (name, len(z.infolist())))
            for b in bad[:20]:
                print('    !! %s' % b)
            if not bad:
                print('    CLEAN')
        else:
            with open(path, 'rb') as f:
                data = f.read()
            h = scan_bytes(name, data)
            print('[%s] %d bytes' % (name, len(data)))
            if h:
                for x in h:
                    print('    !! %s' % x)
            else:
                print('    CLEAN')


if __name__ == '__main__':
    main()
