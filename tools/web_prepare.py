"""Finish the exported web bundle: portal files, brand icons and promo copies."""
from pathlib import Path
import shutil
import sys

root = Path('.')
web = root / 'build/web'
if not (web / 'index.html').is_file():
    sys.exit('build/web/index.html missing; export first')

for name in ['host.js', 'portal-config.js', 'playgama-bridge-config.json', 'playgama-bridge.js']:
    src = root / 'web' / name
    if not src.is_file():
        sys.exit(f'missing web/{name}')
    shutil.copy2(src, web / name)

brand = root / 'assets/brand'
for src_name, dst_name in [('brand_logo.png', 'brand_logo.png'), ('app_icon.png', 'favicon.png'),
                           ('brand_logo.png', 'apple-touch-icon.png')]:
    src = brand / src_name
    if src.is_file():
        shutil.copy2(src, web / dst_name)
    elif dst_name == 'brand_logo.png':
        fallback = root / 'assets/ui/logo_emblem.png'
        if fallback.is_file():
            shutil.copy2(fallback, web / dst_name)

promo = root / 'docs/promo'
if promo.is_dir():
    target = web / 'promo'
    target.mkdir(exist_ok=True)
    for img in promo.iterdir():
        if img.is_file():
            shutil.copy2(img, target / img.name)

shots = root / 'build/shots'
if shots.is_dir():
    target = web / 'promo'
    target.mkdir(exist_ok=True)
    for base in ['home', 'garage', 'cabin', 'wash', 'repair', 'results']:
        for tag in ['tall', 'wide']:
            src = shots / f'{base}_{tag}.png'
            if src.is_file():
                shutil.copy2(src, target / f'screenshot_{base}_{tag}.png')

html = (web / 'index.html').read_text(encoding='utf-8')
for needle in ['playgama-bridge.js', 'host.js', 'GODOT_CONFIG', 'portal-config.js']:
    if needle not in html:
        sys.exit(f'index.html is missing {needle}; wrong HTML shell?')

print('Web bundle:')
total = 0
for f in sorted(web.rglob('*')):
    if f.is_file():
        size = f.stat().st_size
        total += size
        print(f'  {size/1024/1024:7.2f} MB  {f.relative_to(web)}')
print(f'  TOTAL {total/1024/1024:.2f} MB in {(web / "index.pck").stat().st_size/1024/1024:.2f} MB pck')
