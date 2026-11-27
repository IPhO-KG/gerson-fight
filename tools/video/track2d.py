# 2D tracker for shells (green / yellow big blobs) in game coords relative to the soul (320,240).
import numpy as np, json, math, sys
from PIL import Image
from scipy import ndimage
t0, t1, out = float(sys.argv[1]), float(sys.argv[2]), sys.argv[3]
H, W = 360, 480
yy, xx = np.mgrid[0:H, 0:W]
gx, gy = xx / 0.75 - 320, yy / 0.75 - 240
dist = np.hypot(gx, gy)
box = ((np.abs(np.abs(gx) - 74) < 3.5) & (np.abs(gy) < 78)) | ((np.abs(np.abs(gy) - 74) < 3.5) & (np.abs(gx) < 78))
frames = []
for fi in range(int(round(t0 * 30)), int(round(t1 * 30)) + 1):
    a = np.asarray(Image.open('v1f/%05d.jpg' % (fi + 1)).convert('RGB')).astype(np.int16)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    grn = (g > 140) & (r < 130) & (b < 120)
    yel = (r > 150) & (g > 130) & (b < 120) & (np.abs(r - g) < 80)
    wht = (r > 190) & (g > 190) & (b > 170)
    m = (grn | yel) & ~box & (dist > 22)
    # dilate to merge shell parts (shell has white rim/dark lines)
    md = ndimage.binary_dilation(m | (wht & ndimage.binary_dilation(m, iterations=3)), iterations=1)
    lab, n = ndimage.label(md)
    objs = []
    for k, sl in enumerate(ndimage.find_objects(lab)):
        sel = lab[sl] == k + 1
        cnt_g = int((grn[sl] & sel).sum()); cnt_y = int((yel[sl] & sel).sum())
        if cnt_g + cnt_y < 22: continue
        ys, xs = np.nonzero(sel)
        x = float(gx[sl][sel].mean()); y = float(gy[sl][sel].mean())
        w = (xs.max() - xs.min() + 1) / 0.75; h = (ys.max() - ys.min() + 1) / 0.75
        objs.append([round(x, 1), round(y, 1), 'g' if cnt_g >= cnt_y else 'y', cnt_g + cnt_y, round(w), round(h)])
    frames.append([round(fi / 30, 3), objs])
json.dump(frames, open(out, 'w'))
print(len(frames))
