"""Check whether credential VALUES leak into the shipped binaries.

Reads the names defined in apicredentials.h and looks for the corresponding
literal values inside the built executables. Constant NAMES appearing in the
binaries are expected and harmless; it is the VALUES that matter.

Usage:  python credscan.py <apicredentials.h> <binary> [<binary> ...]
"""
import os
import re
import sys

SECRET_RE = re.compile(r'#\s*define\s+(\w+)\s+"(.*)"')

# Build-environment fragments that can end up in binaries through __FILE__.
# Add the paths of your own build environment.
PATH_PROBES = [
    # 'C:/path/to/your/build',
]


def load_values(path):
    vals = {}
    with open(path, 'r', encoding='utf-8', errors='replace') as f:
        for line in f:
            m = SECRET_RE.match(line.strip())
            if m:
                vals[m.group(1)] = m.group(2)
    return vals


def main():
    if len(sys.argv) < 3:
        print(__doc__)
        return 1

    creds, binaries = sys.argv[1], sys.argv[2:]
    vals = load_values(creds)

    print('=== values defined in %s ===' % os.path.basename(creds))
    for k, v in vals.items():
        print('  %-32s len=%-4d sample=%s...%s' % (k, len(v), v[:4], v[-3:]))

    print()
    print('=== do these values appear in the shipped binaries? ===')
    for path in binaries:
        if not os.path.exists(path):
            print('[%s] missing' % path)
            continue
        with open(path, 'rb') as f:
            data = f.read()
        print('[%s] %d bytes' % (os.path.basename(path), len(data)))
        leaked = False
        for k, v in vals.items():
            if v.encode('utf-8') in data or v.encode('utf-16-le') in data:
                print('    !! %s present' % k)
                leaked = True
        if not leaked:
            print('    CLEAN')
        for probe in PATH_PROBES:
            if probe.encode('utf-8') in data:
                print('    ~~ path fragment: %s' % probe)
    return 0


if __name__ == '__main__':
    sys.exit(main())
