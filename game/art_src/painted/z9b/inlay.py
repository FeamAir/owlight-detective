# cu_boud_secretaire: the marquetry band (blockout x 527..1073, y 106..203) as satinwood veneer with the ebony vine
# exactly where the blockout's dark marks are (no flowers: their number is a values layer).
import numpy as np, cv2
b=cv2.imread('../wt8/game/assets/cu/cu_boud_secretaire.jpg').astype(np.float32)
o=cv2.imread('final/cu_boud_secretaire.png').astype(np.float32)
L=b.mean(2); H,W=L.shape; x0,x1,y0,y1=527,1074,106,204
reg=np.zeros((H,W),bool); reg[y0:y1,x0:x1]=True
dash=reg&(L<120)
rng=np.random.default_rng(4)
gr=cv2.GaussianBlur(rng.normal(0,1,(H,W)).astype(np.float32),(0,0),sigmaX=40,sigmaY=0.7)
gr2=cv2.GaussianBlur(rng.normal(0,1,(H,W)).astype(np.float32),(0,0),sigmaX=8,sigmaY=0.5)
sat=np.array([84,146,200],np.float32)*(1+0.1*gr+0.06*gr2)[...,None]
eb=np.array([30,36,46],np.float32)*(1+0.12*gr2)[...,None]
lum=cv2.GaussianBlur(o.mean(2),(0,0),25); sh=np.clip(lum/np.median(lum[reg]),0.75,1.2)
t=sat*sh[...,None]*0.82
d=cv2.GaussianBlur(dash.astype(np.float32),(0,0),0.6)
t=t*(1-d[...,None])+eb*sh[...,None]*d[...,None]
for yy in (y0+3,y1-4): t[yy:yy+2,x0:x1]=t[yy:yy+2,x0:x1]*0.5
m=np.zeros((H,W),np.float32); m[y0:y1,x0:x1]=1; m=cv2.GaussianBlur(m,(0,0),0.7)
o=o*(1-m[...,None])+t*m[...,None]
cv2.imwrite('final/cu_boud_secretaire.png',np.clip(o,0,255).astype(np.uint8))
cv2.imwrite('w/inlay.jpg',o[y0-40:y1+40,x0-40:x1+40])
