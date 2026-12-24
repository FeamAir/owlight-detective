# crank.py: phono_crank on cu_mus_phono: the brass crank in its socket on the right side of the case, a turned wooden grip
import numpy as np, cv2
from PIL import Image
def draw(a,sock,s=1.0,out=None):
    H,W=a.shape[:2]; o=a.copy(); m=np.zeros((H,W),np.float32)
    sx,sy=sock
    def seg(p,q,w,col,hi):
        mk=np.zeros((H,W),np.float32); cv2.line(mk,p,q,1,max(1,int(w)),cv2.LINE_AA)
        h=np.zeros((H,W),np.float32); cv2.line(h,(p[0],p[1]-max(1,int(w/3))),(q[0],q[1]-max(1,int(w/3))),1,1,cv2.LINE_AA)
        return mk,h
    parts=[]
    p0=(sx,sy); p1=(int(sx+16*s),sy); p2=(int(sx+20*s),int(sy+26*s)); p3=(int(sx+30*s),int(sy+27*s))
    # shadow on the case side and the curtain
    sh=np.zeros((H,W),np.float32); cv2.line(sh,(p1[0]+2,p1[1]+3),(p2[0]+3,p2[1]+3),1,max(2,int(3*s)),cv2.LINE_AA)
    sh=cv2.GaussianBlur(sh,(0,0),2*s)*0.45; o=o*(1-sh[...,None]); m=np.maximum(m,sh)
    brass=np.array([150,110,48],np.float32); hi=np.array([235,200,120],np.float32)
    for (p,q,w) in [(p0,p1,3.2*s),(p1,p2,3.0*s)]:
        mk,h=seg(p,q,w,brass,hi)
        o=o*(1-mk[...,None])+brass*0.8*mk[...,None]; o=o*(1-h[...,None]*0.5)+hi*(h[...,None]*0.5); m=np.maximum(m,mk)
    # the boss on the socket
    b=np.zeros((H,W),np.float32); cv2.circle(b,p0,int(3.5*s),1,-1,cv2.LINE_AA); o=o*(1-b[...,None])+brass*b[...,None]; m=np.maximum(m,b)
    # the grip: a turned dark wood handle sticking out toward us at the end of the arm
    g=np.zeros((H,W),np.float32); cv2.ellipse(g,(p2[0]+int(4*s),p2[1]),(int(7*s),int(4*s)),0,0,360,1,-1,cv2.LINE_AA)
    wood=np.array([70,36,22],np.float32); o=o*(1-g[...,None])+wood*g[...,None]; m=np.maximum(m,g)
    gh=np.zeros((H,W),np.float32); cv2.ellipse(gh,(p2[0]+int(3*s),p2[1]-int(2*s)),(int(5*s),int(1*s)),0,0,360,1,-1,cv2.LINE_AA)
    o=o*(1-gh[...,None]*0.6)+np.array([140,90,60])*gh[...,None]*0.6
    return np.clip(o,0,255),m
if __name__=='__main__':
    a=np.asarray(Image.open('../wt8/game/assets/cu/cu_mus_phono.jpg').convert('RGB')).astype(np.float32)
    o,m=draw(a,(926,226),1.0)
    x0,y0,x1,y1=910,208,970,264
    al=cv2.GaussianBlur(np.clip(m,0,1),(0,0),0.5)
    Image.fromarray(np.clip(np.dstack([o,al*255])[y0:y1,x0:x1],0,255).astype(np.uint8),'RGBA').save('lay/phono_crank_at_cu_mus_phono.png',optimize=True)
    print([round(x0/1600,4),round(y0/720,4),round((x1-x0)/1600,4),round((y1-y0)/720,4)],[x1-x0,y1-y0])
    c=a*(1-al[...,None])+o*al[...,None]
    Image.fromarray(c.astype(np.uint8)).crop((760,170,990,280)).resize((690,330),Image.LANCZOS).save('w/crank_chk.png')
