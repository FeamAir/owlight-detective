import sys,yaml
from PIL import Image,ImageDraw
Z=yaml.safe_load(open('/home/user/owlight-detective/game/data/world/cu_zones.yaml'))
out=[]
for a in sys.argv[2:]:
    name,path=a.split('=')
    im=Image.open(path).convert('RGB').resize((1600,720));d=ImageDraw.Draw(im)
    for k,z in Z[name]['zones'].items():
        r=(z['x']*1600,z['y']*720,(z['x']+z['w'])*1600,(z['y']+z['h'])*720)
        d.rectangle(r,outline=(0,255,0),width=3);d.text((r[0]+4,r[1]+4),k,fill=(0,255,0))
    out.append(im.resize((800,360)))
W=Image.new('RGB',(1600,360*((len(out)+1)//2)))
for i,o in enumerate(out):W.paste(o,((i%2)*800,(i//2)*360))
W.save(sys.argv[1],quality=85)
