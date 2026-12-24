# safe.py: sec_safe_open on cu_sec_safe: the open safe from a Kontext pass, warped onto the base's safe front
import numpy as np, cv2
from PIL import Image
b=np.asarray(Image.open('../wt8/game/assets/cu/cu_sec_safe.jpg').convert('RGB')).astype(np.float32)
k=np.asarray(Image.open('out/safeopen_k1/fit.png').convert('RGB')).astype(np.float32)
src=np.float32([[460,75],[1138,100],[1138,560],[460,570]]); dst=np.float32([[553,82],[1075,82],[1075,550],[553,550]])
M=cv2.getPerspectiveTransform(src,dst)
w=cv2.warpPerspective(k,M,(1600,720),flags=cv2.INTER_CUBIC)
# the region: the safe's front plus the swung door (its lower corner stands out over the cabinet)
door=cv2.perspectiveTransform(np.float32([[[902,100],[1140,135],[1140,540],[940,618]]]),M)[0]
print(door.round())
m=np.zeros((720,1600),np.float32)
cv2.rectangle(m,(556,84),(1072,548),1,-1)
cv2.fillPoly(m,[door.astype(np.int32)],1)
cv2.fillPoly(m,[np.array([[880,80],[1080,80],[1080,119],[885,92]],np.int32)],0)
m=cv2.GaussianBlur(m,(0,0),1.2)
# match exposure to the base around the safe
ref=b[84:548,556:1072].reshape(-1,3).mean(0); cur=w[84:548,556:1072].reshape(-1,3).mean(0)
print(ref,cur)
w=w*1.1
o=b*(1-m[...,None])+w*m[...,None]
np.save('w/safe_m.npy',m); Image.fromarray(np.clip(w,0,255).astype(np.uint8)).save('w/safe_w.png')
Image.fromarray(np.clip(o,0,255).astype(np.uint8)).save('w/safe_comp.png')
Image.fromarray(np.clip(o,0,255).astype(np.uint8)).crop((400,0,1300,720)).save('w/safe_compz.png')

x0,y0,ww,hh=int(round(0.0544*1600)),0,1114,720
L=np.dstack([np.clip(w,0,255),m*255])[y0:y0+hh,x0:x0+ww]
Image.fromarray(L.astype(np.uint8),'RGBA').save('lay/sec_safe_open_at_cu_sec_safe.png',optimize=True)
