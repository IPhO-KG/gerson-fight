import json, sys
sys.argv = [sys.argv[0]] + sys.argv[1:]
from extract import extract
starts = json.load(open('starts.json'))
def turn(T):
    t0 = starts[T]
    arrows, shells = extract('trk_%s.json' % T, t0)
    det = [(round(t - t0, 2), ax) for t, ax, d in json.load(open('arr_%s.json' % T))]
    out = []
    used = set()
    for a in arrows:
        a = {k: (float(v) if hasattr(v, 'item') else v) for k, v in a.items()}
        m = [i for i, (t, ax) in enumerate(det) if ax == a['ax'] and abs(t - a['t']) < 0.1]
        for i in m: used.add(i)
        a['src'] = 'T+D' if m else 'T'
        out.append(a)
    for i, (t, ax) in enumerate(det):
        if i not in used: out.append(dict(t=t, ax=ax, flight=None, v=None, first=None, src='D'))
    return sorted(out, key=lambda a: a['t']), shells
if __name__ == '__main__':
    for T in sys.argv[1:]:
        arr, sh = turn(T)
        print('===', T)
        for a in arr: print('  A %5.2f %-2s flight=%s v=%s first=%s %s' % (a['t'], a['ax'], a['flight'], a['v'], a['first'], a['src']))
