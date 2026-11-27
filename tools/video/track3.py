# Per frame, per axis: blobs of arrows (red/yellow small) and shells (green/yellow big), game coords.
import numpy as np, json, math, sys
from PIL import Image
from scipy import ndimage
t0, t1, out = float(sys.argv[1]), float(sys.argv[2]), sys.argv[3]
CX, CY = 320.0, 240.0
H, W = 360, 480
yy, xx = np.mgrid[0:H, 0:W]
gx, gy = xx / 0.75 - CX, yy / 0.75 - CY
AX = {0: 'R', 1: 'DR', 2: 'D', 3: 'DL', 4: 'L', 5: 'UL', 6: 'U', 7: 'UR'}
res = []
for fi in range(int(round(t0 * 30)), int(round(t1 * 30)) + 1):
    a = np.asarray(Image.open('v1f/%05d.jpg' % (fi + 1)).convert('RGB')).astype(np.int16)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    red = (r > 150) & (g < 90) & (b < 90)
    yel = (r > 150) & (g > 130) & (b < 110) & (abs(r - g) < 80)
    grn = (g > 140) & (r < 120) & (b < 110)
    dist = np.hypot(gx, gy)
    outside = dist > 36  # beyond the inner box / heart
    # remove arena outline: pixels on the outer box lines
    onbox = ((np.abs(np.abs(gx) - 74) < 3) & (np.abs(gy) < 77)) | ((np.abs(np.abs(gy) - 74) < 3) & (np.abs(gx) < 77))
    frame = []
    for kind, m in (('red', red), ('yel', yel), ('grn', grn)):
        m = m & outside & ~onbox
        lab, n = ndimage.label(m, structure=np.ones((3, 3)))
        if n == 0: continue
        idx = np.arange(1, n + 1)
        cnt = ndimage.sum(np.ones_like(lab), lab, idx)
        mx = ndimage.mean(gx, lab, idx); my = ndimage.mean(gy, lab, idx)
        for c, x, y in zip(cnt, mx, my):
            if c < 6: continue
            ang = math.degrees(math.atan2(y, x)) % 360
            ax = int(round(ang / 45)) % 8
            axa = math.radians(ax * 45)
            perp = abs(-math.sin(axa) * x + math.cos(axa) * y)
            along = math.cos(axa) * x + math.sin(axa) * y
            frame.append([kind, int(c), round(float(x), 1), round(float(y), 1), AX[ax], round(float(perp), 1), round(float(along), 1)])
    res.append([round(fi / 30, 3), frame])
json.dump(res, open(out, 'w'))
print(len(res))
