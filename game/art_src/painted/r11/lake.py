import numpy as np
from PIL import Image
from scipy import ndimage
A2=np.asarray(Image.open('/home/user/owlight-detective/game/assets/pano/pan_alley_fork_day.jpg').convert('RGB'),np.float32)
A1=np.asarray(Image.open('/home/user/owlight-detective/game/assets/pano/pan_alley_n1_day.jpg').convert('RGB'),np.float32)
OX=int((0.5-40/360)*4096); OY=int((0.5-15/180)*2048); X1o=295
# A2 crop x c -> A1 x X1o+c (bearing aligned), same rows
cx0,cx1,cy0,cy1=330,985,95,252
src=A1[OY+cy0:OY+cy1,X1o+cx0:X1o+cx1]
h,w=src.shape[:2]
m=np.ones((h,w),np.float32)
# soft edges: left/right 25 px, bottom 12 px, top: sky->keep A1 sky but fade over 30 px
ramp=lambda n,N: np.clip(np.minimum(np.arange(N),np.arange(N)[::-1])/n,0,1)
m*=ramp(25,w)[None,:]; m*=np.clip(np.arange(h)[::-1]/12,0,1)[:,None]; m*=np.clip(np.arange(h)/30,0,1)[:,None]
m=m[...,None]
reg=A2[OY+cy0:OY+cy1,OX+cx0:OX+cx1]
A2[OY+cy0:OY+cy1,OX+cx0:OX+cx1]=reg*(1-m)+src*m
Image.fromarray(np.clip(A2,0,255).astype(np.uint8)).save('l1.png')
# AI mask (band coords): x 130..1080, y 60..640 of the crop; white = repaint, keep A1 core and the A2 trees at left
BX0,BY0,BX1,BY1=OX+120,OY+40,OX+1085,OY+650
mm=np.zeros((BY1-BY0,BX1-BX0),bool)
yy,xx=np.mgrid[BY0:BY1,BX0:BX1]; cxx=xx-OX; cyy=yy-OY
mm|=(cxx>=150)&(cxx<=1080)&(cyy>=120)&(cyy<=630)   # far shore + meadow + bush
core=(cxx>=375)&(cxx<=955)&(cyy>=100)&(cyy<=238)
mm&=~core
mm&=~((cxx<215)&(cyy<600))  # A2 alley trees at the left edge
Image.fromarray((mm*255).astype(np.uint8)).save('m_lake.png')
print(BX0,BY0,BX1,BY1)
