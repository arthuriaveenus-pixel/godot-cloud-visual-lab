#!/usr/bin/env python3
"""Create a side-by-side image and estimate changed pixels between two PNGs."""
import argparse, json
from pathlib import Path
from PIL import Image, ImageChops, ImageEnhance

p = argparse.ArgumentParser()
p.add_argument('before')
p.add_argument('after')
p.add_argument('--out', default='godot-test-output/before-after.png')
p.add_argument('--json', dest='json_path')
a = p.parse_args()
left = Image.open(a.before).convert('RGBA')
right = Image.open(a.after).convert('RGBA')
if left.size != right.size:
    right = right.resize(left.size)
diff = ImageChops.difference(left, right).convert('RGB')
gray = diff.convert('L')
hist = gray.histogram()
total = left.width * left.height
unchanged = hist[0]
changed_pct = 100.0 * (total - unchanged) / total if total else 0.0
highlight = ImageEnhance.Contrast(diff).enhance(4.0)
canvas = Image.new('RGB', (left.width * 2, left.height + 32), (24, 24, 32))
canvas.paste(left.convert('RGB'), (0, 32))
canvas.paste(right.convert('RGB'), (left.width, 32))
canvas.paste(highlight, (0, 0))
out = Path(a.out)
out.parent.mkdir(parents=True, exist_ok=True)
canvas.save(out)
report = {'before': str(Path(a.before).resolve()), 'after': str(Path(a.after).resolve()),
          'changed_pixel_percent_estimate': round(changed_pct, 3), 'diff_image': str(out.resolve()),
          'note': 'This is a pixel-change estimate, not proof that the new image is better.'}
print(json.dumps(report, indent=2))
if a.json_path:
    Path(a.json_path).write_text(json.dumps(report, indent=2), encoding='utf-8')
