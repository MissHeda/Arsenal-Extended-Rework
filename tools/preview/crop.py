"""Cuts the pictures for the preview box of the settings window out of a run of the phase "preview" (2560x1440).
    python tools/preview/crop.py <run folder>[,<later run of a part>] <output folder>      -> <setting>_0.png / _1.png, 512x512, and sheet.png
Then: hemtt utils paa convert x.png addons/core/ui/preview/x.paa
Off and on show the same items at the same scale. Where only empty space lies between the row and its option panel, it is left out."""
import re, os, sys, time
from PIL import Image, ImageDraw
runs, out = sys.argv[1].split(','), sys.argv[2]
os.makedirs(out, exist_ok=True)
rect, where, late_ones = {}, {}, {}
for run in runs:
    log = open(os.path.join(run, 'log.txt'), encoding='utf-8', errors='replace').read()
    wait = 20 if log.count('AXRTEST SHOT') < 10 else 9
    rect.update({m[1]: [eval(x) for x in m[2].split('|')] for m in re.finditer(r'pvrect pv_(\w+)\|(\S+)', log)})   # list 13, 14, 15, panels left, right
    for m in re.finditer(r'(\d+):(\d+):(\d+) AXRTEST SHOT pv_(\w+)', log):   # taken while its scene was still there?
        where[m[4]] = os.path.join(run, f'pv_{m[4]}.png')
        t = time.localtime(os.path.getmtime(where[m[4]]))
        late = t.tm_hour * 3600 + t.tm_min * 60 + t.tm_sec - int(m[1]) * 3600 - int(m[2]) * 60 - int(m[3])
        late_ones.pop(m[4], None)
        if late > wait - 2: late_ones[m[4]] = f'{late} s'
if late_ones: print('TAKEN TOO LATE, may show the next scene:', late_ones)
im = lambda n, i: Image.open(where[f'axr_{n}_{i}']).convert('RGB')
Q = 480
def square(n, i, x, y, q=Q): return im(n, i).crop((x, y, x + q, y + q))
def stack(parts, w=Q):   # strips below each other on the colour of the list, a square
    s = Image.new('RGB', (w, w), (38, 41, 40)); y = 0
    for p in parts: s.paste(p, (0, y)); y += p.height
    return s
def strip(n, i, x, y, w, h): return im(n, i).crop((x, y, x + w, y + h))
P = {}
def group(n, side, x, off_y, rows):   # off: the rows; on: the rows that are left and their option panel
    r = rect[f'axr_{n}_1'][3 + side]
    P[n] = square(n, 0, x, off_y), stack([strip(n, 1, x, off_y, Q, rows * 50 + 10), strip(n, 1, x, r[1] - 36, Q, min(r[3] + 36, Q))])
group('enableArsenal', 0, 78, 134, 1)
group('enableRightPanel', 1, 2002, 84, 3)
group('enableContainerGroups', 1, 2002, 84, 1)
group('enableAuto', 1, 2002, 84, 1)
P['showIcon'] = tuple(square('showIcon', i, 78, 134, 300) for i in (0, 1))
P['showLabel'] = tuple(square('showLabel', i, 118, 134, 440) for i in (0, 1))
for n in ('showTick', 'showBorder', 'showStripes'):
    P[n] = tuple(square(n, i, 78, rect[f'axr_{n}_{i}'][3][1], 262) for i in (0, 1))
P['imageScale'] = square('imageScale', 0, 78, 1353 - Q), square('imageScale', 1, 78, rect['axr_imageScale_1'][3][1])
P['enableChecklist'] = tuple(square('enableChecklist', i, 78, 46) for i in (0, 1))
def wider(p, x, w):   # an empty column repeated, so that a strip fills the picture
    s = Image.new('RGB', (w, p.height)); add = w - p.width
    s.paste(p.crop((0, 0, x, p.height)), (0, 0)); s.paste(p.crop((x, 0, x + 1, p.height)).resize((add, p.height)), (x, 0)); s.paste(p.crop((x, 0, p.width, p.height)), (x + add, 0))
    return s
def loadouts(q=552):   # off: ACE's list with everything; on: our categories, below them the loadouts of the marked one
    a, b = im('enableLoadouts', 0), im('enableLoadouts', 1)
    cats = Image.new('RGB', (372, 194)); cats.paste(b.crop((78, 12, 450, 62)), (0, 0)); cats.paste(b.crop((78, 163, 450, 307)), (0, 50))
    return a.crop((1480, 30, 1480 + q, 30 + q)), stack([wider(cats, 200, q), Image.new('RGB', (q, 8), (90, 98, 96)), wider(b.crop((1582, 12, 2082, 12 + 350)), 160, q)], q)
P['enableLoadouts'] = loadouts()
P['enableIngame'] = im('enableIngame', 0).crop((1092, 490, 1532, 930)), im('enableIngame', 1).crop((1096, 500, 1516, 920))
keys = list(P); Z = 300
sheet = Image.new('RGB', (3 * (2 * Z + 30), -(-len(keys) // 3) * (Z + 30)), (90, 0, 90)); d = ImageDraw.Draw(sheet)
for k, n in enumerate(keys):
    for i in (0, 1):
        p = P[n][i].resize((512, 512), Image.LANCZOS); p.save(os.path.join(out, f'axr_{n}_{i}.png'))
        x, y = k % 3 * (2 * Z + 30) + i * (Z + 6), k // 3 * (Z + 30)
        sheet.paste(p.resize((Z, Z), Image.BILINEAR), (x, y + 20)); d.text((x + 4, y + 5), f'{n} {("off", "on")[i]}', fill='white')
sheet.save(os.path.join(out, 'sheet.png'))
