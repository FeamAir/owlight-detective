# idadoor_open at VP-GAL-1: Ida's door open (as in the blockout layer: the leaf swung in, a light gap on the left and at the
# top), the leaf = the painted leaf of the gallery pano warped to its new place; through the gap — Ida's painted room.
import numpy as np, cv2, math
from PIL import Image
K='kit/idadoor_open_at_VP-GAL-1/'
pv=np.asarray(Image.open(K+'painted.png').convert('RGB')).astype(np.float32); h,w=pv.shape[:2]
TL,TR,BR,BL=[np.float32(p) for p in [(120,200),(355,135),(355,1100),(120,1015)]]
opening=np.float32([TL,TR,BR,BL])
# open leaf: hinge on the right edge, free edge moves right and its top/bottom move in (perspective into the room)
k=0.19
nTL=TL+k*(TR-TL)+np.float32([0,28]); nBL=BL+k*(BR-BL)+np.float32([0,-14])
nTR=TR+np.float32([0,8]); nBR=BR+np.float32([0,-4])
newleaf=np.float32([nTL,nTR,nBR,nBL])
# Ida's room seen through the doorway: view of the painted Ida pano away from the door
def view(p,yaw,pitch,hf,W,H):
    eq=np.asarray(Image.open(p).convert('RGB'));EH,EW=eq.shape[:2]
    y,pt=math.radians(yaw),math.radians(pitch)
    f=np.array([math.sin(y)*math.cos(pt),math.sin(pt),-math.cos(y)*math.cos(pt)]);r=np.cross(f,[0,1,0]);r/=np.linalg.norm(r);u=np.cross(r,f)
    tx=math.tan(math.radians(hf)/2);ty=tx*H/W
    X,Y=np.meshgrid((2*(np.arange(W)+.5)/W-1)*tx,(1-2*(np.arange(H)+.5)/H)*ty)
    d=f+X[...,None]*r+Y[...,None]*u
    yy=np.degrees(np.arctan2(d[...,0],-d[...,2]));pp=np.degrees(np.arctan2(d[...,1],np.hypot(d[...,0],d[...,2])))
    return eq[np.clip(((0.5-pp/180)*EH).astype(int),0,EH-1),(((0.5+yy/360)%1)*EW).astype(int)%EW].astype(np.float32)
room=view('w/ida_work_tbl.jpg',66,-2,34,w,h)
room=cv2.GaussianBlur(room,(0,0),1.6)*np.array([1.12,0.96,0.74],np.float32)*1.08
mo=np.zeros((h,w),np.float32); cv2.fillConvexPoly(mo,opening.astype(np.int32),1.0)
ml=np.zeros((h,w),np.float32); cv2.fillConvexPoly(ml,newleaf.astype(np.int32),1.0)
Hm=cv2.getPerspectiveTransform(opening,newleaf)
leaf=cv2.warpPerspective(pv,Hm,(w,h),flags=cv2.INTER_LINEAR)
leaf*=np.linspace(0.82,0.95,w)[None,:,None]       # turned away from the gallery light, darker at the free edge
out=pv.copy()
gap=np.clip(mo-ml,0,1)
out=out*(1-mo[...,None])+room*mo[...,None]
out=out*(1-ml[...,None])+leaf*ml[...,None]
# a thin edge of the leaf (its thickness) along the free edge
edge=np.zeros((h,w),np.float32); cv2.line(edge,tuple(nTL.astype(int)),tuple(nBL.astype(int)),1.0,4)
out=out*(1-edge[...,None]*ml[...,None]*0+edge[...,None]*0.0)
cv2.line(out,tuple((nTL-[5,0]).astype(int)),tuple((nBL-[5,0]).astype(int)),(70,45,30),5,cv2.LINE_AA)
# warm spill on the gallery floor in front of the door
yy,xx=np.mgrid[0:h,0:w].astype(np.float32)
cx,cy=(BL[0]+BR[0])/2-20,(BL[1]+BR[1])/2+40
spill=np.exp(-(((xx-cx)/110)**2+((yy-cy)/45)**2))*(yy>(BL[1]+(BR[1]-BL[1])*(xx-BL[0])/(BR[0]-BL[0])))
out=out*(1+0.35*spill[...,None]*np.array([1.0,0.85,0.6],np.float32))
al=np.clip(cv2.dilate(mo,np.ones((5,5),np.uint8))+np.clip(spill*3,0,1),0,1)
al=cv2.GaussianBlur(al,(0,0),1.5)
Image.fromarray(np.dstack([np.clip(out,0,255),al*255]).astype(np.uint8),'RGBA').save('ptch/idadoor_open_at_VP-GAL-1.png')
Image.fromarray(np.clip(out,0,255).astype(np.uint8)).save('w/idadoor_prev.png')
