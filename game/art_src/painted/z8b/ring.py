# ring.py: the dial ring raised behind the owl's back, the base's compartment open with the punch card (procedural, brass)
import numpy as np, cv2
from PIL import Image
rng=np.random.default_rng(31)
def brass_ring(H,W,cx,cy,rx,ry,band,light=(-0.6,-0.8),notches=12,tilt=0.0):
    yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
    X=(xx-cx)/rx; Y=(yy-cy)/ry; r=np.sqrt(X*X+Y*Y); th=np.arctan2(Y,X)
    t=band/ry
    inner=1-t
    ringm=np.clip((1-r)*ry/1.2,0,1)*np.clip((r-inner)*ry/1.2,0,1)
    # shading: lit from the upper left, bevel across the band
    lx,ly=light; facing=0.5+0.5*(-(np.cos(th)*lx+np.sin(th)*ly))
    u=np.clip((r-inner)/t,0,1)                                   # 0 inner edge → 1 outer edge
    bevel=0.75+0.35*np.sin(u*np.pi)-0.15*(u>0.82)
    grooves=1-0.25*np.exp(-((u-0.33)/0.035)**2)-0.25*np.exp(-((u-0.70)/0.035)**2)
    base=np.array([138,96,34],np.float32)
    col=base*(0.35+0.7*facing)[...,None]*bevel[...,None]*grooves[...,None]
    # notch marks: twelve short dark radial bars between the grooves
    ang=(th+np.pi)/(2*np.pi)*notches; frac=np.abs(ang-np.round(ang))
    nm=(frac<0.045)&(u>0.38)&(u<0.66)
    col[nm]*=0.35
    # specular arc
    col=col*(1+0.18*np.sin(th*3+1.3)+0.08*np.sin(th*7))[...,None]
    spec=np.exp(-((th+2.2)/0.35)**2)*np.exp(-((u-0.55)/0.18)**2)
    col=col+spec[...,None]*np.array([120,100,60])
    col=col*(1+cv2.GaussianBlur(rng.normal(0,1,(H,W)).astype(np.float32),(0,0),1.0)[...,None]*0.05)
    return col,ringm
def owl_mask(a):
    L=cv2.GaussianBlur(a.mean(2),(0,0),1.5); h=cv2.cvtColor(a.astype(np.uint8),cv2.COLOR_RGB2HSV)
    red=((h[...,0]<10)|(h[...,0]>165))&(h[...,1]>80)
    fg=((L>34)&~red).astype(np.uint8)
    fg=cv2.morphologyEx(fg,cv2.MORPH_OPEN,np.ones((3,3),np.uint8))
    fg=cv2.morphologyEx(fg,cv2.MORPH_CLOSE,np.ones((15,15),np.uint8))
    n,lab,st,_=cv2.connectedComponentsWithStats(fg)
    k=1+int(np.argmax(st[1:,cv2.CC_STAT_AREA])); o=(lab==k).astype(np.uint8)
    cs,_=cv2.findContours(o,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_SIMPLE); o=np.zeros_like(o); cv2.drawContours(o,cs,-1,1,-1)
    return cv2.GaussianBlur(o.astype(np.float32),(0,0),1.0)
if __name__=='__main__':
    a=np.asarray(Image.open('final/cu_midnight_reading.png').convert('RGB')).astype(np.float32); H,W=a.shape[:2]
    owl=owl_mask(a)
    o=a.copy()
    # the stem from behind the shoulder up to the ring
    stem=np.zeros((H,W),np.float32); cv2.line(stem,(1035,470),(1060,430),1,10,cv2.LINE_AA)
    o=o*(1-stem[...,None])+np.array([95,70,32])*stem[...,None]
    ce,re_=brass_ring(H,W,1093,293,158,182,46)                 # the ring's thickness: its edge, darker, a little behind
    k=(re_*(1-owl))[...,None]; o=o*(1-k)+ce*0.42*k
    col,rm=brass_ring(H,W,1085,290,158,182,46)
    k=(rm*(1-owl))[...,None]
    o=o*(1-k)+col*k
    # warm bounce of the ring on the owl's back edge, faint
    # the base: compartment open, punch card up
    yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
    hole=(xx>=772)&(xx<838)&(yy>=668)&(yy<688)
    o[hole]=o[hole]*0.25+np.array([8,6,5])
    flap=(xx>=770)&(xx<840)&(yy>=688)&(yy<696)
    o[flap]=np.array([120,90,40])*(0.8+0.3*((yy[flap]-694)/9))[...,None]
    card=np.zeros((H,W),np.float32); cv2.fillPoly(card,[np.array([[778,672],[830,672],[836,612],[784,608]])],1,cv2.LINE_AA)
    cc=np.array([176,160,126])*(0.75+0.25*((yy-608)/64))[...,None]
    for ry_ in range(620,668,9):
        for rx_ in range(788,830,8):
            if rng.random()<0.55: cv2.circle(cc,(rx_+int((ry_-608)*-0.09),ry_),2,(40,34,28),-1,cv2.LINE_AA)
    k=card[...,None]; o=o*(1-k)+cc*k
    o=o+rng.normal(0,1.2,o.shape[:2])[...,None]*(np.abs(o-a).sum(2)>3)[...,None]
    Image.fromarray(np.clip(o,0,255).astype(np.uint8)).save('w/mid_ringup.png')
    Image.fromarray(np.clip(o,0,255).astype(np.uint8)).crop((500,0,1400,720)).save('w/mid_upz.png')
