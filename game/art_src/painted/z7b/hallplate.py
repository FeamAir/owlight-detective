# cu_hall_mech_plate: the inpainted plate came with letters and frames; clear the face (keep edge, screws) and engrave
# two blank lines like the blockout (the text is shown as a document).
import numpy as np, cv2
from PIL import Image
a=cv2.cvtColor(np.asarray(Image.open('out/hp_fix/00.png').convert('RGB')),cv2.COLOR_RGB2BGR)
x0,y0,x1,y1=976,268,1172,380
g=cv2.cvtColor(a,cv2.COLOR_BGR2GRAY).astype(np.float32)
box=np.zeros(g.shape,np.uint8); box[y0:y1,x0:x1]=255
for (cx,cy) in [(970,270),(1172,284),(970,372),(1170,389)]: cv2.circle(box,(cx,cy),9,0,-1)
loc=cv2.GaussianBlur(cv2.dilate(g,np.ones((15,15),np.uint8)),(0,0),6)
ink=((g<loc-28)&(box>0)).astype(np.uint8)*255
ink=cv2.dilate(ink,np.ones((5,5),np.uint8))&box
o=cv2.inpaint(a,ink,6,cv2.INPAINT_TELEA)
# soften what is left of the letters: blur the face a bit, then grain
f=o.astype(np.float32); bl=cv2.GaussianBlur(f,(0,0),2.2)
m=cv2.GaussianBlur((box>0).astype(np.float32),(0,0),2)[...,None]
f=f*(1-m)+bl*m
rng=np.random.default_rng(3); f+=rng.normal(0,3.0,f.shape[:2])[...,None]*m
S=4; L=np.zeros((720*S,1600*S),np.uint8); Hh=np.zeros_like(L)
for yy in (312,350):
    p=(1002*S,int(yy*S)); q=(1146*S,int((yy+10)*S))
    cv2.line(L,p,q,255,int(1.6*S),cv2.LINE_AA); cv2.line(Hh,(p[0],p[1]+2*S),(q[0],q[1]+2*S),255,int(1.2*S),cv2.LINE_AA)
L=cv2.resize(L,(1600,720),interpolation=cv2.INTER_AREA).astype(np.float32)/255; Hh=cv2.resize(Hh,(1600,720),interpolation=cv2.INTER_AREA).astype(np.float32)/255
f=f*(1-0.6*L[...,None])+18*Hh[...,None]
f=np.clip(f,0,255).astype(np.uint8)
Image.fromarray(cv2.cvtColor(f,cv2.COLOR_BGR2RGB)).save('w/hp_final.png')
Image.fromarray(cv2.cvtColor(f,cv2.COLOR_BGR2RGB)).crop((900,200,1250,400)).resize((700,400)).save('w/hp_zoom.jpg')
