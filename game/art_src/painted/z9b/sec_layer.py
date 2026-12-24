# secretaire_open @ cu_boud_secretaire (rect x 290, y 229, 1020 x 491): the open secretaire in the closed view, built
# from the painted open view (cu_boud_secretaire_lock): the interior by a homography of its back wall, the dial plate
# and the tray on their blockout places, the fall board with its leather by the homography of the leather's corners,
# the opened secret slot painted on the blockout's place.
import numpy as np, cv2
s=cv2.imread('final/cu_boud_secretaire_lock.png').astype(np.float32)
base=cv2.imread('final/cu_boud_secretaire.png').astype(np.float32)
H,W=720,1600; X0,Y0,LW,LH=290,229,1020,491
def hw(src,ps,pd): return cv2.warpPerspective(src,cv2.getPerspectiveTransform(np.float32(ps),np.float32(pd)),(W,H),flags=cv2.INTER_AREA)
o=np.zeros((H,W,3),np.float32); a=np.zeros((H,W),np.float32)
def put(img,mask,soft=0.8):
    global o,a
    m=cv2.GaussianBlur(mask.astype(np.float32),(0,0),soft); o=o*(1-m[...,None])+img*m[...,None]; a=np.maximum(a,m)
# interior (back wall with the carcass sides): lock (450,0)-(1150,0)-(1150,372)-(450,372)
inner_src=s.copy()
ip=np.zeros(s.shape[:2],np.uint8); cv2.rectangle(ip,(676,206),(925,320),255,-1)               # the plate out of it first
inner_src=cv2.inpaint(np.clip(inner_src,0,255).astype(np.uint8),ip,9,cv2.INPAINT_TELEA).astype(np.float32)
iw=hw(inner_src,[(450,0),(1150,0),(1150,372),(450,372)],[(533,206),(1070,206),(1070,530),(533,530)])
im=np.zeros((H,W),np.float32); cv2.rectangle(im,(533,206),(1070,530),1,-1); put(iw*0.85,im)          # inside is darker
# dial plate
pl=s[206:320,676:925]; plt=cv2.resize(pl,(882-716+4,516-448+4),interpolation=cv2.INTER_AREA)
pm=np.zeros((H,W),np.float32); pm[448:448+plt.shape[0],716:716+plt.shape[1]]=1
big=np.zeros_like(o); big[448:448+plt.shape[0],716:716+plt.shape[1]]=plt; put(big,pm,1.0)
# secret slot opened (blockout 910..1050 x 305..385): a dark cavity, the drawer's side catching the light
sl=np.zeros((H,W),np.float32); cv2.rectangle(sl,(910,305),(1050,385),1,-1)
cav=np.zeros_like(o)+np.array([14,16,20],np.float32)
yy,xx=np.mgrid[0:H,0:W].astype(np.float32); cav=cav+(np.clip((xx-910)/140,0,1)*10)[...,None]
put(cav,sl,0.8)
o[305:307,910:1050]=np.array([40,55,75]); o[305:385,1032:1050]=s[420:500,1170:1188]*1.1   # rim and drawer side
# fall board: frame and leather by the leather's corners
board_src=[(450,385),(1160,385),(1300,632),(297,632)]; board_dst=[(540,550),(1060,550),(1150,658),(450,658)]
bw=hw(s,board_src,board_dst)
bm=np.zeros((H,W),np.float32); Hb=cv2.getPerspectiveTransform(np.float32(board_src),np.float32(board_dst))
outer=cv2.perspectiveTransform(np.float32([[(430,368),(1180,368),(1360,662),(235,662)]]),Hb)[0]
cv2.fillPoly(bm,[np.int32(outer)],1,cv2.LINE_AA)
# the lock view's tray is on the board already: keep it only if it lands on the blockout's tray, else paint it out
tr=cv2.perspectiveTransform(np.float32([[(748,447),(1350,528)]]),Hb)[0]; print('tray lands at',tr.round())
put(bw,bm,0.8)
# board front edge (thickness) below the outer quad
fe=np.zeros((H,W),np.float32); cv2.fillPoly(fe,[np.int32([outer[3],outer[2],outer[2]+[0,12],outer[3]+[0,12]])],1,cv2.LINE_AA)
edge=np.zeros_like(o)+np.median(s[655:665,300:1300].reshape(-1,3),0)*0.8; put(edge,fe,0.6)
# shadow of the board on the lower cupboard
shd=cv2.GaussianBlur(np.roll(fe,10,0),(0,0),8)*(1-a); 
lay=np.dstack([np.clip(o,0,255),np.clip(a,0,1)*255])
# add the shadow as dark alpha where nothing else is
sh_a=np.clip(shd*0.6,0,1); lay[...,3]=np.maximum(lay[...,3],sh_a*255); lay[...,:3]=np.where((a<0.01)[...,None],0,lay[...,:3])
crop=lay[Y0:Y0+LH,X0:X0+LW]
cv2.imwrite('final/secretaire_open_at_cu_boud_secretaire.png',crop.astype(np.uint8))
al=crop[...,3:]/255; c=base.copy(); c[Y0:Y0+LH,X0:X0+LW]=c[Y0:Y0+LH,X0:X0+LW]*(1-al)+crop[...,:3]*al
cv2.imwrite('w/so2.jpg',cv2.resize(c,(1200,540)))
