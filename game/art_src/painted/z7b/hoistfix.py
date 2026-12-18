# input: the picture as of commit 5c759d2 (zone 7 r2); run once over it, output in r3/ (QA r1 fixes, 18.12)
# notches on the hoist weights (spec 6.2, hard set: 6, 9, 11, 12, 13 + cast-iron weight without notches), groups of five
import numpy as np
from PIL import Image, ImageDraw
a=Image.open('../wt6/game/assets/cu/cu_shed_hoist.jpg').convert('RGB'); W,H=a.size
S=4
dark=Image.new('L',(W*S,H*S)); lite=Image.new('L',(W*S,H*S))
dd,dl=ImageDraw.Draw(dark),ImageDraw.Draw(lite)
weights=[(384,426,6),(446,490,None),(511,552,9),(576,617,11),(642,684,12),(706,747,13)]
def stroke(x0,y0,x1,y1):
    dd.line((x0*S,y0*S,x1*S,y1*S),fill=255,width=int(1.6*S)); dl.line(((x0+0.9)*S,(y0+0.6)*S,(x1+0.9)*S,(y1+0.6)*S),fill=255,width=int(0.9*S))
for x0,x1,n in weights:
    if not n: continue
    cx=(x0+x1)/2; rows=[min(n,10)] + ([n-10] if n>10 else [])
    ytops=[492,506] if len(rows)>1 else [496]
    for r,yt in zip(rows,ytops):
        groups=[5]*(r//5)+([r%5] if r%5 else [])
        widths=[ (min(g,4)-1)*3.2+3 for g in groups]; tot=sum(widths)+3.5*(len(groups)-1)
        x=cx-tot/2
        for g,w in zip(groups,widths):
            for k in range(min(g,4)): stroke(x+k*3.2,yt,x+k*3.2,yt+10)
            if g==5: stroke(x-1.5,yt+9,x+w+0.5,yt+1)
            x+=w+3.5
dk=np.asarray(dark.resize((W,H),Image.LANCZOS),np.float32)/255; lt=np.asarray(lite.resize((W,H),Image.LANCZOS),np.float32)/255
arr=np.asarray(a,np.float32)
arr=arr*(1-0.75*dk[...,None])
arr=arr+(lt*(1-dk))[...,None]*np.array([60,58,54])
Image.fromarray(np.clip(arr,0,255).astype(np.uint8)).save('r3/hoist_new.png')
Image.fromarray(np.clip(arr,0,255).astype(np.uint8)).crop((370,460,760,530)).resize((1560,280)).save('r3/hoist_new_z.jpg')
