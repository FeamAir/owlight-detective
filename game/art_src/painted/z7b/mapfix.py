import numpy as np, cv2
from PIL import Image
ch=np.asarray(Image.open('r3/chart.png').convert('RGB'),np.float32); CH,CW=ch.shape[:2]
def put(img_path,quad,out,blur):
    a=np.asarray(Image.open(img_path).convert('RGB'),np.float32); H,W=a.shape[:2]
    q=np.float32(quad); x0,y0=q.min(0).astype(int); x1,y1=q.max(0).astype(int)
    paper=np.median(a[y0+4:y1-4,x0+4:x1-4].reshape(-1,3),axis=0)          # local paper tone (light)
    M=cv2.getPerspectiveTransform(np.float32([[0,0],[CW,0],[CW,CH],[0,CH]]),q)
    w=cv2.warpPerspective(ch,M,(W,H),flags=cv2.INTER_AREA)
    m=cv2.warpPerspective(np.ones((CH,CW),np.float32),M,(W,H),flags=cv2.INTER_AREA)
    w=w*(paper/np.array([222,214,192]))                                     # lit like the paper it replaces
    w=cv2.GaussianBlur(w,(0,0),blur)
    a=a*(1-m[...,None])+w*m[...,None]
    Image.fromarray(np.clip(a,0,255).astype(np.uint8)).save(out); print(out,paper)
put('../wt6/game/assets/cu/cu_shed_map.jpg',[[474,277],[698,285],[698,420],[476,441]],'r3/map_new.png',0.5)
put('r3/hoist_new.png',[[1022,347],[1163,347],[1163,440],[1022,440]],'r3/hoist_new2.png',0.6)
