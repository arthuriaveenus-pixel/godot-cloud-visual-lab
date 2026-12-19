#!/usr/bin/env python3
"""Try rich image display in Python-capable Claude execution frontends."""
import argparse
from pathlib import Path
p = argparse.ArgumentParser()
p.add_argument('image')
a = p.parse_args()
path = Path(a.image)
if not path.is_file():
    raise SystemExit(f'Image not found: {path}')
try:
    from IPython.display import Image, display
    display(Image(filename=str(path), embed=True))
    print(f'IMAGE_DISPLAY_REQUESTED={path.resolve()}')
except Exception as exc:
    print(f'RICH_IMAGE_DISPLAY_UNAVAILABLE: {exc}')
    print(f'IMAGE_PATH={path.resolve()}')
