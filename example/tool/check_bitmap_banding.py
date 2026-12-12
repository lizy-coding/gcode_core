"""Check four-row grayscale captures from mixed_gpu_validation.dart."""
import math
import sys
from pathlib import Path

from PIL import Image


def check_strip(folder, *, mixed):
    name = 'strip-mixed' if mixed else 'strip-bitmap'
    before = Image.open(folder / f'{name}-before.png').convert('RGB')
    full = Image.open(folder / f'{name}-full.png').convert('RGB')
    width, height = full.size
    # The one-pixel canvas border and viewport padding total 31 on each side.
    span_x, span_y = (9, 8) if mixed else (6.4, 1.6)
    scale = min((width - 62) / span_x, (height - 62) / span_y)
    left = (width - span_x * scale) / 2 + (2 * scale if mixed else 0)
    top = (height - span_y * scale) / 2 + (scale if mixed else 0)
    failures = 0
    checked = 0
    for column in range(16):
        x = round(left + (column + .5) * .4 * scale)
        transmission = 1 - (96 + column * 10) / 255
        # Include every interior screen row, especially the three scan seams.
        for y in range(math.ceil(top + 1), math.floor(top + 1.6 * scale)):
            expected = [round(c * transmission) for c in before.getpixel((x, y))]
            actual = full.getpixel((x, y))
            failures += any(abs(a - e) > 4 for a, e in zip(actual, expected))
            checked += 1
    print(f'{name}: {failures} mismatches in {checked} interior pixels')
    return checked > 0 and failures == 0


if __name__ == '__main__':
    if len(sys.argv) != 2:
        raise SystemExit('Usage: check_bitmap_banding.py RUN_DIR')
    results = [check_strip(Path(sys.argv[1]), mixed=m) for m in (False, True)]
    raise SystemExit(0 if all(results) else 1)
