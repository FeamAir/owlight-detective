# panel.py: cu_boil_panel from the fitted Kontext answer (row 22): the board under the glass toned back to matt brass
# (the answer made it cream), the engraving-like marks round the two wheels' rims smoothed away (no lettering:
# the wheels' teeth and numbers are the screen's, 13.2 п. 4).
import numpy as np, cv2
a=cv2.imread('kc/boil_panel_f.png').astype(np.float32); H,W=a.shape[:2]
yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
bm=np.zeros((H,W),np.float32); bm[77:557,404:1064]=1; bm=cv2.GaussianBlur(bm,(0,0),2)
L=a.mean(2,keepdims=True); brass=np.array([62,118,160],np.float32)/np.array([82.6,137.5,159.8]).mean()
a=a*(1-bm[...,None])+(L*0.78*brass*np.array([0.85,0.95,1.05]))*bm[...,None]   # matt brass, darker than the answer's cream
med=cv2.medianBlur(np.clip(a,0,255).astype(np.uint8),7).astype(np.float32)
for cx,cy in ((465,310),(995,310)):
    rr=np.hypot(xx-cx,yy-cy); ring=((rr>30)&(rr<58)).astype(np.float32); ring=cv2.GaussianBlur(ring,(0,0),1.5)[...,None]
    a=a*(1-ring)+med*ring
cv2.imwrite('kc/boil_panel_b.png',np.clip(a,0,255).astype(np.uint8))
