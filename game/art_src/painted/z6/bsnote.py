# cu_ida_bedside r2: the repaint from the pano kept the night table, wall and bed of the panorama but drew the notebook as
# a sheet with a loose ribbon; the open notebook of the first painting is set on the table top (moved with the table).
import numpy as np, cv2
from PIL import Image
new=np.asarray(Image.open('out/cu_ida_bedside_71/00.png').convert('RGB').resize((1600,720),Image.LANCZOS)).astype(np.float32)
old=np.asarray(Image.open('../wt6/game/assets/cu/cu_ida_bedside.jpg').convert('RGB')).astype(np.float32)
H,W=720,1600
poly=np.array([(638,368),(822,353),(850,442),(643,464)],np.int32)
m=np.zeros((H,W),np.uint8); cv2.fillConvexPoly(m,poly,255)
pg=((old.min(2)>120)|((old[...,0]-old[...,1]>50)&(old[...,0]>90))).astype(np.uint8)*(m>0)   # pages and the ribbon
n_,lab,st,_=cv2.connectedComponentsWithStats(pg.astype(np.uint8)); pg=(lab==1+np.argmax(st[1:,4])).astype(np.uint8)
pg=cv2.morphologyEx(pg,cv2.MORPH_CLOSE,np.ones((9,9),np.uint8)); m=cv2.dilate(pg,np.ones((7,7),np.uint8))*255

dx,dy=60,18
M=np.float32([[1,0,dx],[0,1,dy]])
oldw=cv2.warpAffine(old,M,(W,H)); mw=cv2.warpAffine(m,M,(W,H)).astype(np.float32)/255
mw=cv2.GaussianBlur(mw,(0,0),1.2)[...,None]
# the loose ribbon of the repaint, right of the notebook
r,g,b=new[...,0],new[...,1],new[...,2]
rib=((r>80)&(g<0.42*r)&(b<0.42*r)).astype(np.uint8); rib[:370]=0; rib[:,:820]=0; rib[470:]=0; rib[:,915:]=0
rib=cv2.dilate(rib,np.ones((9,9),np.uint8))
sh_=np.roll(new,70,axis=1); rb=cv2.GaussianBlur(rib.astype(np.float32),(0,0),2)[...,None]
new=new*(1-rb)+sh_*rb
# the faint engraved writing on the table top: soften it (top surface only, around the notebook)
top=np.zeros((H,W),np.uint8); cv2.fillConvexPoly(top,np.array([(600,348),(965,348),(980,492),(588,492)],np.int32),255)
ph=np.zeros((H,W),np.uint8); cv2.rectangle(ph,(805,250),(950,365),255,-1)       # the photo stays sharp
tm=cv2.GaussianBlur(((top>0)&(ph==0)).astype(np.float32),(0,0),3)[...,None]
soft=cv2.bilateralFilter(new.astype(np.float32),9,40,9)
soft=cv2.GaussianBlur(soft,(0,0),2.2)
out=new*(1-tm)+soft*tm
# shadow under the notebook
sh=cv2.GaussianBlur(cv2.warpAffine(m,np.float32([[1,0,dx+4],[0,1,dy+5]]),(W,H)).astype(np.float32)/255,(0,0),4)[...,None]
out=out*(1-0.35*sh)
out=out*(1-mw)+oldw*0.92*mw
Image.fromarray(out.clip(0,255).astype(np.uint8)).save('w/cu_ida_bedside_r2.png')
Image.fromarray(out.clip(0,255).astype(np.uint8)).crop((550,200,1050,500)).save('w/bs_r2crop.png')
