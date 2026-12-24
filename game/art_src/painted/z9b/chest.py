# cu_nurs_chest: room surfaces built on the blockout's planes (wainscot as in the nursery panorama, floorboards,
# side wall), the toy chest from the Kontext answer k2 put back on the blockout's geometry by a homography,
# shadows and light taken from the blockout. Output final/cu_nurs_chest_mock.png
import numpy as np, cv2
from tex import noise, wallpaper, grain
rng=np.random.default_rng(31); H,W=720,1600
base=cv2.imread('../wt8/game/assets/cu/cu_nurs_chest.jpg')[...,::-1].astype(np.float32)
yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
VP=(800.0,-270.0); FY=383.0; CX=1275.0
# --- back wall: wallpaper strip at the top, dado rail, ochre panelled wainscot, skirting
def wood(h,w,col,rng,vert=True,s=1.0):
    n=noise(h,w,3*s,rng,3); st=cv2.resize(rng.normal(0,1,(h, max(2,w//6)) if vert else (max(2,h//6),w)).astype(np.float32),(w,h))
    st=cv2.GaussianBlur(st,(0,0),sigmaX=0.6 if vert else 8*s,sigmaY=8*s if vert else 0.6)
    g=1+0.07*st+0.05*n
    return np.array(col,np.float32)*g[...,None]
wall=wallpaper(H,W,np.random.default_rng(5),base=(120,138,142),motif=(176,160,120),step=30)
DADO=34
wa=wood(H,W,(150,98,48),rng)
o=wall.copy(); o[DADO:]=wa[DADO:]
# panels: stiles every 300 px, recessed fields with a bevel (light top-left, dark bottom-right)
for x0 in range(-120,W,300):
    fx0,fx1,fy0,fy1=x0+38,x0+262,DADO+46,FY-74
    f=(xx>fx0)&(xx<fx1)&(yy>fy0)&(yy<fy1)
    o[f]*=0.9
    for d,k in ((0,1.18),(1,1.12),(2,1.06)):
        o[(yy>=fy0+d)&(yy<fy0+d+1)&(xx>fx0)&(xx<fx1)]*=k; o[(xx>=fx0+d)&(xx<fx0+d+1)&(yy>fy0)&(yy<fy1)]*=k
        o[(yy>=fy1-d-1)&(yy<fy1-d)&(xx>fx0)&(xx<fx1)]*=0.7+0.08*d; o[(xx>=fx1-d-1)&(xx<fx1-d)&(yy>fy0)&(yy<fy1)]*=0.7+0.08*d
    o[:, x0:x0+1][DADO:int(FY)]*=0.8
# dado rail
rail=(yy>=DADO-10)&(yy<DADO+8); o[rail]=np.array([140,90,44])*(1+0.25*np.cos((yy[rail]-DADO)/6))[:,None]
o[(yy>=DADO+8)&(yy<DADO+12)]*=0.6
# skirting
sk=(yy>=FY-40)&(yy<FY); o[sk]=wood(H,W,(92,58,30),rng,False)[sk]; o[(yy>=FY-42)&(yy<FY-38)]*=1.25
# --- floor: boards along the depth, converging on VP
fl=yy>=FY
t=(yy-VP[1]); u=(xx-VP[0])/np.maximum(t,1)*653      # board coordinate across (constant along a depth line)
z=653.0/np.maximum(t,1)                             # depth-ish
bw=150.0; bi=np.floor(u/bw); fr=u/bw-bi
r=np.random.default_rng(7); tone=r.uniform(0.82,1.12,4000)
board=tone[(bi.astype(int)+2000)%4000]
gr=cv2.GaussianBlur(r.normal(0,1,(H,W)).astype(np.float32),(0,0),sigmaX=0.8,sigmaY=10)
ftex=np.array([86,58,36],np.float32)*(board*(1+0.06*gr))[...,None]
seam=np.exp(-((fr*bw*(1/z))/1.2)**2)+np.exp(-(((1-fr)*bw*(1/z))/1.2)**2)
ftex*=(1-0.45*np.clip(seam,0,1))[...,None]
o[fl]=ftex[fl]
# --- side wall right of the corner: wainscot again, lines to VP
sw=(xx>CX)&(yy<FY+(xx-CX)*337/245)
d=653-(yy+270)*475/np.maximum(xx-800,1)           # height above the floor in corner pixels
side=np.array([150,98,48],np.float32)*(1+0.05*noise(H,W,4,rng))[...,None]*0.8
side[d>FY-DADO]=wall[d>FY-DADO]*0.85
side[(d>FY-DADO-10)&(d<FY-DADO+8)]=np.array([140,90,44])
side[(d>=0)&(d<40)]=np.array([80,50,26])
o[sw]=side[sw]
# --- the chest from Kontext (k2), homography onto the blockout
k=cv2.imread('out/cu_nurs_chest_k2/fit.png')[...,::-1].astype(np.float32)
B=np.float32([[217,148],[583,148],[130,275],[670,275],[399,302]])*2
K=np.float32([[166,68],[635,68],[55,232],[745,232],[400,300]])*2
Hm,_=cv2.findHomography(K,B,0)
kc=cv2.warpPerspective(k,Hm,(W,H),flags=cv2.INTER_CUBIC,borderMode=cv2.BORDER_REPLICATE)
cm=np.zeros((H,W),np.float32)
cv2.fillPoly(cm,[np.int32([[436,284],[1166,284],[1342,545],[1335,580],[1300,580],[1245,720],[355,720],[300,580],[258,575],[256,545]])],1,cv2.LINE_AA)
cv2.fillPoly(cm,[np.int32([[404,286],[462,286],[462,330],[404,330]])],1); cv2.fillPoly(cm,[np.int32([[1138,286],[1194,286],[1194,330],[1138,330]])],1)
cv2.rectangle(cm,(404,296),(1194,322),1,-1)
cm=cv2.GaussianBlur(cm,(0,0),1.0)
# --- shadows from the blockout (ratio of its smoothed luminance to its local mean, background only)
L=base.mean(2); Ls=cv2.GaussianBlur(L,(0,0),5); Lm=cv2.GaussianBlur(L,(0,0),120)
sh=np.clip(Ls/np.maximum(Lm,1),0.35,1.25)
o=o*sh[...,None]
o=o*(1-cm[...,None])+kc*cm[...,None]
# contact shadow under the chest
cs=cv2.GaussianBlur(cm,(0,0),14); o*=(1-0.35*np.clip(cs-cm,0,1))[...,None]
# even warm lantern light
f=0.78+0.22*np.exp(-(((xx-800)/1100)**2+((yy-420)/700)**2)); o=o*f[...,None]*np.array([1.0,0.93,0.82])*0.85
o=grain(o,rng,2.5)
cv2.imwrite('final/cu_nurs_chest_mock.png',np.clip(o,0,255).astype(np.uint8)[...,::-1])
