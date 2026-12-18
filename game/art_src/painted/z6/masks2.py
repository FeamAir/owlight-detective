# What still has to be painted over the moved base (w/ida_base2.png): the old places and Ida's own things -> w/ida_need3.png
import sys, numpy as np, cv2
sys.path.insert(0,'/home/user/owlight-detective/game/tools')
import pano_geom as pg
from pathlib import Path
from PIL import Image
from scipy import ndimage as nd
W=4096; H=2048; F2=4.075; EYE=np.array([9.8,5.6,-81.0]); HEAD=45.0
need2=np.asarray(Image.open('w/ida_need2.png').convert('L'))>127
gi=pg.load('VP-IDA-1',W,scene='house',pass_dir=Path('../wt6/builds/qa_pass/house')); Pi=np.nan_to_num(gi.xyz)
gd=pg.load('VP-DOC-1',2048,scene='house',pass_dir=Path('../wt6/builds/qa_pass/house'))
xi=np.arange(W); yaw=(xi+0.5)/W*360-180; src=np.mod(45-yaw+180,360)/360*2048-0.5
sx=np.mod(np.round(src).astype(int),2048); sy=np.arange(H)//2
Pm=np.nan_to_num(gd.xyz[sy][:,sx].astype(np.float64)); Pm[...,0]*=-1
def box(P,lo,hi): return np.all((P>=np.array(lo))&(P<=np.array(hi)),-1)
def either(lo,hi): return box(Pi,lo,hi)|box(Pm,lo,hi)
holes=[([10.3,F2-0.1,-84.0],[13.12,F2+1.45,-81.45]),      # the doctor's bed and night table, old places
       ([8.95,F2+0.0,-84.0],[10.9,F2+3.5,-83.3]),       # the doctor's window, old place (and below it)
       ([5.5,F2-0.1,-79.5],[7.9,F2+1.3,-77.9])]         # the doctor's side table by the south wall (Ida has none)
items=[([13.15,F2+0.775,-82.95],[14.05,F2+1.3,-82.25]), # desk top: catalog box, summary notebook, cup (not the lamp)
       ([14.05,F2+0.775,-82.6],[14.45,F2+0.95,-82.25]), # desk top right front: the cover, pencil box
       ([13.95,F2+0.88,-80.05],[14.62,F2+1.35,-78.75]), # chest top: gear tray, cards
       ([14.3,F2-0.05,-80.45],[14.62,F2+0.3,-80.15]),   # the storm lantern on the floor
       ([11.05,F2+0.4,-79.05],[11.95,F2+0.95,-78.3]),   # armchair seat: sewing box
       ([8.75,F2+0.7,-78.75],[9.7,F2+1.85,-78.12]),     # coat stand: cardigan, tool bag
       ([8.9,F2+0.58,-83.8],[9.8,F2+1.62,-83.3])]        # bedside top: notebook and photo (the moved lamp goes)
N=np.zeros((H,W),bool)
for lo,hi in holes: N|=need2&either(lo,hi)
for lo,hi in holes: N|=box(Pm,lo,hi)&need2
I=np.zeros((H,W),bool)
for lo,hi in items: I|=either(lo,hi)
N=nd.binary_dilation(N,iterations=3); I=nd.binary_dilation(I,iterations=6)
Image.fromarray(((N|I)*255).astype(np.uint8)).save('w/ida_need3.png')
np.savez_compressed('w/ida_need3.npz',holes=N,items=I)
b=np.asarray(Image.open('w/ida_base2.png').convert('RGB'),np.float32); v=b.copy()
v[N]=v[N]*0.4+np.array([255,0,0])*0.6; v[I]=v[I]*0.4+np.array([0,0,255])*0.6
Image.fromarray(v.clip(0,255).astype(np.uint8)).resize((2048,1024)).save('w/ida_need3_v.jpg')
print(N.mean(),I.mean())
