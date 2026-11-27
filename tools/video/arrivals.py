import numpy as np, json, math, sys
from PIL import Image
t0, t1 = float(sys.argv[1]), float(sys.argv[2])
H, W = 360, 480
yy, xx = np.mgrid[0:H, 0:W]
gx, gy = xx / 0.75 - 320, yy / 0.75 - 240
AX = ['R', 'DR', 'D', 'DL', 'L', 'UL', 'U', 'UR']
zones = {}
for i, n in enumerate(AX):
    a = math.radians(i * 45)
    perp = np.abs(-math.sin(a) * gx + math.cos(a) * gy); along = math.cos(a) * gx + math.sin(a) * gy
    zones[n] = (perp < 9) & (along > 38) & (along < 100), along
prev = {n: None for n in AX}; ev = []
for fi in range(int(round(t0 * 30)), int(round(t1 * 30)) + 1):
    a = np.asarray(Image.open('v1f/%05d.jpg' % (fi + 1)).convert('RGB')).astype(np.int16)
    red = (a[..., 0] > 150) & (a[..., 1] < 90) & (a[..., 2] < 90)
    t = fi / 30
    for n, (z, al) in zones.items():
        m = red & z
        if m.sum() >= 5:
            prev[n] = (t, float(al[m].min()))
        elif prev[n] and t - prev[n][0] > 0.04:
            if prev[n][1] < 62: ev.append((round(prev[n][0], 3), n, round(prev[n][1])))
            prev[n] = None
print(json.dumps(ev))
