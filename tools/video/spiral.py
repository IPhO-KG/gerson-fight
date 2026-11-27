import json, math, sys
exec(open('/home/claude/link2d.py').read().split("if __name__")[0])
def spirals(name, t0):
    out = []
    for p in tracks2d(name, t0):
        g = [q for q in p if q[3] == 'g']
        if len(g) < 4: continue
        rs = [math.hypot(q[1], q[2]) for q in p]
        # hit = first frame with r < 52
        hi = next((i for i, r in enumerate(rs) if r < 52), None)
        if hi is None or hi < 3: continue
        a = lambda q: math.degrees(math.atan2(q[2], q[1]))
        first = p[0]; hit = p[hi]
        sweep = (a(first) - a(hit) + 180) % 360 - 180
        dur = hit[0] - first[0]
        side = round(a(hit) / 45) % 8
        # after: exit drift
        after = [q for q in p[hi:] if math.hypot(q[1], q[2]) > 60]
        drift = None
        if len(after) >= 2:
            drift = round(((a(after[-1]) - a(hit) + 180) % 360 - 180), 0)
        out.append(dict(hit=round(hit[0], 2), side=side, sweep=round(sweep), dur=round(dur, 2), r0=round(rs[0]), drift=drift,
                        leave=round(after[0][0] - hit[0], 2) if after else None))
    return sorted(out, key=lambda d: d['hit'])
if __name__ == '__main__':
    for d in spirals(sys.argv[1], float(sys.argv[2])): print(d)
