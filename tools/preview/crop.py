"""Cuts the pictures for the preview box of the settings window out of a run of the phase "preview" (2560x1440).
    python tools/preview/crop.py <run folder> <output folder>      -> <setting>_0.png / _1.png, 512x512, and sheet.png
Then: hemtt utils paa convert x.png addons/core/ui/preview/x.paa
Off and on show the same items at the same scale. Where only empty space lies between the row and its option panel, it is left out."""
import re, os, sys, time
from PIL import Image, ImageDraw
run, out = sys.argv[1], sys.argv[2]
os.makedirs(out, exist_ok=True)
log = open(os.path.join(run, 'log.txt'), encoding='utf-8', errors='replace').read()
rect = {m[1]: [eval(x) for x in m[2].split('|')] for m in re.finditer(r'pvrect pv_(\w+)\|(\S+)', log)}   # list 13, 14, 15, panels left, right
for m in re.finditer(r'(\d+):(\d+):(\d+) AXRTEST SHOT pv_(\w+)', log):   # taken while its scene was still there?
    t = time.localtime(os.path.getmtime(os.path.join(run, f'pv_{m[4]}.png')))
    late = t.tm_hour * 3600 + t.tm_min * 60 + t.tm_sec - int(m[1]) * 3600 - int(m[2]) * 60 - int(m[3])
    if late > 7: sys.exit(f'{m[4]} was taken {late} s late')
im = lambda n, i: Image.open(os.path.join(run, f'pv_axr_{n}_{i}.png')).convert('RGB')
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
    P[n] = square(n, 0, x, off_y), stack([strip(n, 1, x, off_y, Q, rows * 50 + 10), strip(n, 1, x, r[1], Q, min(r[3], Q))])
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
def loadouts():
    q, a, b = 480, im('enableLoadouts', 0), im('enableLoadouts', 1)
    return a.crop((1480, 30, 1480 + q, 30 + q)), b
P['enableLoadouts'] = loadouts()
P['enableIngame'] = im('enableIngame', 0).crop((970, 470, 1530, 1030)), im('enableIngame', 1).crop((950, 440, 1510, 1000))
keys = list(P); Z = 300
sheet = Image.new('RGB', (3 * (2 * Z + 30), -(-len(keys) // 3) * (Z + 30)), (90, 0, 90)); d = ImageDraw.Draw(sheet)
for k, n in enumerate(keys):
    for i in (0, 1):
        p = P[n][i].resize((512, 512), Image.LANCZOS); p.save(os.path.join(out, f'axr_{n}_{i}.png'))
        x, y = k % 3 * (2 * Z + 30) + i * (Z + 6), k // 3 * (Z + 30)
        sheet.paste(p.resize((Z, Z), Image.BILINEAR), (x, y + 20)); d.text((x + 4, y + 5), f'{n} {("off", "on")[i]}', fill='white')
sheet.save(os.path.join(out, 'sheet.png'))
