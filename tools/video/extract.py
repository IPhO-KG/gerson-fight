import json, sys, math
import numpy as np
from link import load
src = open('/home/claude/link2.py').read().split('R, dets = load')[0]
exec(src)
SP = {'R': 320, 'L': 320, 'U': 240, 'D': 240, 'UL': 340, 'UR': 340, 'DL': 340, 'DR': 340}
HIT = 45.0
def fit(p, lo=55, hi=330):
    q = [(x[0], x[1]) for x in p if lo < x[1] < hi]
    if len(q) < 3: return None
    t = np.array([a for a, b in q]); d = np.array([b for a, b in q])
    b, a = np.polyfit(t, d, 1)   # d = a + b t  (b negative)
    return a, b
def extract(name, t0):
    R, dets = load(name)
    arrows, shells = [], []
    for tr in link(dets, 'arrow', 0.12, 30, 10):
        p = tr['pts']
        if len(p) < 3 or p[-1][1] > 75: continue
        f = fit(p)
        if not f or f[1] > -1: continue
        a, b = f
        th = (HIT - a) / b; ts = (SP[tr['ax']] - a) / b
        arrows.append(dict(t=round(th - t0, 2), ax=tr['ax'], flight=round(th - ts, 2), v=round(-b / 30, 1), first=round(p[0][1])))
    for tr in link(dets, 'shell', 0.35, 30, 25):
        p = tr['pts']
        if len(p) < 4: continue
        g = [x for x in p if x[2] == 'grn' and x[1] > 50]
        shells.append(dict(start=round(p[0][0] - t0, 2), end=round(p[-1][0] - t0, 2), ax=tr['ax'],
                           pts=[(round(x[0] - t0, 3), round(x[1]), x[2][0]) for x in p]))
    return arrows, shells
if __name__ == '__main__':
    starts = json.load(open('starts.json'))
    T = sys.argv[1]
    arrows, shells = extract('trk_%s.json' % T, starts[T])
    for a in sorted(arrows, key=lambda a: a['t']): print('A', a)
    for s in sorted(shells, key=lambda s: s['start']):
        als = [x[1] for x in s['pts']]
        print('S', s['ax'], s['start'], s['end'], 'min', min(als), 'max', max(als), ''.join(x[2] for x in s['pts'])[:40])
