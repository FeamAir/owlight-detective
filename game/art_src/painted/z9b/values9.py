# values9.py: value sprites of zone 9 besides the wagons (wagons.py).
#   inlay_flower_<n>.png (n = 1..8 petals, 72 x 72): a marquetry flower for the secretaire's satinwood band — pale holly
#     petals with a thin ebony line, an ebony heart, veneer grain; the engine puts them on boud_flower_1..7.
#   cube_face.png (96 x 96): one face of a nursery cube, pale beech, worn edges and corners, no sign: the engine burns
#     the sign on it (SignDraw, colour #3A2414) — the cubes turn, so the sign is not baked in.
import numpy as np, cv2, os
OUT=os.path.join(os.path.dirname(__file__),'..','..','..','assets','values_z9'); rng=np.random.default_rng(19)
def grain(h,w,s=1.0):
    n=cv2.GaussianBlur(rng.normal(0,1,(h,w)).astype(np.float32),(0,0),sigmaX=6*s,sigmaY=0.7*s); return n/np.abs(n).max()
def flower(n,S=72,SS=4):
    W=S*SS; c=W/2; yy,xx=np.mgrid[0:W,0:W].astype(np.float32)
    petal=np.zeros((W,W),np.float32); line=np.zeros((W,W),np.uint8)
    for k in range(n):
        a=-np.pi/2+2*np.pi*k/n; L=W*0.4; wdt=min(W*(0.12 if n>2 else 0.15), 0.8*L*0.55*np.sin(np.pi/max(n,2)))   # petals never overlap: each one countable
        pc=(c+np.cos(a)*L*0.55,c+np.sin(a)*L*0.55)
        m=np.zeros((W,W),np.uint8); cv2.ellipse(m,(int(pc[0]),int(pc[1])),(int(L*0.5),int(wdt)),np.degrees(a),0,360,255,-1,cv2.LINE_AA)
        petal=np.maximum(petal,m/255.); cv2.ellipse(line,(int(pc[0]),int(pc[1])),(int(L*0.5),int(wdt)),np.degrees(a),0,360,255,int(1.6*SS),cv2.LINE_AA)
        cv2.line(line,(int(c),int(c)),(int(c+np.cos(a)*L*0.9),int(c+np.sin(a)*L*0.9)),160,int(0.8*SS),cv2.LINE_AA)   # the vein
    heart=((xx-c)**2+(yy-c)**2<(W*0.1)**2).astype(np.float32)
    holly=np.array([176,214,228],np.float32); ebony=np.array([22,30,40],np.float32)
    col=holly[None,None]*(1+0.07*grain(W,W,SS)[...,None])
    col=col*(1-line[...,None]/255.*0.85)+ebony*(line[...,None]/255.*0.85)
    col=col*(1-heart[...,None])+ebony*heart[...,None]
    a=np.clip(np.maximum(petal,heart)+line/255.,0,1)
    im=np.dstack([col,a*235]); return cv2.resize(im,(S,S),interpolation=cv2.INTER_AREA)
for n in range(1,9): cv2.imwrite(f'{OUT}/inlay_flower_{n}.png',np.clip(flower(n),0,255).astype(np.uint8))
S=96; yy,xx=np.mgrid[0:S,0:S].astype(np.float32)
beech=np.array([118,160,196],np.float32)
face=beech*(1+0.08*grain(S,S)[...,None]+0.03*rng.normal(0,1,(S,S))[...,None])
edge=np.minimum(np.minimum(xx,S-1-xx),np.minimum(yy,S-1-yy)); face=face*(0.78+0.22*np.clip(edge/7,0,1))[...,None]
for _ in range(14):                                      # dents and worn spots
    x,y=rng.integers(4,S-4,2); cv2.circle(face,(int(x),int(y)),int(rng.integers(1,3)),tuple(float(v) for v in beech*0.82),-1,cv2.LINE_AA)
al=np.full((S,S),255,np.float32); r=6
for cx,cy in ((r,r),(S-1-r,r),(r,S-1-r),(S-1-r,S-1-r)):        # rounded corners
    m=((xx-cx)**2+(yy-cy)**2>r*r)&(np.abs(xx-cx)>=0)&(((xx<r)|(xx>S-1-r))&((yy<r)|(yy>S-1-r)))
    al[m&(np.hypot(xx-cx,yy-cy)>r)]=0
cv2.imwrite(f'{OUT}/cube_face.png',np.dstack([np.clip(face,0,255),al]).astype(np.uint8))
print('ok')
