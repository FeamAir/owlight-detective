# frag_on_ida_desk @ cu_ida_desk: two tracing sheets on the brass clip (blockout quads, moved off the painted lamp base),
# drawn over the painted close-up crop: translucent warm paper, faint pencil lines, soft shadow, brass clip.
import numpy as np, cv2, sys
from PIL import Image
base=np.asarray(Image.open(sys.argv[1]).convert('RGB')).astype(np.float32); H,W=base.shape[:2]; S=4
sh=np.array([8,10.])
q1=np.array([(25,53),(67.5,17),(131,29.5),(89,71)])+sh
c=q1.mean(0); th=np.radians(5); R=np.array([[np.cos(th),-np.sin(th)],[np.sin(th),np.cos(th)]])
q2=(q1-c)@R.T+c+np.array([2.5,2.0])
def poly(q,blur=0.6):
    m=np.zeros((H*S,W*S),np.uint8); cv2.fillPoly(m,[(q*S).astype(np.int32)],255,cv2.LINE_AA)
    m=cv2.resize(m,(W,H),interpolation=cv2.INTER_AREA).astype(np.float32)/255
    return cv2.GaussianBlur(m,(0,0),blur) if blur else m
def edge(q):
    m=np.zeros((H*S,W*S),np.uint8); cv2.polylines(m,[(q*S).astype(np.int32)],True,255,3,cv2.LINE_AA)
    return cv2.resize(m,(W,H),interpolation=cv2.INTER_AREA).astype(np.float32)/255
o=base.copy()
# soft shadow of both sheets
shd=cv2.GaussianBlur(np.maximum(poly(q1+[1.2,2.0],0),poly(q2+[1.2,2.0],0)),(0,0),2.0)
o*=1-0.28*shd[...,None]
Y,X=np.mgrid[0:H,0:W].astype(np.float32)
light=np.clip(1.08-0.004*(X-30)-0.003*(Y-20),0.85,1.1)[...,None]      # lamp at upper left
paper=np.array([238,228,206.])*light
for q,al in ((q2,0.62),(q1,0.66)):
    m=poly(q)[...,None]
    o=o*(1-al*m)+paper*al*m
    e=edge(q)[...,None]; o=o*(1-0.35*e)+np.array([250,244,228.])*0.35*e
# faint pencil tracing on the top sheet: a few arcs and strokes inside it
L=np.zeros((H*S,W*S),np.uint8); A=lambda u,v:(((1-v)*((1-u)*q1[0]+u*q1[1])+v*((1-u)*q1[3]+u*q1[2]))*S).astype(int)
rng=np.random.default_rng(5)
for k in range(5):
    u0,v0,u1,v1=rng.uniform(0.2,0.8,4); cv2.line(L,tuple(A(u0,v0)),tuple(A(u1,v1)),255,2,cv2.LINE_AA)
for (u,v,r) in ((0.45,0.45,7),(0.62,0.55,4.5)):
    p=A(u,v); cv2.circle(L,tuple(p),int(r*S),255,2,cv2.LINE_AA)
L=cv2.resize(L,(W,H),interpolation=cv2.INTER_AREA).astype(np.float32)/255*poly(q1,0)
o=o*(1-0.2*L[...,None])+np.array([95,85,75.])*0.2*L[...,None]
# brass clip on the upper-left edge of the sheets
cq=np.array([(44,30),(56,24),(61,32),(49,38)])+sh*0.9
cm=poly(cq,0.4)[...,None]
g=np.clip((Y-cq[:,1].min())/(np.ptp(cq[:,1])+1e-3),0,1)[...,None]
brass=np.array([196,160,92.])*(1.15-0.5*g)
o=o*(1-cm)+brass*cm
hl=edge(cq[:2].tolist()+cq[:2][::-1].tolist() and cq)[...,None]*0; 
cs=cv2.GaussianBlur(poly(cq+[1,1.5],0),(0,0),1.2)[...,None]; o=o*(1-0.25*cs*(1-cm))
out=np.clip(o,0,255).astype(np.uint8)
Image.fromarray(out).save(sys.argv[2])
m=np.maximum.reduce([poly(q1,0),poly(q2,0),poly(cq,0),shd])
m=cv2.dilate(m,np.ones((3,3),np.uint8)); m=cv2.GaussianBlur(m,(0,0),1.0); m=np.clip(m*1.3,0,1)
Image.fromarray((m*255).astype(np.uint8)).save(sys.argv[3])
Image.fromarray(np.hstack([base.astype(np.uint8),out])).resize((W*8,H*4),Image.LANCZOS).save('w/fragcu_prev.jpg')
