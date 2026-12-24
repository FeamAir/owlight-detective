# racks.py: cu_cel_racks from the Kontext answer (row 23, already in register with the blockout); the answer moved the
# bulb to the middle — it is taken out and put back where the blockout (and the panorama) hangs it.
import numpy as np, cv2
a=cv2.imread('out/cu_cel_racks_m1/fit.png'); H,W=a.shape[:2]
a=a.astype(np.float32)
# the old bulb and its halo: covered by the same ceiling and wall 270 px to the left, feathered
src=np.roll(a,270,1); m=np.zeros((H,W),np.float32); cv2.ellipse(m,(797,60),(110,120),0,0,360,1,-1); m=cv2.GaussianBlur(m,(0,0),25)
lo=lambda x: cv2.GaussianBlur(x,(0,0),40)
src=src*(lo(a)/np.maximum(lo(src),1))**0.0
a=a*(1-m[...,None])+src*m[...,None]
yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
glow=np.exp(-(((xx-1332)/150)**2+((yy-56)/110)**2))[...,None]; a=a+glow*np.array([30,70,110],np.float32)
cv2.line(a,(1332,0),(1332,46),(30,32,36),2,cv2.LINE_AA)
cv2.ellipse(a,(1332,57),(9,12),0,0,360,(150,215,245),-1,cv2.LINE_AA); cv2.ellipse(a,(1331,55),(4,6),0,0,360,(235,250,255),-1,cv2.LINE_AA)
cv2.imwrite('kc/cel_racks_b.png',np.clip(a,0,255).astype(np.uint8))
