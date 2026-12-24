# pipes.py: cu_boil_pipes assembled on the blockout's exact layout from pieces of a Kontext answer (row 40) that
# drew one row of sockets too few: the 5 × 5 enamel plates each get the answer's plate with its socket, placed on the
# blockout plate; the iron frame from the answer's frame; the brick wall tiled from the answer's clear wall; the brass
# plate and the copper stub from the answer; the small fittings keep the blockout with material. Light: the blockout's.
import numpy as np, cv2, sys
sys.path.insert(0,'/tmp/claude-0/-home-user-owlight-detective/2d70e854-6891-5837-8dce-a0065bfdf5bd/scratchpad/z9')
B=cv2.imread('blk/cu_boil_pipes.jpg').astype(np.float32); A=cv2.imread('out/cu_boil_pipes_m2/fit.png').astype(np.float32)
H,W=720,1600; rng=np.random.default_rng(10)
lum=cv2.GaussianBlur(B.mean(2),(0,0),25); light=(lum/np.median(lum))[...,None]
def fit(src,w,h): return cv2.resize(src,(w,h),interpolation=cv2.INTER_AREA)
# wall
sys.path.insert(0,'../wt8/game/art_src/painted/z10'); from brick import brickwall
wall=brickwall(H,W,np.median(A[200:400,0:200].reshape(-1,3),0)*2.1,bw=250,bh=84,m=10,seed=4)
o=wall*np.clip(light,0.3,2.2)
# frame (iron) where the blockout is near-black
fm=np.zeros((H,W),np.float32); cv2.rectangle(fm,(393,21),(1208,713),1,-1)     # the frame's outer edge (blockout)
iron=np.full((H,W,3),[24,26,28],np.float32)*(1+0.18*cv2.GaussianBlur(rng.normal(0,1,(H,W)).astype(np.float32),(0,0),1.2))[...,None]
edge=cv2.morphologyEx(fm,cv2.MORPH_GRADIENT,np.ones((5,5),np.uint8)); iron+= (edge*22)[...,None]
o=o*(1-fm[...,None])+iron*np.clip(light,0.5,1.6)*fm[...,None]
# plates
plate=A[80:215,620:722]
Y=[51,177,305,435,566]; Hh=[105,107,108,110,112]
hsv=cv2.cvtColor(B.astype(np.uint8),cv2.COLOR_BGR2HSV)
for j in range(5):
    for i in range(5):
        ax,ay=int(440+150.3*i),Y[j]
        X0,Y0=max(ax-25,0),max(ay-15,0); win=hsv[Y0:ay+Hh[j]+15,X0:ax+119+25]
        m=((win[...,2]>90)&(win[...,1]<150)).astype(np.uint8)
        nn,ll,ss,cc=cv2.connectedComponentsWithStats(m); k=np.argmax(ss[1:,4])+1
        px,py,pw,ph=ss[k,:4]; px+=X0; py+=Y0
        t=fit(plate,pw,ph); g=B[py:py+ph,px:px+pw].mean()/np.median(B[51:156,741:859].mean(2))
        o[py:py+ph,px:px+pw]=t*np.clip(g,0.55,1.25)*np.array([0.92,1.0,1.12])
        sh=np.zeros((H,W),np.float32); sh[py+ph:py+ph+5,px+3:px+pw+3]=1; o=o*(1-0.4*cv2.GaussianBlur(sh,(0,0),2)[...,None])
# brass plate and copper stub (blockout places)
o[55:135,200:362]=fit(A[67:165,213:405],162,80)
cs=np.zeros((H,W),np.float32); cv2.rectangle(cs,(265,398),(428,432),1,-1)
cp=np.zeros_like(o); cp[398:433,265:429]=fit(A[442:488,332:482],164,35); cs=cv2.GaussianBlur(cs,(0,0),1); o=o*(1-cs[...,None])+cp*cs[...,None]
# fittings: blockout with a brass tint and grain
for (fx0,fy0,fx1,fy1) in ((1230,160,1282,255),(1236,440,1285,535)):
    reg=B[fy0:fy1,fx0:fx1]; t=reg.mean(2,keepdims=True)*np.array([0.45,0.8,1.05])*(1+0.08*rng.normal(0,1,reg.shape[:2]))[...,None]
    msk=(np.abs(reg-B[fy0+2,fx0+2]).sum(2)>40).astype(np.float32)[...,None]; o[fy0:fy1,fx0:fx1]=o[fy0:fy1,fx0:fx1]*(1-msk)+t*msk
o=o+rng.normal(0,2.0,(H,W))[...,None]
cv2.imwrite('kc/boil_pipes_b.png',np.clip(o,0,255).astype(np.uint8))
