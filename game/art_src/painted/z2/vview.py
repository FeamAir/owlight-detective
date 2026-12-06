import sys, numpy as np
sys.path.insert(0, "/home/user/owlight-detective/game/art_src/painted/r10"); import vlib
from PIL import Image, ImageDraw
pano = np.asarray(Image.open(sys.argv[1]).convert("RGB"), np.float32)
out=sys.argv[2]; specs=sys.argv[3:]
ims=[]
for s in specs:
    y,p,f=map(float,s.split(','))
    v=Image.fromarray(np.clip(vlib.view(pano,y,p,f,1024,1024),0,255).astype(np.uint8))
    if len(specs)==1: v.save(out); sys.exit()
    t=v.resize((512,512));ImageDraw.Draw(t).text((4,4),s,fill=(255,255,0));ims.append(t)
W=Image.new('RGB',(512*min(4,len(ims)),512*((len(ims)+3)//4)))
for i,t in enumerate(ims):W.paste(t,((i%4)*512,(i//4)*512))
W.save(out,quality=85)
