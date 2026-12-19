#!/usr/bin/env python3
"""Report basic screenshot health metrics; does not replace visual inspection."""
import argparse, json, sys
from pathlib import Path

p = argparse.ArgumentParser()
p.add_argument('image')
p.add_argument('--json', dest='json_path')
a = p.parse_args()
try:
    from PIL import Image, ImageStat
    im = Image.open(a.image).convert('RGB')
    stat = ImageStat.Stat(im)
    sample = im.copy()
    sample.thumbnail((256, 256))
    colors = len(sample.getcolors(maxcolors=1_000_000) or [])
    data = {
        'path': str(Path(a.image).resolve()), 'width': im.width, 'height': im.height,
        'mean_rgb': [round(x, 2) for x in stat.mean],
        'stddev_rgb': [round(x, 2) for x in stat.stddev],
        'sampled_unique_colors': colors,
        'visually_nonuniform': max(stat.stddev) > 1.0 and colors > 4,
        'note': 'Metrics detect empty/flat captures only; an image-capable model must inspect the screenshot.'
    }
except Exception as exc:
    print(f'Could not analyze screenshot metrics: {exc}', file=sys.stderr)
    sys.exit(2)
print(json.dumps(data, indent=2))
if a.json_path:
    Path(a.json_path).write_text(json.dumps(data, indent=2), encoding='utf-8')
