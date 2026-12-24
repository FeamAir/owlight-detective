# nursdoor_open @ cu_gal_nursdoor (rect x 273, 803 x 720): the painted door (leaf 672..942 x 95..645) swung open
# towards the gallery on its left hinges; in the doorway the nursery under the lantern (Kontext on the blockout layer's
# view, row 28); warm light spilling onto the gallery floor.
import numpy as np, cv2
base=cv2.imread('../wt8/game/assets/cu/cu_gal_nursdoor.jpg').astype(np.float32)
k=cv2.imread('out/nd_k1/00.png').astype(np.float32)
H,W=720,1600; X0,LW=273,803; rng=np.random.default_rng(9)
k=cv2.resize(k,(385,720),interpolation=cv2.INTER_AREA)        # back to the padded crop size (blockout x 618..1003)
o=np.zeros((H,W,3),np.float32); a=np.zeros((H,W),np.float32)
def put(img,m,soft=0.8):
    global o,a
    m=cv2.GaussianBlur(m.astype(np.float32),(0,0),soft); o=o*(1-m[...,None])+img*m[...,None]; a=np.maximum(a,m)
# the room: crop x 62..352 (inside its door frame) -> opening 672..942, uniform scale
s=270/290; view=cv2.resize(k[:,62:352],(270,int(720*s)),interpolation=cv2.INTER_AREA)
big=np.zeros_like(o); top=95-int(40*s); vh=min(view.shape[0],H-top); big[top:top+vh,672:942]=view[:vh]
om=np.zeros((H,W),np.float32); om[95:646,672:942]=1; put(big,om,0.6)
# the inner reveal of the frame (left and top), dark wood
rv=np.zeros((H,W),np.float32); cv2.fillPoly(rv,[np.int32([(672,95),(942,95),(930,108),(684,108)])],1); put(np.zeros_like(o)+[18,26,36],rv,0.6)
# the leaf swung out: the painted leaf onto a quad hinged at x 672
leaf=base[95:646,672:943].copy()
q=np.float32([(470,52),(672,95),(672,645),(470,700)])
M=cv2.getPerspectiveTransform(np.float32([(0,0),(271,0),(271,551),(0,551)]),q)
lw=cv2.warpPerspective(leaf,M,(W,H),flags=cv2.INTER_AREA)
lm=np.zeros((H,W),np.float32); cv2.fillPoly(lm,[np.int32(q)],1,cv2.LINE_AA)
xx=np.mgrid[0:H,0:W][1].astype(np.float32)
lw=lw*(0.55+0.25*np.clip((xx-470)/202,0,1))[...,None]          # turned from the sconce: darker towards its free edge
put(lw,lm,0.7)
# the leaf's edge (thickness) catching the lantern light from the room
ed=np.zeros((H,W),np.float32); cv2.fillPoly(ed,[np.int32([(462,50),(470,52),(470,700),(462,702)])],1,cv2.LINE_AA)
put(np.zeros_like(o)+np.array([60,96,140],np.float32),ed,0.5)
# light spilling from the doorway onto the gallery floor (a warm trapezoid widening towards us)
yy=np.mgrid[0:H,0:W][0].astype(np.float32)
sp=np.zeros((H,W),np.float32); cv2.fillPoly(sp,[np.int32([(672,646),(942,646),(1040,720),(640,720)])],1,cv2.LINE_AA)
sp=cv2.GaussianBlur(sp,(0,0),10)*(1-lm)*(1-om)
glow=base*(1+np.array([0.25,0.55,0.95],np.float32)*0.6)
o=o*(1-sp[...,None])+glow*sp[...,None]; a=np.maximum(a,sp)
lay=np.dstack([np.clip(o,0,255),np.clip(a,0,1)*255]); lay[...,:3]=np.where((a<0.003)[...,None],0,lay[...,:3])
crop=np.clip(lay[:,X0:X0+LW],0,255).astype(np.uint8)
cv2.imwrite('final/nursdoor_open_at_cu_gal_nursdoor.png',crop)
al=crop[...,3:].astype(np.float32)/255; c=base.copy(); c[:,X0:X0+LW]=c[:,X0:X0+LW]*(1-al)+crop[...,:3]*al
cv2.imwrite('w/nd2.jpg',cv2.resize(c,(1200,540)))
