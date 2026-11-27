import json, sys, math
def tracks2d(name, t0=0.0):
    F = json.load(open(name))
    tracks, active = [], []
    for t, objs in F:
        objs = [o for o in objs if o[0] > -250]
        used = set()
        # predicted positions
        for tr in sorted(active, key=lambda tr: -len(tr['p'])):
            lt, lx, ly = tr['p'][-1][:3]
            vx, vy = (0, 0)
            if len(tr['p']) >= 2:
                pt, px, py = tr['p'][-2][:3]
                k = max(1, round((lt - pt) * 30)); vx, vy = (lx - px) / k, (ly - py) / k
            n = round((t - lt) * 30)
            ex, ey = lx + vx * n, ly + vy * n
            best = None
            for i, o in enumerate(objs):
                if i in used: continue
                d = math.hypot(o[0] - ex, o[1] - ey)
                if d < 26 + 6 * n and (best is None or d < best[0]): best = (d, i)
            if best:
                used.add(best[1]); o = objs[best[1]]
                tr['p'].append((t, o[0], o[1], o[2]))
        for i, o in enumerate(objs):
            if i not in used:
                tr = {'p': [(t, o[0], o[1], o[2])]}; tracks.append(tr); active.append(tr)
        active = [tr for tr in active if t - tr['p'][-1][0] <= 0.2]
    res = []
    for tr in tracks:
        p = tr['p']
        if len(p) < 5: continue
        disp = max(math.hypot(a[1] - b[1], a[2] - b[2]) for a in p[::3] for b in p[::3])
        if disp < 60: continue
        res.append([(round(q[0] - t0, 3), q[1], q[2], q[3]) for q in p])
    return res
if __name__ == '__main__':
    t0 = float(sys.argv[2])
    for p in tracks2d(sys.argv[1], t0):
        dmin = min(range(len(p)), key=lambda i: math.hypot(p[i][1], p[i][2]))
        q = p[dmin]
        ang = math.degrees(math.atan2(q[2], q[1]))
        cols = ''.join(x[3] for x in p)
        print(f"{p[0][0]:6.2f}-{p[-1][0]:6.2f} start=({p[0][1]:.0f},{p[0][2]:.0f}) closest t={q[0]:.2f} d={math.hypot(q[1],q[2]):.0f} ang={ang:.0f} end=({p[-1][1]:.0f},{p[-1][2]:.0f}) n={len(p)} {cols[:6]}..{cols[-6:]}")
