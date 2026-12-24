import numpy as np, cv2
from PIL import Image
old=np.asarray(Image.open('out/cu_mus_boxes_i1/00.png').convert('RGB')).copy()
new=np.asarray(Image.open('w/boxes_w.png').convert('RGB'))
rects={'dancer':(440,112,525,222),'owl':(1060,360,1150,462),'carousel':(420,355,565,466),'bird':(725,355,900,466)}
# clean background: old figures inpainted away
m=np.zeros(old.shape[:2],np.uint8)
for (x0,y0,x1,y1) in rects.values(): cv2.rectangle(m,(x0,y0),(x1,y1-4),255,-1)
oldf=old.astype(np.float32); hsv=cv2.cvtColor(old,cv2.COLOR_RGB2HSV)
fab_old=((hsv[...,0]<11)|(hsv[...,0]>168))&(hsv[...,1]>60)
mo=((~fab_old)&(m>0)).astype(np.uint8)*255
mo=cv2.dilate(mo,np.ones((7,7),np.uint8))
clean=cv2.inpaint(old,mo,9,cv2.INPAINT_TELEA)
out=old.copy().astype(np.float32)
for k,(x0,y0,x1,y1) in rects.items():
    n=new[y0:y1,x0:x1]; hs=cv2.cvtColor(np.ascontiguousarray(n),cv2.COLOR_RGB2HSV)
    fab=((hs[...,0]<11)|(hs[...,0]>168))&(hs[...,1]>60)
    fig=((~fab)&(hs[...,2]>45)).astype(np.uint8)*255
    fig=cv2.morphologyEx(fig,cv2.MORPH_OPEN,np.ones((3,3),np.uint8))
    fig=cv2.morphologyEx(fig,cv2.MORPH_CLOSE,np.ones((13,13),np.uint8))
    cs,_=cv2.findContours(fig,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_SIMPLE)
    fig=np.zeros_like(fig)
    for c in cs:
        if cv2.contourArea(c)>60: cv2.drawContours(fig,[c],-1,255,-1)
    a=cv2.GaussianBlur(fig.astype(np.float32)/255,(0,0),1.0)[...,None]
    bg=clean[y0:y1,x0:x1].astype(np.float32)
    out[y0:y1,x0:x1]=bg*(1-a)+n.astype(np.float32)*a
Image.fromarray(np.clip(out,0,255).astype(np.uint8)).save('w/boxes_m.png')
Image.fromarray(np.clip(out,0,255).astype(np.uint8)).crop((300,60,1300,520)).save('w/boxz.png')
# the ship hull: the model's lettering smoothed off (horizontal median over the hull band)
o=np.asarray(Image.open('w/boxes_m.png')).astype(np.float32)
from numpy.lib.stride_tricks import sliding_window_view as swv
y0,y1,x0,x1=192,213,1072,1160
reg=o[y0:y1,x0-12:x1+12]; med=np.median(swv(reg,25,axis=1),axis=-1)[:, :x1-x0]
o[y0:y1,x0:x1]=med
Image.fromarray(np.clip(o,0,255).astype(np.uint8)).save('w/boxes_m.png')
Image.fromarray(np.clip(o,0,255).astype(np.uint8)).crop((300,60,1300,520)).save('w/boxz.png')
