# ida_table_filled at VP-IDA-1: the generated pano had a green book where the summary-table notebook lies; put a paper sheet
# there (shape from the blockout render of the patch frame, kit base.png), lit like the desk, and the filled layer over it.
import numpy as np, math, cv2, yaml, sys
from PIL import Image
K='kit/ida_table_filled_at_VP-IDA-1/'
base=np.asarray(Image.open(K+'base.png').convert('RGB')).astype(np.float32)
pat=np.asarray(Image.open(K+'patch.png').convert('RGB')).astype(np.float32)
pv=np.asarray(Image.open(K+'painted.png').convert('RGB')).astype(np.float32)
h,w=base.shape[:2]
L=yaml.safe_load(open('../wt6/game/data/world/patch_layers.yaml'))
L=[l for l in (L['patches']['ida_table_filled']['shown_in']) if l.get('vp')=='VP-IDA-1'][0]
cam=L['cam']
# paper = bright, low-saturation pixels of the blockout frame (the notebook incl. its rulings), grown over the lines
lum=base.mean(2); sat=base.max(2)-base.min(2)
paper=((lum>200)&(sat<40)).astype(np.uint8)
paper=cv2.morphologyEx(paper,cv2.MORPH_CLOSE,np.ones((9,9),np.uint8))
n,lab,st,_=cv2.connectedComponentsWithStats(paper); paper=(lab==1+np.argmax(st[1:,4])).astype(np.float32)
lamp=((pv[...,0]>110)&(pv[...,0]-pv[...,2]>45)&(pv[...,1]>80)).astype(np.uint8)
lamp=cv2.dilate(lamp,np.ones((3,3),np.uint8))
paper=paper.astype(np.float32)*(1-lamp)
paper=cv2.GaussianBlur(paper,(0,0),0.8)[...,None]
shade=np.linspace(1.0,0.85,w)[None,:,None]          # the lamp is to the left
tone=np.array([178,166,142],np.float32)*shade
lines=np.clip((255-lum)/255,0,1)[...,None]*paper      # rulings of the blockout notebook
empty=pv*(1-paper)+(tone*(1-0.35*lines))*paper
d=np.abs(pat-base).max(2)>12
slip=(d&(pat.mean(2)>150)&(paper[...,0]>0.5)).astype(np.float32)
slip=cv2.GaussianBlur(slip,(0,0),0.6)[...,None]
filled=empty*(1-slip)+tone*np.array([1.0,0.92,0.72],np.float32)*slip
edge=np.clip((d&(pat.mean(2)<=150)).astype(np.float32),0,1)[...,None]*paper
filled=filled*(1-0.25*edge)
al=cv2.GaussianBlur(cv2.dilate(((np.abs(filled-empty).max(2)>3)*255).astype(np.uint8),np.ones((3,3),np.uint8)).astype(np.float32),(0,0),1.0)
Image.fromarray(np.dstack([np.clip(filled,0,255),al]).astype(np.uint8),'RGBA').save('ptch/ida_table_filled_at_VP-IDA-1.png')
# write the empty sheet into the panorama: pano pixel -> camera -> frame
src=sys.argv[1]; dst=sys.argv[2]
eq=np.asarray(Image.open(src).convert('RGB')).astype(np.float32); H,W=eq.shape[:2]
yaw,pitch=math.radians(cam['yaw']),math.radians(cam['pitch'])
f=np.array([math.sin(yaw)*math.cos(pitch),math.sin(pitch),-math.cos(yaw)*math.cos(pitch)])
r=np.cross(f,[0,1,0]); r/=np.linalg.norm(r); u=np.cross(r,f)
x0,y0,x1,y1=cam['rect']; tx,ty=cam['tx'],cam['ty']
cx=int((0.5+L['yaw']/360)*W); cy=int((0.5-L['pitch']/180)*H)
ys,xs=np.mgrid[cy-40:cy+40,cx-60:cx+60]
yy=np.radians((xs+0.5)/W*360-180); pp=np.radians(90-(ys+0.5)/H*180)
D=np.stack([np.sin(yy)*np.cos(pp),np.sin(pp),-np.cos(yy)*np.cos(pp)],-1)
df=D@f; X=(D@r)/df/tx; Y=(D@u)/df/ty
U=((X+1)/2-x0)/(x1-x0)*w-0.5; V=((1-Y)/2-y0)/(y1-y0)*h-0.5
src_img=np.dstack([empty,paper]).astype(np.float32)
sm=cv2.remap(src_img,U.astype(np.float32),V.astype(np.float32),cv2.INTER_AREA if False else cv2.INTER_LINEAR,borderMode=cv2.BORDER_CONSTANT,borderValue=0)
a=sm[...,3:4]; reg=eq[cy-40:cy+40,cx-60:cx+60]
eq[cy-40:cy+40,cx-60:cx+60]=reg*(1-a)+sm[...,:3]*a
Image.fromarray(np.clip(eq,0,255).astype(np.uint8)).save(dst,quality=92)
print('frame',w,h,'pano px',cx,cy,'paper px in pano',int((a>0.5).sum()))
