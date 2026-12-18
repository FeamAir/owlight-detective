# shed_open @ VP-PIER-1: the open padlock on the hasp with the anchor key in it (blockout place), drawn over the inpaint.
import numpy as np, cv2
from PIL import Image
d='out/shed_open_at_VP-PIER-1_a/'
o=np.asarray(Image.open(d+'res.png').convert('RGB')).astype(np.float32); H,W=o.shape[:2]; S=4
def lay(draw, col, a=1.0, blur=0.5):
    global o
    m=np.zeros((H*S,W*S),np.uint8); draw(m)
    m=cv2.resize(m,(W,H),interpolation=cv2.INTER_AREA).astype(np.float32)/255
    m=cv2.GaussianBlur(m,(0,0),blur)[...,None]*a
    c=col(m) if callable(col) else np.array(col,np.float32)
    o=o*(1-m)+c*m
P=lambda x,y:(int(x*S),int(y*S))
Y=np.mgrid[0:H,0:W][0].astype(np.float32)[...,None]
# shadow
lay(lambda m:cv2.rectangle(m,P(80,757),P(103,786),255,-1),(20,16,12),0.5,2.5)
# shackle (open, swung aside) — dark iron ring
lay(lambda m:cv2.ellipse(m,P(84,750),(int(8*S),int(9*S)),0,180,360,255,int(2.6*S),cv2.LINE_AA),(70,62,52))
# body: brass with a top-lit gradient
lay(lambda m:cv2.rectangle(m,P(77,752),P(99,780),255,-1),lambda m:np.array([112,88,50.])*np.clip(1.2-(Y-752)/34,0.55,1.15))
lay(lambda m:cv2.line(m,P(78,753),P(98,753),255,int(1.2*S),cv2.LINE_AA),(160,132,80),0.6)
# key: shank out of the keyhole, ring and the small anchor below
lay(lambda m:cv2.line(m,P(88,770),P(108,772),255,int(1.6*S),cv2.LINE_AA),(95,88,78))
lay(lambda m:cv2.circle(m,P(112,772),int(4*S),255,int(1.5*S),cv2.LINE_AA),(95,88,78))
lay(lambda m:(cv2.line(m,P(112,776),P(112,788),255,int(1.2*S),cv2.LINE_AA),cv2.ellipse(m,P(112,786),(int(4*S),int(3*S)),0,0,180,255,int(1.2*S),cv2.LINE_AA)),(112,90,52))
o+=np.random.default_rng(2).normal(0,4,o.shape[:2])[...,None]*(cv2.GaussianBlur(((np.abs(o-np.asarray(Image.open(d+"res.png").convert("RGB")).astype(np.float32)).sum(2))>6).astype(np.float32),(0,0),1)[...,None])
o=cv2.GaussianBlur(o,(0,0),0.6)*0.5+o*0.5
Image.fromarray(np.clip(o,0,255).astype(np.uint8)).save(d+'res_lock.png')
a=np.asarray(Image.open(d+'mask.png')).astype(np.float32)/255
m=np.zeros((H,W),np.float32); cv2.rectangle(m,(70,738),(122,796),1,-1); m=cv2.GaussianBlur(m,(0,0),2)
Image.fromarray((np.maximum(a,m)*255).astype(np.uint8)).save(d+'mask_lock.png')
Image.fromarray(np.clip(o,0,255).astype(np.uint8)).crop((40,700,200,830)).resize((640,520),Image.LANCZOS).save('w/shedlock.jpg')
