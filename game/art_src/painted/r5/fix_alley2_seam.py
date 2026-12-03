"""Round 5, blocker 1: VP-ALLEY-2 (pan_alley_fork_day) seam at yaw ~337 (x ~1800): sky colour step, haze behind
the crown, the tree's missing left half (stray leaf blobs), a floating hazy 'rock' left of it.
python3 fix_alley2_seam.py IN OUT"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage
sys.path.insert(0, __file__.rsplit("/", 1)[0])
from fixlib import tree_mask, ridge_mask, sky_model, soft_inside, grain

a = np.asarray(Image.open(sys.argv[1]).convert("RGB"), np.float32)
H, W = a.shape[:2]
X0, X1, Y0, Y1 = 1250, 2450, 380, 960
# skyline under which nothing changes: green hill left, the far grey mountain right
ridge = [(1250, 960), (1560, 958), (1600, 948), (1700, 938), (1800, 930), (1850, 928), (1900, 921), (2000, 921),
         (2100, 925), (2450, 930)]
above = ridge_mask((H, W), [(x, y - 4) for x, y in ridge])
tree = tree_mask(a)
# stray leaf blobs left of the trunk (the cut half): not tree
stray = np.zeros((H, W), bool)
stray[650:900, 1740:1797] = True
tree &= ~stray
treed = ndimage.binary_dilation(tree, iterations=2)
src = above & ~ndimage.binary_dilation(tree, iterations=8)
src[:, 1700:2120] &= False          # the bad part itself is not a sample
src[:Y0] = False
model = np.zeros_like(a)
model[Y0:Y1, X0:X1] = sky_model(a, src, X0, X1, Y0, Y1)
box = np.zeros((H, W), bool)
box[Y0:Y1, 1450:2300] = True
alpha = soft_inside(box & above, 60) * soft_inside(~treed, 1.5)
# along the skyline: short soft edge only
alpha *= soft_inside(above, 3) if False else 1
out = a * (1 - alpha[..., None]) + (model + grain(a.shape)) * alpha[..., None]

# the missing left half of the crown: the right half mirrored about the trunk, a little narrower and lower
TR = 1806
crown = tree.copy()
crown[900:] = False
src_x = np.arange(TR, 2040)
dst_x = (TR - (src_x - TR) * 0.78).astype(int)
mir = np.zeros_like(out)
mal = np.zeros((H, W), np.float32)
ys = np.arange(520, 900)
cm = ndimage.gaussian_filter(crown.astype(np.float32), 0.8)
for sx, dx in zip(src_x, dst_x):
    shift = 14                                    # mirrored branches a bit lower: no perfect symmetry
    yy = np.clip(ys - shift, 0, H - 1)
    w = cm[yy, sx]
    keep = w > mal[ys, dx]
    mir[ys[keep], dx] = out[yy[keep], sx]
    mal[ys[keep], dx] = w[keep]
    if dx - 1 >= 0:                                # fill the gaps of the 0.78 squeeze
        keep2 = w > mal[ys, dx - 1]
        mir[ys[keep2], dx - 1] = out[yy[keep2], sx]
        mal[ys[keep2], dx - 1] = w[keep2]
mal[:, TR - 6:] = 0                                # the trunk and the right half stay as they are
ramp = np.clip((np.arange(W) - 1610) / 60, 0, 1)[None, :]   # thinner towards the outer edge
mal *= ramp
mal *= (np.arange(H) < 905)[:, None]
out = out * (1 - mal[..., None]) + mir * mal[..., None]
Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save(sys.argv[2], quality=93)
print("alley2 seam fixed")
