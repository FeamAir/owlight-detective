# cu_gal_idadoor_lantern: the gallery from the fitted Kontext answer (row 33); the figure stays the blockout's
# (people are done later for the whole game), pasted back exactly; the lantern's warm pool on the panelling and floor.
import numpy as np, cv2
b=cv2.imread('../wt8/game/assets/cu/cu_gal_idadoor_lantern.jpg').astype(np.float32); k=cv2.imread('kc/ida_kf.png').astype(np.float32)
H,W=720,1600; yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
lx,ly=745,425
g=np.exp(-(((xx-lx)/260)**2+((yy-ly)/200)**2))
o=k*(1+g[...,None]*np.array([0.35,0.75,1.3]))
m=np.zeros((H,W),np.float32)
cv2.ellipse(m,(787,272),(30,36),0,0,360,1,-1); cv2.fillPoly(m,[np.int32([(735,292),(840,292),(852,540),(722,540)])],1)
cv2.rectangle(m,(762,520),(812,602),1,-1); cv2.rectangle(m,(718,385),(768,500),1,-1)
# refine: within the polygons keep only pixels that differ from the wall/door (the figure), by the blockout's own edges
m=cv2.GaussianBlur(m,(0,0),1.2)
# (the answer kept the blockout figure as it was: no paste-back needed, a pasted box showed its background)
o=o+np.random.default_rng(4).normal(0,2.2,(H,W))[...,None]
cv2.imwrite('final/cu_gal_idadoor_lantern.png',np.clip(o,0,255).astype(np.uint8))
cv2.imwrite('w/ida2.jpg',cv2.resize(np.clip(o,0,255).astype(np.uint8),(1200,540)))
