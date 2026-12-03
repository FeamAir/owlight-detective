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
above = ridge_mask((H, W), [(x, y - 1) for x, y in ridge])
tree = tree_mask(a)
low = np.zeros((H, W), bool)
low[760:965, 1560:1960] = True                      # the sunset glow and the hazy 'rock': only true leaves count
tree = np.where(low, tree_mask(a, sat_min=0.5), tree)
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
box[Y0:1200, 1450:2330] = True
# right of the trunk the skyline is found per column (first row clearly darker than the sky model)
ml = model.mean(-1)
al = a.mean(-1)
for x in range(1800, 2450):
    col = (al[870:960, x] < ml[870:960, x] - 18) & ~tree[870:960, x]
    if col.any():
        above[:, x] = np.arange(H) < 870 + int(np.argmax(col)) - 1
alpha = soft_inside(box, 110) * soft_inside(above, 3) * soft_inside(~treed, 1.5)
# along the skyline: short soft edge only
alpha *= soft_inside(above, 3) if False else 1
out = a * (1 - alpha[..., None]) + (model + grain(a.shape)) * alpha[..., None]

# the missing left half of the crown: the right half mirrored about the trunk, a little narrower and lower
TR = 1806
crown = tree.copy()
crown[900:] = False
src_x = np.arange(TR, 2040)
dst_x = (TR - (src_x - TR) * 0.66).astype(int)
mir = np.zeros_like(out)
mal = np.zeros((H, W), np.float32)
ys = np.arange(520, 892)
cm = ndimage.gaussian_filter(crown.astype(np.float32), 0.8)
for sx, dx in zip(src_x, dst_x):
    shift = 26                                    # mirrored branches a bit lower: no perfect symmetry
    yy = np.clip(ys - shift, 0, H - 1)
    w = cm[yy, sx]
    keep = w > mal[ys, dx]
    mir[ys[keep], dx] = out[yy[keep], sx]
    mal[ys[keep], dx] = w[keep]
    if dx - 1 >= 0:                                # fill the gaps of the squeeze
        keep2 = w > mal[ys, dx - 1]
        mir[ys[keep2], dx - 1] = out[yy[keep2], sx]
        mal[ys[keep2], dx - 1] = w[keep2]
mal[:, TR + 4:] = 0                                # the right half stays as it is
mal *= ~ndimage.binary_dilation(tree, iterations=1) | (np.arange(W) < TR - 8)[None, :]
ramp = np.clip((np.arange(W) - 1610) / 60, 0, 1)[None, :]   # thinner towards the outer edge
mal *= ramp
mal *= np.clip((892 - np.arange(H)) / 40, 0, 1)[:, None]
out = out * (1 - mal[..., None]) + mir * mal[..., None]
Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save(sys.argv[2], quality=93)
print("alley2 seam fixed")
