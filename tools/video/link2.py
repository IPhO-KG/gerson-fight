import json, sys, math
from link import load
SPAWN = {'R': 320, 'L': 320, 'U': 240, 'D': 240, 'UL': 340, 'UR': 340, 'DL': 340, 'DR': 340}
def link(dets, cls_want, gap, perframe, slack):
    tracks, active = [], []
    for t, cls, ax, al, k, c in sorted(dets):
        if cls != cls_want: continue
        best = None
        for tr in active:
            lt, lal = tr['pts'][-1][0], tr['pts'][-1][1]
            if tr['ax'] != ax or t - lt > gap or t <= lt + 1e-6: continue
            d = abs(al - lal)
            if d <= perframe * round((t - lt) * 30) + slack and (best is None or d < best[0]): best = (d, tr)
        if best: best[1]['pts'].append((t, al, k))
        else:
            tr = {'ax': ax, 'pts': [(t, al, k)]}; tracks.append(tr); active.append(tr)
        active = [tr for tr in active if t - tr['pts'][-1][0] <= gap]
    return tracks
R, dets = load(sys.argv[1]); t0 = float(sys.argv[2])
out = []
for tr in link(dets, 'arrow', 0.12, 30, 10):
    p = tr['pts']
    if len(p) < 3 or p[-1][1] > 70: continue
    n = min(len(p), 10)
    v = (p[-n][1] - p[-1][1]) / max(1, round((p[-1][0] - p[-n][0]) * 30))
    out.append(('A', round(p[-1][0] - t0, 2), tr['ax'], round(v, 1), round(p[0][1]), ''.join(sorted(set(q[2][0] for q in p)))))
for tr in link(dets, 'shell', 0.35, 30, 25):
    p = tr['pts']
    if len(p) < 4: continue
    als = [q[1] for q in p]
    # hits: points where along <= 62 that are local minima (merge within 0.2s)
    hits = []
    for i, q in enumerate(p):
        if q[1] <= 62 and (i == 0 or als[i] <= als[i-1]) and (i == len(p)-1 or als[i] <= als[i+1]):
            if hits and q[0] - hits[-1][0] < 0.25: continue
            hits.append((q[0], q[1]))
    peak = max(range(len(p)), key=lambda i: als[i] if p[i][0] > (hits[0][0] if hits else 0) else -1)
    # approach speed of the green part
    g = [q for q in p if q[2] == 'grn']
    v = None
    if len(g) >= 3: v = round((g[0][1] - g[-1][1]) / max(1, round((g[-1][0] - g[0][0]) * 30)), 1)
    out.append(('S', round(p[0][0] - t0, 2), tr['ax'], [round(h[0] - t0, 2) for h in hits], round(als[peak]), round(p[peak][0] - t0, 2), v, round(als[0]), round(p[-1][0] - t0, 2), round(als[-1])))
for o in sorted(out, key=lambda o: o[1]): print(*o)
