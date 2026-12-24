# agree.py BLOCKOUT FITTED OUT [WIN] — keep the blockout's exact content and take the painted answer only where the two
# agree: local correlation of their edge maps and of their colours (window WIN px). Elsewhere the blockout gets the
# painted answer's fine texture (high-pass) and grain only, so nothing the model added or moved survives.
import sys, numpy as np, cv2
b=cv2.imread(sys.argv[1]).astype(np.float32); k=cv2.imread(sys.argv[2]).astype(np.float32); out=sys.argv[3]
Wn=int(sys.argv[4]) if len(sys.argv)>4 else 21
def E(im):
    g=cv2.GaussianBlur(im.mean(2),(0,0),1.2); return np.hypot(cv2.Sobel(g,cv2.CV_32F,1,0),cv2.Sobel(g,cv2.CV_32F,0,1))
eb,ek=E(b),E(k)
def box(x): return cv2.blur(x,(Wn,Wn))
mb,mk=box(eb),box(ek); cov=box(eb*ek)-mb*mk; vb=box(eb*eb)-mb*mb; vk=box(ek*ek)-mk*mk
ncc=cov/np.sqrt(np.maximum(vb*vk,1e-3))
flat=(vb<25)&(vk<25)                                   # both flat: agree if colours are close
cd=np.linalg.norm(cv2.GaussianBlur(b,(0,0),6)-cv2.GaussianBlur(k,(0,0),6),axis=2)
ok=np.where(flat, (cd<60).astype(np.float32), np.clip((ncc-0.35)/0.3,0,1))
# an answer edge where the blockout has none = something added: veto around it
added=cv2.dilate(((ek>25)&(cv2.GaussianBlur(eb,(0,0),3)<6)).astype(np.uint8),np.ones((9,9),np.uint8)).astype(np.float32)
ok=ok*(1-added)
ok=cv2.GaussianBlur(cv2.erode(ok,np.ones((5,5),np.uint8)),(0,0),4)
# texture for the rest: the answer's high-pass, scaled to the blockout's brightness
hp=k-cv2.GaussianBlur(k,(0,0),3)
tex=b*(1+0.9*hp.mean(2,keepdims=True)/np.maximum(cv2.GaussianBlur(k,(0,0),3).mean(2,keepdims=True),8))
# colour: the answer's low-pass tone shifts the blockout towards the painted palette (gently)
lo_k=cv2.GaussianBlur(k,(0,0),25); lo_b=cv2.GaussianBlur(b,(0,0),25)
tex=tex*np.clip(lo_k/np.maximum(lo_b,1),0.6,1.6)**0.6
o=k*ok[...,None]+tex*(1-ok[...,None])
cv2.imwrite(out,np.clip(o,0,255).astype(np.uint8)); cv2.imwrite(out.rsplit('.',1)[0]+'-mask.jpg',(ok*255).astype(np.uint8))
print('answer kept on %.0f%%'%(ok.mean()*100))
