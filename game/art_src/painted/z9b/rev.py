import sys
from PIL import Image
rows=[]
for n in sys.argv[2:]:
    nm,tag=n.rsplit(':',1)
    a=Image.open(f'../wt8/game/assets/cu/{nm}.jpg').convert('RGB').resize((800,360)); b=Image.open(f'out/{nm}_{tag}/fit.png').convert('RGB').resize((800,360))
    r=Image.new('RGB',(1610,360)); r.paste(a,(0,0)); r.paste(b,(810,0)); rows.append(r)
o=Image.new('RGB',(1610,370*len(rows))); [o.paste(r,(0,i*370)) for i,r in enumerate(rows)]; o.save(sys.argv[1],quality=85)
