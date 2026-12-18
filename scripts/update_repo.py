#!/usr/bin/env python3
"""Rebuild a flat APT repository from released debs, using Python only."""
import argparse
import bz2
from email.utils import formatdate
import gzip
import hashlib
from html import escape
import io
import json
import lzma
from pathlib import Path
import shutil
import re
import tarfile

ROOT = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument('--base-url', default='https://soultired.github.io/tweak/')
parser.add_argument('--packages', type=Path, help='Copy new .deb files from this directory')
args = parser.parse_args()
base = args.base_url.rstrip('/') + '/'
site = ROOT / 'docs'
(site / 'debs').mkdir(parents=True, exist_ok=True)
(site / 'depictions').mkdir(exist_ok=True)
if args.packages:
    for package in args.packages.glob('*.deb'):
        shutil.copy2(package, site / 'debs' / package.name)

def metadata(path):
    raw = path.read_bytes()
    if raw[:8] != b'!<arch>\n':
        raise ValueError(f'Invalid deb: {path}')
    offset = 8
    while offset < len(raw):
        header = raw[offset:offset + 60]
        size = int(header[48:58])
        name = header[:16].decode().strip().rstrip('/')
        payload = raw[offset + 60:offset + 60 + size]
        offset += 60 + size + size % 2
        if name.startswith('control.tar'):
            with tarfile.open(fileobj=io.BytesIO(payload)) as archive:
                control = next(m for m in archive if m.name.lstrip('./') == 'control')
                return archive.extractfile(control).read().decode()
    raise ValueError(f'Missing control: {path}')

catalog = json.loads((ROOT / 'catalog.json').read_text())
known_ids = {package_id for item in catalog for package_id in item['ids']}
entries = []
records = []
for package in sorted((site / 'debs').glob('*.deb')):
    control = metadata(package)
    fields = dict(line.split(': ', 1) for line in control.splitlines() if ': ' in line and not line.startswith(' '))
    if fields['Package'] not in known_ids:
        raise ValueError(f'Unexpected package: {package.name}')
    records.append({**fields, 'file': 'debs/' + package.name})
    data = package.read_bytes()
    extra = {'Filename': 'debs/' + package.name, 'Size': str(len(data)),
             'MD5sum': hashlib.md5(data).hexdigest(),
             'SHA256': hashlib.sha256(data).hexdigest(),
             'SHA512': hashlib.sha512(data).hexdigest()}
    entries.append(control.rstrip() + '\n' + ''.join(f'{k}: {v}\n' for k, v in extra.items()))
if not entries:
    raise ValueError('No packages found')
packages = ('\n'.join(entries) + '\n').encode()
(site / 'Packages').write_bytes(packages)
(site / 'Packages.gz').write_bytes(gzip.compress(packages, mtime=0))
(site / 'Packages.bz2').write_bytes(bz2.compress(packages))
(site / 'Packages.xz').write_bytes(lzma.compress(packages))
release = (f'Origin: aleoo\nLabel: aleoo Repo\nSuite: stable\nCodename: danhiem\n'
           f'Version: 1.0\nArchitectures: iphoneos-arm iphoneos-arm64\nComponents: main\n'
           f'Description: Gói của aleoo cho iPhone 8, iOS 16\nDate: {formatdate(usegmt=True)}\n'
           f'Icon: {base}CydiaIcon.png\n')
for label, digest in [('MD5Sum', hashlib.md5), ('SHA256', hashlib.sha256), ('SHA512', hashlib.sha512)]:
    release += label + ':\n'
    for name in ['Packages', 'Packages.gz', 'Packages.bz2', 'Packages.xz']:
        data = (site / name).read_bytes()
        release += f' {digest(data).hexdigest()} {len(data):16d} {name}\n'
(site / 'Release').write_text(release)
STYLE = ('<style>body{font:16px/1.6 system-ui;background:#0b0d14;color:#e8eaf2;max-width:640px;margin:0 auto;padding:24px}'
         'a{color:#d994bb}img{border-radius:22px}.note{color:#9aa3b8}</style>')
def latest(builds, ids):
    best = {}
    for r in builds:
        key = tuple(map(int, re.findall(r'\d+', r['Version'])))
        if r['Package'] not in best or key > best[r['Package']][0]:
            best[r['Package']] = (key, r)
    return [best[i][1] for i in ids if i in best]

for item in catalog:
    builds = latest([r for r in records if r['Package'] in item['ids']], item['ids'])
    if not builds:
        continue
    version = builds[0]['Version']
    text = item['description']
    depiction = {'class': 'DepictionTabView', 'minVersion': '0.4', 'tintColor': '#b26c91', 'tabs': [
        {'class': 'DepictionStackView', 'tabname': item['name'], 'views': [
            {'class': 'DepictionHeaderView', 'title': item['name']},
            {'class': 'DepictionMarkdownView', 'markdown': text},
            {'class': 'DepictionTableTextView', 'title': 'Phiên bản', 'text': version},
            {'class': 'DepictionTableTextView', 'title': 'Tác giả', 'text': item['author']},
            {'class': 'DepictionTableTextView', 'title': 'Thiết bị', 'text': 'iPhone 8 · iOS 16'},
            {'class': 'DepictionMarkdownView', 'markdown': item['status']}]}]}
    (site / f"depictions/{item['slug']}.json").write_text(json.dumps(depiction, ensure_ascii=False, indent=2) + '\n')
    page = (f'<!doctype html><html lang="vi"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">'
            f'<title>{escape(item["name"])} — aleoo Repo</title>{STYLE}'
            f'<h1>{escape(item["name"])} {escape(version)}</h1>'
            f'<p>Tác giả: {escape(item["author"])}</p><p>{escape(text)}</p><p class="note">{escape(item["status"])}</p>'
            f'<p><a href="{escape(item["source"])}">Mã nguồn</a></p></html>')
    (site / f"depictions/{item['slug']}.html").write_text(page)
print(f'Repository built: {len(entries)} packages; {base}')
