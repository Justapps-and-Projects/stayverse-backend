#!/usr/bin/env python3
"""Verify an APK structurally. This does not validate installation or business workflows."""
import argparse
import hashlib
import json
import re
import struct
import subprocess
import zipfile
from pathlib import Path


def elf_alignment(data):
    if data[:4] != b'\x7fELF':
        raise ValueError('native library is not ELF')
    endian = '<' if data[5] == 1 else '>'
    is64 = data[4] == 2
    off = struct.unpack_from(endian + ('Q' if is64 else 'I'), data, 32 if is64 else 28)[0]
    size, count = struct.unpack_from(endian + 'HH', data, 54 if is64 else 42)
    alignments = []
    for i in range(count):
        pos = off + i * size
        if struct.unpack_from(endian + 'I', data, pos)[0] == 1:
            alignments.append(struct.unpack_from(endian + ('Q' if is64 else 'I'), data, pos + (48 if is64 else 28))[0])
    return bool(alignments) and min(alignments) >= 16384


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('apk', type=Path)
    parser.add_argument('--build-tools', required=True, type=Path)
    parser.add_argument('--package', required=True)
    parser.add_argument('--certificate-sha256', required=True, help='Previously approved signing certificate digest; never a password')
    parser.add_argument('--min-version-code', type=int, required=True)
    parser.add_argument('--report', type=Path, required=True)
    args = parser.parse_args()
    failures = []
    def run(tool, *values):
        result = subprocess.run([str(args.build_tools / tool), *values], capture_output=True, text=True, timeout=120)
        if result.returncode:
            failures.append(f'{tool} verification failed (exit {result.returncode})')
        return result.stdout
    badging = run('aapt', 'dump', 'badging', str(args.apk))
    certs = run('apksigner', 'verify', '--print-certs', str(args.apk))
    package = re.search(r"package: name='([^']+)' versionCode='(\d+)' versionName='([^']+)'", badging)
    certificate = re.search(r'certificate SHA-256 digest: ([a-f0-9]+)', certs)
    if not package or package[1] != args.package:
        failures.append('package identifier mismatch')
    if not package or int(package[2]) < args.min_version_code:
        failures.append('version code is below the approved upgrade floor')
    if not certificate or certificate[1].lower() != args.certificate_sha256.replace(':', '').lower():
        failures.append('signing continuity could not be established')
    if 'CN=Android Debug' in certs or 'application-debuggable' in badging:
        failures.append('debug signing or debuggable application is forbidden')
    with zipfile.ZipFile(args.apk) as archive:
        if archive.testzip():
            failures.append('corrupt ZIP member')
        libs = [n for n in archive.namelist() if n.startswith('lib/') and n.endswith('.so')]
        abis = sorted({n.split('/')[1] for n in libs})
        if not {'arm64-v8a', 'armeabi-v7a', 'x86_64'}.issubset(abis):
            failures.append('universal ABI coverage is incomplete')
        unaligned = [n for n in libs if n.split('/')[1] in ('arm64-v8a', 'x86_64') and not elf_alignment(archive.read(n))]
        if unaligned:
            failures.append('64-bit native libraries do not all meet 16 KB ELF alignment')
    run('zipalign', '-c', '-P', '16', '4', str(args.apk))
    report = {
        'artifact': str(args.apk.resolve()), 'size': args.apk.stat().st_size,
        'sha256': hashlib.sha256(args.apk.read_bytes()).hexdigest(),
        'package': package[1] if package else None,
        'versionCode': int(package[2]) if package else None,
        'versionName': package[3] if package else None,
        'certificateSHA256': certificate[1] if certificate else None,
        'abis': abis, 'unalignedLibraries': unaligned, 'failures': failures,
        'structuralStatus': 'FAIL' if failures else 'PASS',
        'installation': 'NOT EXECUTED', 'startup': 'NOT EXECUTED',
        'functionalValidation': 'NOT EXECUTED', 'productionReady': False,
    }
    args.report.parent.mkdir(parents=True, exist_ok=True)
    args.report.write_text(json.dumps(report, indent=2) + '\n')
    print(json.dumps(report, indent=2))
    return bool(failures)


if __name__ == '__main__':
    raise SystemExit(main())
