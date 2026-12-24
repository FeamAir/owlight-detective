# dollhouse_open @ cu_nurs_dollhouse (x 18, y 113, 1492 x 607): the model with its roof lifted off, from the closed view.
# The model (rooms, furniture, passages: the puzzle) is the blockout layer as it is, given material (texturize.py);
# the nursery behind where the roof was is rebuilt from the painted base's own back wall (columns 1340..1440 tiled),
# the table top under it from the blockout, toned to the painted table.
import numpy as np, cv2, subprocess
def gshow(p,flag=cv2.IMREAD_UNCHANGED):
    return cv2.imdecode(np.frombuffer(subprocess.run(['git','-C','../wt8','show','507b00d:'+p],capture_output=True).stdout,np.uint8),flag)
H,W=720,1600; X0,Y0=18,113
base=cv2.imread('../wt8/game/assets/cu/cu_nurs_dollhouse.jpg').astype(np.float32)
bb=gshow('game/assets/cu/cu_nurs_dollhouse.jpg',cv2.IMREAD_COLOR).astype(np.float32)
L=cv2.imread('../wt8/game/assets/patches/dollhouse_open_at_cu_nurs_dollhouse.png',cv2.IMREAD_UNCHANGED).astype(np.float32)
LH,LW=L.shape[:2]; la=np.zeros((H,W),np.float32); la[Y0:Y0+LH,X0:X0+LW]=L[...,3]/255
la=(la>0.02).astype(np.float32)
la=cv2.GaussianBlur(cv2.dilate(la,np.ones((7,7),np.uint8)),(0,0),1.5)   # cover the painted roof's soft eave
B=bb.copy(); B[Y0:Y0+LH,X0:X0+LW]=B[Y0:Y0+LH,X0:X0+LW]*(1-L[...,3:]/255)+L[...,:3]*(L[...,3:]/255)
cv2.imwrite('kc/dho_B.png',B.astype(np.uint8)); subprocess.run(['python3','texturize.py','kc/dho_B.png','kc/dho_T.png'])
T=cv2.imread('kc/dho_T.png').astype(np.float32)
# model outline (layer preview coords at 1000 px wide -> full)
s=LW/1000
poly=[(232,300),(235,240),(290,188),(290,125),(390,122),(440,88),(438,55),(484,52),(486,128),(585,126),(690,128),(735,178),(805,238),(882,280),(874,362),(640,362),(638,300)]
poly=[(X0+x*s,Y0+y*s) for x,y in poly]
mm=np.zeros((H,W),np.float32); cv2.fillPoly(mm,[np.int32(poly)],1,cv2.LINE_AA); mm=cv2.GaussianBlur(mm,(0,0),1.2)
# the back wall where the roof was: tile the painted wall's clear strip (mirror-repeat), rows above the table top
strip=base[:,1340:1440]; tile=np.concatenate([strip,strip[:,::-1]]*9,1)[:, :W]
wall=np.zeros_like(base); wall[:]=tile
wall=wall*(np.median(base[20:180,300:1250].reshape(-1,3),0)/np.median(wall[20:180,300:1250].reshape(-1,3),0))  # the strip is in the darker corner
yy=np.mgrid[0:H,0:W][0]
# per-column gain so the rebuilt wall meets the painted wall above the old roof line without a step
bl_b=cv2.GaussianBlur(base,(0,0),4); bl_w=cv2.GaussianBlur(wall,(0,0),4); gain=np.ones((W,3),np.float32)
for x in range(W):
    col=np.nonzero(la[:,x]>0.5)[0]
    if len(col)==0 or col[0]<30: continue
    t=col[0]; gain[x]=bl_b[t-24:t-6,x].mean(0)/np.maximum(bl_w[t-24:t-6,x].mean(0),1)
gain=cv2.GaussianBlur(gain[None],(0,0),sigmaX=25,sigmaY=0)[0]
wall=wall*gain[None]
TOP=555
# table top under the roof: the textured blockout toned to the painted table (mean colour of the visible table front)
tab=T*(np.median(base[600:700,350:900].reshape(-1,3),0)/np.maximum(np.median(T[600:700,350:900].reshape(-1,3),0),1))
room=np.where((yy<TOP)[...,None],wall,tab)
# the lifted roof's shadow is gone: but the model's own shadow on the back wall stays soft
o=room*(1-mm[...,None])+T*mm[...,None]
crop=np.dstack([o,la*255])[Y0:Y0+LH,X0:X0+LW]
crop[...,:3]=np.where((crop[...,3:]<1),0,crop[...,:3])
cv2.imwrite('final/dollhouse_open_at_cu_nurs_dollhouse.png',np.clip(crop,0,255).astype(np.uint8))
c=base.copy(); a=crop[...,3:]/255; c[Y0:Y0+LH,X0:X0+LW]=c[Y0:Y0+LH,X0:X0+LW]*(1-a)+crop[...,:3]*a
cv2.imwrite('w/dho2.jpg',cv2.resize(np.clip(c,0,255).astype(np.uint8),(1200,540)))
