import glob, numpy as np, json, math, sys
from PIL import Image
files = sorted(glob.glob(sys.argv[1] + '/*.jpg'))
out = []
for i, f in enumerate(files):
    a = np.asarray(Image.open(f).convert('RGB')).astype(np.int16)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    m = (g > 150) & (r < 90) & (b < 90)
    n = int(m.sum())
    if n < 120:
        out.append(None); continue
    ys, xs = np.nonzero(m)
    cx, cy = xs.mean(), ys.mean()
    # orientation from second moments of the outline (square: degenerate) -> use angle of extreme points
    dx, dy = xs - cx, ys - cy
    ang = (np.degrees(np.arctan2(dy, dx)))
    # radius histogram: distance of outline points; for square the min radius = half side
    rr = np.hypot(dx, dy)
    # rotation: angle of the farthest point (corner) modulo 90
    k = rr.argmax(); corner = math.degrees(math.atan2(dy[k], dx[k])) % 90
    out.append([round(cx / 0.75, 1), round(cy / 0.75, 1), round((xs.max() - xs.min()) / 0.75, 1),
                round((ys.max() - ys.min()) / 0.75, 1), round(float(np.percentile(rr, 5)) / 0.75, 1), round(corner, 1), n])
json.dump(out, open(sys.argv[2], 'w'))
print(len(out))
