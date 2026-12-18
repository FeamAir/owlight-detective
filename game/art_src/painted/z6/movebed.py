# Ida step 1b: the doctor's bed (x 11.95) and night table (10.72) moved to Ida's places (bed 10.45, bedside 9.3) by a
# 3-D shift of their pixels (the doctor's pass geometry, mirrored), over w/ida_base.png (window already at 8.1).
import sys, numpy as np, cv2
sys.path.insert(0,'/home/user/owlight-detective/game/tools')
import pano_geom as pg
from pathlib import Path
from PIL import Image
from scipy import ndimage as nd
W=4096; H=2048; F2=4.075; EYE=np.array([9.8,5.6,-81.0]); HEAD=45.0
base=np.asarray(Image.open('w/ida_base.png').convert('RGB'),np.float32)
mir=np.asarray(Image.open('w/mir_base.png').convert('RGB'),np.float32)
need=np.asarray(Image.open('w/ida_need.png').convert('L'))>127
gd=pg.load('VP-DOC-1',2048,scene='house',pass_dir=Path('../wt6/builds/qa_pass/house'))
Pd=gd.xyz   # (1024,2048,3) in the doctor's local pano space
# Ida pixel (x,y) at 4096 -> doctor's pixel: doc_local_yaw = 45 - ida_local_yaw
xi=np.arange(W); yaw=(xi+0.5)/W*360-180; src=np.mod(45-yaw+180,360)/360*2048-0.5
sx=np.mod(np.round(src).astype(int),2048); sy=(np.arange(H)//2)
Pm=Pd[sy][:,sx].astype(np.float64); Pm[...,0]*=-1        # mirrored into Ida's room
fin=np.isfinite(Pm).all(-1); Pm=np.nan_to_num(Pm)
def inbox(P,lo,hi): return fin&np.all((P>=np.array(lo))&(P<=np.array(hi)),-1)
bed=inbox(Pm,[11.18,F2+0.03,-84.0],[12.72,F2+1.35,-81.85])
nt=inbox(Pm,[10.45,F2+0.0,-83.8],[11.0,F2+1.15,-83.3])
groups=[(bed,-1.5),(nt,-1.42)]
out=base.copy(); zb=np.full((H,W),np.inf); hit=np.zeros((H,W),bool)
Rd=np.nan_to_num(gd.rng.astype(np.float64),nan=50.0,posinf=50.0)
Rp=np.concatenate([Rd[:,-1:],Rd,Rd[:,:1]],1)
def rng_at(X0,Y0):   # the doctor's range at Ida sub-pixel coords: bilinear on smooth surfaces, nearest across edges
    yw=(X0+0.5)/W*360-180; dx=np.mod(45-yw+180,360)/360*2048-0.5+1; dy=(Y0+0.5)/2-0.5
    b=nd.map_coordinates(Rp,[dy,dx],order=1,mode='nearest'); n=nd.map_coordinates(Rp,[dy,dx],order=0,mode='nearest')
    x0=np.floor(dx).astype(int); y0=np.clip(np.floor(dy).astype(int),0,1022); x0=np.clip(x0,0,Rp.shape[1]-2)
    q=np.stack([Rp[y0,x0],Rp[y0+1,x0],Rp[y0,x0+1],Rp[y0+1,x0+1]]); edge=(q.max(0)-q.min(0))>0.08
    return np.where(edge,n,b)
for m,dx in groups:
    ys,xs=np.nonzero(m)
    for ox in np.linspace(-0.4,0.4,4):
        for oy in np.linspace(-0.4,0.4,4):
            X0=xs+ox; Y0=ys+oy
            yw=np.radians((X0+0.5)/W*360-180+HEAD); pt=np.radians(90-(Y0+0.5)/H*180)
            D=np.stack([np.sin(yw)*np.cos(pt),np.sin(pt),-np.cos(yw)*np.cos(pt)],-1)
            P=EYE+D*rng_at(X0,Y0)[:,None]+np.array([dx,0,0])
            keep=(P[:,0]>9.68)&(P[:,0]<11.22) if dx==-1.5 else (P[:,0]>9.0)&(P[:,0]<9.62)
            P=P[keep]; X0=X0[keep]; Y0=Y0[keep]; v=P-EYE
            yw2=np.degrees(np.arctan2(v[:,0],-v[:,2]))-HEAD; pt2=np.degrees(np.arctan2(v[:,1],np.hypot(v[:,0],v[:,2])))
            X=np.mod(yw2/360+0.5,1)*W-0.5; Y=(0.5-pt2/180)*H-0.5; dist=np.linalg.norm(v,axis=1)
            c=np.stack([nd.map_coordinates(mir[...,k],[Y0,X0],order=1) for k in range(3)],-1)
            xx=np.clip(np.round(X).astype(int),0,W-1); yy=np.clip(np.round(Y).astype(int),0,H-1)
            order=np.argsort(-dist); xx,yy,cc,dd=xx[order],yy[order],c[order],dist[order]
            closer=dd<zb[yy,xx]
            out[yy[closer],xx[closer]]=cc[closer]; zb[yy[closer],xx[closer]]=dd[closer]; hit[yy[closer],xx[closer]]=True
np.save("w/hit_raw.npy",hit); hit=nd.binary_closing(hit,iterations=2)
np.save("w/hit.npy",hit)
old=nd.binary_dilation(bed|nt,iterations=3)
NEED=(need&~hit)|(old&~hit)            # the old places, not covered by the moved things
# the doctor's bed/night table were part of 'need' (doc things): the moved copies are kept
Image.fromarray(out.clip(0,255).astype(np.uint8)).save('w/ida_base2.png')
Image.fromarray((NEED*255).astype(np.uint8)).save('w/ida_need2.png')
v=out.copy(); v[NEED]=v[NEED]*0.4+np.array([255,0,0])*0.6
Image.fromarray(v.clip(0,255).astype(np.uint8)).resize((2048,1024)).save('w/ida_base2_v.jpg')
Image.fromarray(v.clip(0,255).astype(np.uint8)[900:1500,900:2400]).save('w/ida_base2_crop.jpg')
print(bed.sum(),nt.sum(),hit.sum())
