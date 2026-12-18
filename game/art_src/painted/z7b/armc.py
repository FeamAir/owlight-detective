# composite arm pieces: segments of a source picture mapped (rotate + scale along / across) onto a background.
# armc.py CFG.json — {"bg":…, "out":…, "segs":[{"src":…, "p0","p1","w","q0","q1","wscale","sw"}], "shadow":0.3}
import sys, json, numpy as np, cv2
from PIL import Image
cfg=json.load(open(sys.argv[1]))
bg=np.asarray(Image.open(cfg['bg']).convert('RGB')).astype(np.float32); H,W=bg.shape[:2]
out=bg.copy(); cache={}
def load(p):
    if p not in cache: cache[p]=np.asarray(Image.open(p).convert('RGB')).astype(np.float32)
    return cache[p]
for s in cfg['segs']:
    S0=load(s['src'])
    p0,p1,q0,q1=[np.array(s[k],np.float32) for k in ('p0','p1','q0','q1')]
    dp=p1-p0; dq=q1-q0; lp=np.linalg.norm(dp); lq=np.linalg.norm(dq)
    up=dp/lp; uq=dq/lq; ws=s.get('wscale',1.0)
    Sm=np.array([up,[-up[1],up[0]]]).T; Dm=np.array([uq*lq/lp,np.array([-uq[1],uq[0]])*ws]).T
    M=Dm@np.linalg.inv(Sm); t=q0-M@p0
    wp=cv2.warpAffine(S0,np.hstack([M,t[:,None]]),(W,H),flags=cv2.INTER_LANCZOS4,borderMode=cv2.BORDER_REFLECT)
    m=np.zeros((H*4,W*4),np.uint8)
    cv2.line(m,tuple((q0*4).astype(int)),tuple((q1*4).astype(int)),255,max(1,int(s['w']*ws*4)),cv2.LINE_AA)
    if 'poly' in s:   # optional extra shape in dest coords (e.g. the hand)
        cv2.fillPoly(m,[(np.array(s['poly'])*4).astype(np.int32)],255,cv2.LINE_AA)
    m=cv2.resize(m,(W,H),interpolation=cv2.INTER_AREA).astype(np.float32)/255
    m=cv2.GaussianBlur(m,(0,0),s.get('feather',1.2))
    sh=cv2.GaussianBlur(np.roll(m,(cfg.get('shy',10),cfg.get('shx',10)),axis=(0,1)),(0,0),cfg.get('shblur',9))*cfg.get('shadow',0.3)
    out=out*(1-sh[...,None]*(1-m[...,None]))
    out=out*(1-m[...,None])+wp*m[...,None]
Image.fromarray(np.clip(out,0,255).astype(np.uint8)).save(cfg['out'])
