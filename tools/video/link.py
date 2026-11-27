import json, sys, collections, math
def load(name):
    R = json.load(open(name))
    # static blobs
    keys = collections.Counter()
    for t, fr in R:
        for k, c, x, y, ax, p, al in fr:
            keys[(k, round(x / 4), round(y / 4))] += 1
    static = {k for k, v in keys.items() if v > len(R) * 0.3}
    dets = []
    for t, fr in R:
        for k, c, x, y, ax, p, al in fr:
            if (k, round(x / 4), round(y / 4)) in static: continue
            if p > 12: continue
            if k == 'grn' and c >= 30: cls = 'shell'
            elif k == 'grn': continue
            elif k == 'yel' and p >= 3.5: cls = 'shell'
            else: cls = 'arrow'
            dets.append((t, cls, ax, al, k, c))
    return R, dets
def link(dets):
    tracks = []
    active = []
    for t, cls, ax, al, k, c in sorted(dets):
        best = None
        for tr in active:
            lt, lal = tr['pts'][-1][0], tr['pts'][-1][1]
            if tr['cls'] != cls or tr['ax'] != ax or t - lt > 0.12 or t == lt: continue
            d = abs(al - lal)
            lim = 45 * round((t - lt) * 30)
            if d <= lim and (best is None or d < best[0]): best = (d, tr)
        if best: best[1]['pts'].append((t, al, k))
        else:
            tr = {'cls': cls, 'ax': ax, 'pts': [(t, al, k)]}
            tracks.append(tr); active.append(tr)
        active = [tr for tr in active if t - tr['pts'][-1][0] <= 0.12]
    return [tr for tr in tracks if len(tr['pts']) >= 3]
if __name__ == '__main__':
    R, dets = load(sys.argv[1]); t0 = float(sys.argv[2])
    for tr in link(dets):
        p = tr['pts']
        if tr['cls'] == 'arrow':
            if p[-1][1] > 70: continue
            n = min(len(p), 8)
            v = (p[-n][1] - p[-1][1]) / max(1, round((p[-1][0] - p[-n][0]) * 30))
            cols = ''.join(sorted(set(q[2][0] for q in p)))
            print(f"A {p[-1][0]-t0:6.2f} {tr['ax']:2s} first_al={p[0][1]:5.0f} seen={p[-1][0]-p[0][0]:.2f}s v={v:5.2f}px/f end_al={p[-1][1]:3.0f} {cols}")
        else:
            als = [q[1] for q in p]
            # blocks = local minima below 70; peaks
            ev = []
            for i in range(1, len(p) - 1):
                if als[i] <= als[i-1] and als[i] < als[i+1] and als[i] < 75: ev.append(('hit', p[i][0], als[i]))
                if als[i] >= als[i-1] and als[i] > als[i+1] and als[i] > 90: ev.append(('peak', p[i][0], als[i]))
            cols = ''.join(q[2][0] for q in p)
            print(f"S {p[0][0]-t0:6.2f}-{p[-1][0]-t0:6.2f} {tr['ax']:2s} first_al={als[0]:4.0f} last_al={als[-1]:4.0f} min={min(als):4.0f} " +
                  ' '.join(f"{e[0]}@{e[1]-t0:.2f}({e[2]:.0f})" for e in ev) + f"  col={cols[:3]}..{cols[-3:]}")
