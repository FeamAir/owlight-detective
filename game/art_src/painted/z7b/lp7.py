# layer patch: lp7.py KITDIR TAG "PROMPT" STRENGTH CS SEED [EXTRA_MASK.png] — painted view + blockout patch under alpha
# as the source (canny keeps the new shape), inpainted inside the dilated alpha (∪ extra mask), back to the frame size
# → out/<kit>_<TAG>/res.png (RGB, frame px) and mask.png (soft alpha for the RGBA patch).
import sys, os, subprocess, numpy as np, cv2
from PIL import Image
kd,tag,prompt,st,cs,seed=sys.argv[1],sys.argv[2],sys.argv[3],sys.argv[4],sys.argv[5],sys.argv[6]
extra=sys.argv[7] if len(sys.argv)>7 else None
name=os.path.basename(kd.rstrip('/'))
P=np.asarray(Image.open(os.environ.get('PAINTED',kd+'/painted.png')).convert('RGB')).astype(np.float32)
B=np.asarray(Image.open(kd+'/patch.png').convert('RGB')).astype(np.float32)
A=np.asarray(Image.open(kd+'/alpha.png').convert('L')).astype(np.float32)/255
H,W=A.shape
m=(A>0.02).astype(np.uint8)*255
if extra: m=np.maximum(m,np.asarray(Image.open(extra).convert('L').resize((W,H))))
d=max(3,int(0.012*max(W,H)))
m=cv2.dilate(m,np.ones((2*d+1,2*d+1),np.uint8))
src=P*(1-A[...,None])+B*A[...,None]
s=max(1.0,1024/max(W,H)); s=min(s,1536/max(W,H)) if max(W,H)>1536 else s
w2,h2=int(round(W*s/16))*16,int(round(H*s/16))*16
w2,h2=max(w2,256),max(h2,256)
od=f'out/{name}_{tag}'; os.makedirs('w/lp',exist_ok=True)
Image.fromarray(src.astype(np.uint8)).resize((w2,h2),Image.LANCZOS).save(f'w/lp/{name}_src.png')
Image.fromarray(m).resize((w2,h2),Image.NEAREST).save(f'w/lp/{name}_m.png')
if not os.path.exists(f'{od}/00.png'):
    r=subprocess.run([sys.executable,'i2i7.py',f'w/lp/{name}_src.png',od,f'{name}: слой (inpaint по каркасу)',prompt,st,cs,seed,f'w/lp/{name}_m.png'],capture_output=True,text=True)
    print(r.stdout.strip()[-160:],r.stderr.strip()[-300:])
R=Image.open(f'{od}/00.png').convert('RGB').resize((W,H),Image.LANCZOS); R.save(f'{od}/res.png')
soft=cv2.GaussianBlur(m.astype(np.float32)/255,(0,0),max(1.0,d/2.5)); soft=np.clip(soft*1.15,0,1)
soft=np.maximum(soft,A)
Image.fromarray((soft*255).astype(np.uint8)).save(f'{od}/mask.png')
comp=P*(1-soft[...,None])+np.asarray(R).astype(np.float32)*soft[...,None]
Image.fromarray(comp.astype(np.uint8)).save(f'{od}/comp.png')
