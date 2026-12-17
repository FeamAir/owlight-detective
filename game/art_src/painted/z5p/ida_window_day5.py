import sys,numpy as np;from PIL import Image;from scipy import ndimage as nd
A=np.asarray(Image.open(sys.argv[1]).convert('RGB'),np.float32);B=np.asarray(Image.open(sys.argv[2]).convert('RGB').resize((4096,2048)),np.float32)
z=np.load('g1/geo.npz');w=z['o_win'].copy();H,W=w.shape
lab,n=nd.label(w);box=np.zeros_like(w);box[680:840,0:120]=True
ids=np.unique(lab[box&w]);ids=ids[ids>0]
m=np.isin(lab,ids);m=nd.binary_dilation(m,iterations=3)
print('ida px',m.sum())
L=B.mean(-1);rng=np.random.default_rng(3)
n=nd.gaussian_filter(rng.normal(0,1,(H,W)),0.8)*3
C=B.copy()
dark=m&(L<70)
yy=np.arange(H)[:,None]*np.ones((1,W))
g=np.clip((yy-700)/120,0,1)
C[dark]=(np.array([44,49,56])*(1.2-0.4*g[...,None]))[dark]  # dark glass, sky reflection at top
pale=m&(B[...,0]>150)&(B[...,0]-B[...,2]>20)
P=B*0.92+np.array([18,16,10])
# faint pencil lines on the tracings
lines=(np.sin(yy*0.9)>0.97)|(np.sin(np.arange(W)[None,:]*0.7+yy*0.2)>0.985)
P=P-lines[...,None]*25
C[pale]=P[pale]
C+=n[...,None]
mf=nd.gaussian_filter(m.astype(np.float32),0.7)[...,None]
R=A*(1-mf)+C*mf
bx=np.zeros_like(m);bx[800:830,0:130]=True
bl=bx&(R[...,2]>R[...,0]+5)&~m
sur=np.median(R[nd.binary_dilation(m,iterations=12)&~nd.binary_dilation(m,iterations=5)],0)
R[nd.binary_dilation(bl,iterations=1)]=sur
Image.fromarray(np.clip(R,0,255).astype(np.uint8)).save(sys.argv[3])
r0,r1,c0,c1=660,860,0,140
Image.fromarray(np.clip(R[r0:r1,c0:c1],0,255).astype(np.uint8)).resize((560,800)).save('g1/ida.jpg')
