# lake depth chart drawn from values release PZ-PIER-04 (grid 8x6, shore row 5, jetty, islet, piles with numbers, owl sign pile,
# depth contours and soundings dots; no depth numbers — the screen draws them) → r3/chart.png
import numpy as np, math, yaml
from PIL import Image, ImageDraw, ImageFont, ImageFilter
from scipy import ndimage as nd
V=yaml.safe_load(open('../wt6/game/data/values/release.yaml'))['PZ-PIER-04']['all']
CW,CH=980,700; S=2; cw,ch=CW*S,CH*S
gx,gy=V['grid']; shore=V['shore_row']
mx,my=40*S,36*S; cs_x=(cw-2*mx)/gx; cs_y=(ch-2*my)/gy
C=lambda c,r:(mx+(c+0.5)*cs_x, my+(r+0.5)*cs_y)
im=Image.new('RGB',(cw,ch),(222,214,192)); d=ImageDraw.Draw(im)
rng=np.random.default_rng(3)
# water: irregular lake outline over rows 0..shore-1
pts=[]
for t in np.linspace(0,2*math.pi,120,endpoint=False):
    rx=(cw-2*mx)/2*0.99; ry=(shore*cs_y)/2*1.02
    r=1+0.035*math.sin(3*t+0.5)+0.025*math.sin(7*t+1.3)
    ct,st_=math.cos(t),math.sin(t); e=0.6
    x=cw/2+rx*1.06*r*math.copysign(abs(ct)**e,ct); y=my+ry+ry*1.08*r*math.copysign(abs(st_)**e,st_)
    x=min(max(x,mx-6*S),cw-mx+6*S); y=max(y,my-8*S)
    pts.append((x,min(y,my+shore*cs_y-6*S)))
d.polygon(pts,fill=(170,190,192))
# depth contours (isobaths) inside the lake
for k,sc in enumerate((0.78,0.56,0.34)):
    q=[(cw/2+(x-cw/2)*sc,(my+shore*cs_y/2)+(y-(my+shore*cs_y/2))*sc*0.95-6*S*k) for x,y in pts]
    d.line(q+[q[0]],fill=(118,140,146),width=2*S)
    d.polygon(q,fill=tuple(int(v) for v in np.array([170,190,192])-14*(k+1)))
for k,sc in enumerate((0.78,0.56,0.34)):
    q=[(cw/2+(x-cw/2)*sc,(my+shore*cs_y/2)+(y-(my+shore*cs_y/2))*sc*0.95-6*S*k) for x,y in pts]
    d.line(q+[q[0]],fill=(100,124,132),width=2*S)
d.line(pts+[pts[0]],fill=(70,80,78),width=3*S)
# shore / land strip with hatching
y0=my+shore*cs_y-6*S
d.rectangle((mx-10*S,y0,cw-mx+10*S,ch-my+6*S),fill=(196,176,132))
for x in range(int(mx-10*S),int(cw-mx+10*S),9*S): d.line((x,y0+4*S,x+14*S,y0+20*S),fill=(150,128,90),width=S)
d.line((mx-10*S,y0,cw-mx+10*S,y0),fill=(70,60,46),width=3*S)
# grid (faint dotted)
for c in range(gx+1):
    x=mx+c*cs_x
    for y in range(int(my),int(ch-my),10*S): d.line((x,y,x,y+4*S),fill=(120,110,95),width=S)
for r in range(gy+1):
    y=my+r*cs_y
    for x in range(int(mx),int(cw-mx),10*S): d.line((x,y,x+4*S,y),fill=(120,110,95),width=S)
# soundings dots (unlabelled)
for k in V.get('depths',{}):
    c,r=map(int,k.split(',')); x,y=C(c,r); d.ellipse((x-4*S,y-4*S,x+4*S,y+4*S),fill=(60,70,74))
# jetty
j=V['jetty']; (c0,r0),(c1,r1)=j[0],j[-1]
xa,ya=C(c0,r0); xb,yb=C(c1,r1)
d.rectangle((xa-12*S,yb-cs_y*0.35,xa+12*S,ya-cs_y*0.2),fill=(122,92,60),outline=(60,44,30),width=2*S)
for y in np.arange(yb-cs_y*0.35,ya-cs_y*0.2,7*S): d.line((xa-12*S,y,xa+12*S,y),fill=(80,60,40),width=S)
# islet
ix,iy=C(*V['islet'])
isl=[(ix+cs_x*0.32*(1+0.18*math.sin(5*t))*math.cos(t),iy+cs_y*0.26*(1+0.18*math.sin(5*t+1))*math.sin(t)) for t in np.linspace(0,2*math.pi,40,endpoint=False)]
d.polygon(isl,fill=(150,146,98),outline=(70,66,44)); d.line(isl+[isl[0]],fill=(70,66,44),width=2*S)
for k in range(5):
    tx,ty=ix+rng.uniform(-0.15,0.15)*cs_x,iy+rng.uniform(-0.1,0.1)*cs_y; d.ellipse((tx-5*S,ty-5*S,tx+5*S,ty+5*S),fill=(84,96,60))
# piles with numbers
f=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf',30*S)
for n,(c,r) in V['piles'].items():
    x,y=C(c,r); d.ellipse((x-9*S,y-9*S,x+9*S,y+9*S),fill=(46,40,34)); d.ellipse((x-4*S,y-4*S,x+4*S,y+4*S),fill=(120,100,70))
    d.text((x+12*S,y-32*S),str(n),font=f,fill=(40,34,28))
# owl sign pile
sx,sy=C(*V['sign_pile']['at'])
d.ellipse((sx-9*S,sy-9*S,sx+9*S,sy+9*S),fill=(46,40,34))
ox,oy=sx-34*S,sy+4*S
d.ellipse((ox-16*S,oy-16*S,ox+16*S,oy+16*S),outline=(40,34,28),width=3*S)
d.polygon([(ox-12*S,oy-10*S),(ox-8*S,oy-24*S),(ox-3*S,oy-12*S)],fill=(40,34,28)); d.polygon([(ox+12*S,oy-10*S),(ox+8*S,oy-24*S),(ox+3*S,oy-12*S)],fill=(40,34,28))
for e in (-6,6): d.ellipse((ox+e*S-5*S,oy-5*S,ox+e*S+5*S,oy+5*S),outline=(40,34,28),width=2*S); d.ellipse((ox+e*S-1.5*S,oy-1.5*S,ox+e*S+1.5*S,oy+1.5*S),fill=(40,34,28))
d.polygon([(ox-2*S,oy+4*S),(ox+2*S,oy+4*S),(ox,oy+9*S)],fill=(40,34,28))
# a compass arrow in the land strip corner (no letters)
ax,ay=cw-mx-30*S,ch-my-30*S; d.polygon([(ax,ay-26*S),(ax-8*S,ay+6*S),(ax,ay),(ax+8*S,ay+6*S)],fill=(50,44,36))
im=im.resize((CW,CH),Image.LANCZOS)
a=np.asarray(im,np.float32)
a=a*(1+0.05*nd.gaussian_filter(rng.normal(0,1,(CH,CW)),3))[...,None]   # paper mottling
Image.fromarray(np.clip(a,0,255).astype(np.uint8)).save('r3/chart.png')
