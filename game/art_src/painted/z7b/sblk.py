# blockout of the shed search corner at the PIER-03 spot layout (values PZ-PIER-03.spots, fractions of 1600x720)
import numpy as np, math, random
from PIL import Image, ImageDraw, ImageFilter
W,H=1600,720; random.seed(3); rng=np.random.default_rng(3)
X=lambda f:int(f*W); Y=lambda f:int(f*H)
im=Image.new('RGB',(W,H)); d=ImageDraw.Draw(im)
FL=0.74
# wall planks
x=0
while x<W:
    w=random.randint(78,104); c=random.randint(-14,14)
    d.rectangle((x,0,x+w,Y(FL)),fill=(92+c,58+c//2,34+c//3)); d.line((x,0,x,Y(FL)),fill=(40,26,16),width=3)
    if random.random()<0.35: d.line((x+1,Y(0.02),x+1,Y(FL)-random.randint(0,200)),fill=(190,180,160),width=2)  # light gap
    x+=w
# top beam and rail
d.rectangle((0,0,W,Y(0.05)),fill=(55,36,22)); d.rectangle((0,Y(0.62),X(0.72),Y(0.655)),fill=(60,38,24))
# floor boards (along the wall, perspective: widening towards the viewer)
y=Y(FL); k=0
while y<H:
    h=int(16+k*9); c=random.randint(-10,10)
    d.rectangle((0,y,W,y+h),fill=(84+c,62+c,44+c)); d.line((0,y,W,y),fill=(38,28,20),width=2); y+=h; k+=1
d.line((0,Y(FL),W,Y(FL)),fill=(30,20,12),width=4)
# wet streaks under the decoy hooks and puddles
for fx in (0.50,0.64):
    m=Image.new('L',(W,H)); ImageDraw.Draw(m).polygon([(X(fx)-16,Y(0.36)),(X(fx)+16,Y(0.36)),(X(fx)+34,Y(FL)),(X(fx)-30,Y(FL))],fill=170)
    im.paste(Image.new('RGB',(W,H),(45,28,18)),(0,0),m.filter(ImageFilter.GaussianBlur(14))); d=ImageDraw.Draw(im)
    d.ellipse((X(fx)-70,Y(0.77),X(fx)+70,Y(0.83)),fill=(48,40,34)); d.ellipse((X(fx)-50,Y(0.78),X(fx)+40,Y(0.815)),fill=(120,118,112))
# dry, paler wall patch around the dry hook
d.rectangle((X(0.30)-40,Y(0.10),X(0.30)+40,Y(0.47)),fill=(112,76,46))
# shelf
d.polygon([(X(0.20),Y(0.47)),(X(0.70),Y(0.47)),(X(0.71),Y(0.525)),(X(0.19),Y(0.525))],fill=(150,142,128))  # dusty top
d.rectangle((X(0.19),Y(0.525),X(0.71),Y(0.542)),fill=(70,46,28))
for bx in (0.24,0.62): d.polygon([(X(bx),Y(0.542)),(X(bx)+12,Y(0.542)),(X(bx)+12,Y(0.60)),(X(bx),Y(0.565))],fill=(60,40,24))
# hat circle (clean ring in the dust)
d.ellipse((X(0.30)-62,Y(0.478),X(0.30)+62,Y(0.518)),fill=(98,72,50))
# hooks: block + iron hook
def hook(fx,fy,dry):
    cx,cy=X(fx),Y(fy)
    d.rectangle((cx-14,cy-34,cx+14,cy+6),fill=(70,48,30) if not dry else (120,86,56))
    col=(40,36,34) if dry else (88,46,24)
    d.line((cx,cy-20,cx,cy+30),fill=col,width=9); d.arc((cx-2,cy+10,cx+34,cy+52),0,180,fill=col,width=9)
    d.line((cx+32,cy+31,cx+32,cy+18),fill=col,width=8)
hook(0.30,0.34,True); hook(0.50,0.34,False); hook(0.64,0.34,False)
# twine loop on a nail above the dry hook
d.ellipse((X(0.30)-5,Y(0.165)-5,X(0.30)+5,Y(0.165)+5),fill=(30,28,26))
d.line([(X(0.30),Y(0.17)),(X(0.30)-14,Y(0.21)),(X(0.30)-6,Y(0.245)),(X(0.30)+10,Y(0.235)),(X(0.30)+3,Y(0.17))],fill=(200,182,130),width=5)
d.line([(X(0.30)-6,Y(0.245)),(X(0.30)-12,Y(0.275))],fill=(200,182,130),width=4)
# nail with fibres
d.ellipse((X(0.40)-6,Y(0.27)-6,X(0.40)+6,Y(0.27)+6),fill=(30,28,26))
for i in range(60):
    a=rng.uniform(0,2*math.pi); r=rng.uniform(4,26); x0,y0=X(0.40)+rng.normal(0,3),Y(0.27)+rng.normal(0,3)
    d.line((x0,y0,x0+r*math.cos(a),y0+r*0.7*math.sin(a)+6),fill=(206,198,180),width=2)
# net hanging on the left with a shoulder dent at (0.16,0.34)
net=Image.new('L',(W,H)); nd=ImageDraw.Draw(net)
x0,x1,y0,y1=X(0.05),X(0.25),Y(0.07),Y(0.64); cx,cy=X(0.16),Y(0.34)
def warp(px,py):
    dx,dy=(px-cx)/95,(py-cy)/60; s=math.exp(-(dx*dx+dy*dy)); return px+0.25*(px-cx)*s, py+0.25*(py-cy)*s+(py-y0)*0.05*math.sin((px-x0)/40)
step=34
for i in range(-20,20):
    pts=[]; 
    for t in np.linspace(0,1,60):
        px=x0+(i*step)+t*(y1-y0); py=y0+t*(y1-y0)
        if x0<=px<=x1: pts.append(warp(px,py))
    if len(pts)>1: nd.line(pts,fill=255,width=3)
    pts=[]
    for t in np.linspace(0,1,60):
        px=x1-(i*step)-t*(y1-y0); py=y0+t*(y1-y0)
        if x0<=px<=x1: pts.append(warp(px,py))
    if len(pts)>1: nd.line(pts,fill=255,width=3)
sh=Image.new('L',(W,H)); ImageDraw.Draw(sh).ellipse((cx-85,cy-48,cx+85,cy+52),fill=150); sh=sh.filter(ImageFilter.GaussianBlur(25))
im=Image.composite(Image.new('RGB',(W,H),(40,26,16)),im,sh)
im=Image.composite(Image.new('RGB',(W,H),(196,184,150)),im,net)
d=ImageDraw.Draw(im)
for nx in (0.06,0.24): d.ellipse((X(nx)-6,Y(0.07)-6,X(nx)+6,Y(0.07)+6),fill=(30,28,26))
# lantern decoy hanging at (0.70,0.20)
lx,ly=X(0.70),Y(0.20)
d.line((lx,Y(0.05),lx,ly-46),fill=(30,28,26),width=4)
d.polygon([(lx-26,ly-40),(lx+26,ly-40),(lx+32,ly+40),(lx-32,ly+40)],fill=(60,52,40)); d.rectangle((lx-20,ly-30,lx+20,ly+30),fill=(170,140,80))
d.rectangle((lx-36,ly+40,lx+36,ly+52),fill=(45,40,34)); d.polygon([(lx-30,ly-40),(lx+30,ly-40),(lx,ly-62)],fill=(45,40,34))
# rope coil decoy at (0.10,0.72) on the floor
for r in range(80,20,-10): d.ellipse((X(0.10)-r,Y(0.75)-r*0.38,X(0.10)+r,Y(0.75)+r*0.38),outline=(176,150,100),width=8)
# water gate (lattice), opening on the right 0.73-0.95 x 0.30-0.82
gx0,gx1,gy0,gy1=X(0.73),X(0.955),Y(0.28),Y(0.86)
d.rectangle((gx0-20,gy0-24,gx1+20,gy1),fill=(36,26,18))               # opening frame
d.rectangle((gx0,gy0,gx1,gy1),fill=(150,160,160))                       # daylight / water beyond
d.rectangle((gx0,Y(0.60),gx1,gy1),fill=(70,88,92))
for i in range(9):
    xx=gx0+i*(gx1-gx0)//8; d.line((xx,gy0,xx,gy1),fill=(66,50,36),width=14)
d.rectangle((gx0,gy0,gx1,gy0+18),fill=(66,50,36)); d.rectangle((gx0,gy1-22,gx1,gy1),fill=(66,50,36)); d.rectangle((gx0,Y(0.53),gx1,Y(0.575)),fill=(66,50,36))
# rusty bolt + cobweb from bolt to post
bx,by=X(0.80),Y(0.552)
d.rectangle((bx-50,by-12,bx+40,by+12),fill=(120,62,30)); d.rectangle((bx+40,by-20,bx+58,by+20),fill=(100,52,26)); d.ellipse((bx-62,by-10,bx-44,by+10),fill=(110,58,28))
web=[(X(0.84),Y(0.45)),(X(0.865),Y(0.53)),(X(0.86),Y(0.62))]
for p in web:
    d.line((bx+58,by,p[0],p[1]),fill=(225,225,220),width=2)
for t in (0.35,0.6,0.85):
    pts=[(bx+58+(p[0]-bx-58)*t,by+(p[1]-by)*t) for p in web]; d.line(pts,fill=(225,225,220),width=1)
# threshold sill with dry footprints and daylight
d.polygon([(X(0.44),Y(0.85)),(X(0.73),Y(0.85)),(X(0.75),Y(0.94)),(X(0.42),Y(0.94))],fill=(132,112,86))
d.rectangle((X(0.42),Y(0.94),X(0.75),Y(0.975)),fill=(60,42,28))
for i,(fx,fy) in enumerate([(0.53,0.885),(0.60,0.905),(0.66,0.88)]):
    cx2,cy2=X(fx),Y(fy); d.ellipse((cx2-26,cy2-12,cx2+16,cy2+12),fill=(96,80,62)); d.ellipse((cx2+20,cy2-9,cx2+36,cy2+9),fill=(96,80,62))
im.save('r3/sblk.png')
