import json, sys
from extract import extract
starts = json.load(open('starts.json'))
def shell_events(T):
    t0 = starts[T]
    _, shells = extract('trk_%s.json' % T, t0)
    approach, arcs = [], []
    for s in shells:
        p = s['pts']  # (t, along, colour)
        als = [q[1] for q in p]
        if max(als) - min(als) < 15: continue   # static artefacts
        # green approach segment(s): along decreasing, colour g, ending <= 62
        g = [q for q in p if q[2] == 'g']
        if len(g) >= 3 and g[0][1] > 120 and min(q[1] for q in g) <= 62:
            gi = [q for q in g if q[1] > 60]
            v = (gi[0][1] - gi[-1][1]) / max(1, round((gi[-1][0] - gi[0][0]) * 30)) if len(gi) >= 2 else None
            hit = min(g, key=lambda q: q[1])[0]
            approach.append(dict(ax=s['ax'], hit=hit, v=round(v, 1) if v else None, first=g[0][1]))
        y = [q for q in p if q[2] == 'y']
        if len(y) >= 4:
            pk = max(y, key=lambda q: q[1])
            arcs.append(dict(ax=s['ax'], t_start=y[0][0], a_start=y[0][1], peak_t=pk[0], apex=pk[1], t_end=y[-1][0], a_end=y[-1][1]))
    return sorted(approach, key=lambda a: a['hit']), sorted(arcs, key=lambda a: a['peak_t'])
if __name__ == '__main__':
    for T in sys.argv[1:]:
        ap, arcs = shell_events(T)
        print('===', T)
        for a in ap: print('  GREEN hit=%.2f %-2s v=%s first=%s' % (a['hit'], a['ax'], a['v'], a['first']))
        for a in arcs: print('  ARC %-2s %.2f(%d) peak %.2f(%d) -> %.2f(%d)' % (a['ax'], a['t_start'], a['a_start'], a['peak_t'], a['apex'], a['t_end'], a['a_end']))
