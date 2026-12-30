import sys, io, subprocess, yaml, numpy as np
from pathlib import Path
from PIL import Image, ImageDraw
S=Path('/tmp/claude-0/s/765200107827/scratchpad'); G=S/'wt12/game'; sys.path.insert(0,str(G/'tools'))
import figure_check as fc, pano_geom as pg
SP={s['image']:s for s in yaml.safe_load((G/'data/world/people_sprites.yaml').read_text())['sprites']}; VP=pg.viewpoints()
rev=sys.argv[1]; out=sys.argv[2]; names=sys.argv[3:]
cells=[]
for n in names:
    s=SP[n]; P=pg.load_pano(G/'assets/pano'/f"{VP[s['vp']]}.jpg",fc.PANO_W); x0,y0,w,h=fc.place(s,P.shape[1])
    pad=int(0.5*max(w,h)); cols=np.arange(x0-pad,x0+w+pad)%P.shape[1]; ys=np.clip(np.arange(y0-pad//2,y0+h+pad//2),0,P.shape[0]-1)
    pair=[]
    for src in ('old','new'):
        if src=='old': im=Image.open(io.BytesIO(subprocess.check_output(['git','-C',str(G.parent),'show',f'{rev}:game/assets/people/{n}.png'])))
        else: im=Image.open(G/'assets/people'/f'{n}.png')
        sp=np.asarray(im.convert('RGBA').resize((w,h),Image.LANCZOS),np.float32); a=sp[...,3:]/255
        c=P[ys][:,cols].copy(); sub=c[pad//2:pad//2+h,pad:pad+w]; c[pad//2:pad//2+h,pad:pad+w]=sp[...,:3]*a+sub*(1-a)
        I=Image.fromarray(np.clip(c,0,255).astype(np.uint8)); I.thumbnail((260,300)); pair.append(I)
    cell=Image.new('RGB',(530,320),(30,30,30)); cell.paste(pair[0],(0,0)); cell.paste(pair[1],(270,0))
    ImageDraw.Draw(cell).text((4,304),n+'   (before | after)',fill=(255,255,0)); cells.append(cell)
cols=3; W=Image.new('RGB',(cols*530,((len(cells)+cols-1)//cols)*320),(20,20,20))
for i,c in enumerate(cells): W.paste(c,((i%cols)*530,(i//cols)*320))
W.save(out,quality=88)
