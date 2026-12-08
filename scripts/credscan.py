"""Check whether the real credential VALUES leak into the shipped binaries."""
import os
import re

CREDS = r'C:\tmp\sb\strawberry-1.2.31\src\apicredentials.h'

vals = {}
with open(CREDS, 'r', encoding='utf-8', errors='replace') as f:
    for line in f:
        m = re.match(r'#\s*define\s+(\w+)\s+"(.*)"', line.strip())
        if m:
            vals[m.group(1)] = m.group(2)

print('=== values defined in apicredentials.h ===')
for k, v in vals.items():
    print('  %-32s len=%-4d sample=%s' % (k, len(v), v[:6] + '...' + v[-3:]))

targets = {
    'strawberry.exe': r'C:\tmp\sb\dist\payload\strawberry.exe',
    'installer.exe': r'C:\tmp\sb\dist\StrawberrySetup-1.2.31-win64.exe',
}

print()
print('=== do these values appear in the shipped binaries? ===')
for label, path in targets.items():
    if not os.path.exists(path):
        print('[%s] missing' % label)
        continue
    with open(path, 'rb') as f:
        data = f.read()
    print('[%s] %d bytes' % (label, len(data)))
    for k, v in vals.items():
        found_u8 = v.encode('utf-8') in data
        found_u16 = v.encode('utf-16-le') in data
        if found_u8 or found_u16:
            print('    !! %s  present (utf8=%s utf16=%s)' % (k, found_u8, found_u16))
    # Any build / user path leftovers.
    for probe in ('C:/tmp/sb', 'C:\\tmp\\sb', 'S:/stage', 'S:\\stage',
                  'strawberry-1.2.31', 'LiZiYuan'):
        if probe.encode('utf-8') in data:
            print('    ~~ path fragment: %s' % probe)
