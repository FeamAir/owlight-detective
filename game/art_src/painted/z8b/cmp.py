import sys
from PIL import Image
name=sys.argv[1]; a=Image.open(f'w/pv_{name}.png').convert('RGBA'); b=Image.open(f'../wt8/game/assets/patches/{name}.png').convert('RGBA')
w,h=a.size; o=Image.new('RGBA',(w*3,h),(0,0,0,255)); o.paste(a,(0,0)); c=a.copy(); c.alpha_composite(b); o.paste(b,(w,0)); o.paste(c,(2*w,0))
s=min(1.0,900/h); o.convert('RGB').resize((int(w*3*s),int(h*s))).save(f'w/cmp_{name}.jpg')
