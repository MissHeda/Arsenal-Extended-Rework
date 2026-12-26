"""scroll_check.py <run folder>: phase scroll. In every picture the engine's bright row of the left list has to stand at the
same height as our strip left of it. Prints top and height of both in pixels (1920x1080)."""
import glob, os, sys
from PIL import Image
def runs(im, x):
    best = (0, 0); start = None
    for y in range(56, 1024):
        r, g, b = im.getpixel((x, y))[:3]
        on = min(r, g, b) > 125 and max(r, g, b) - min(r, g, b) < 14
        if on and start is None: start = y
        if (not on or y == 1023) and start is not None:
            if y - start > best[1]: best = (start, y - start)
            start = None
    return best
bad = 0
for p in sorted(glob.glob(os.path.join(sys.argv[1], "1[2-9][0-9]_sc_*.png"))):
    im = Image.open(p).convert("RGB")
    ours, engine = runs(im, 55), runs(im, 66)
    off = ours[0] - engine[0]
    ok = abs(off) <= 1 and engine[1] > 5
    bad += not ok
    print("ok " if ok else "BAD", os.path.basename(p), "strip", ours, "row", engine, "off", off)
print("bad:", bad)
sys.exit(bad > 0)
