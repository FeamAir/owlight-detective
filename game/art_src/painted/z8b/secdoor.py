# secdoor.py: the adjoining door left ajar (a crack of the secretary's lamplight at the latch edge, light on the floor and the
# jamb); the leaf, its keyhole and the plate stay where they are (secret_plate_in_door is shown with it, same gate)
import numpy as np, cv2
from PIL import Image
rng=np.random.default_rng(11)
cfg={'secdoor_open_at_VP-STUDY-1':dict(c0=412,c1=428,top=205,bot=1121,jamb=457,floor=1121,occ=None),
     'secdoor_open_at_VP-STUDY-2':dict(c0=376,c1=394,top=160,bot=951,jamb=418,floor=951,occ=(70,600,330,1094))}
for n,c in cfg.items():
    a=np.asarray(Image.open(f'w/pv_{n}.png').convert('RGB')).astype(np.float32); H,W=a.shape[:2]
    o=a.copy(); m=np.zeros((H,W),np.float32)
    yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
    c0,c1,top,bot=c['c0'],c['c1'],c['top'],c['bot']
    # the leaf's edge (its thickness) in shadow, then the crack of light
    ed=(xx>=c0-5)&(xx<c0)&(yy>=top)&(yy<bot)
    o[ed]=o[ed]*0.45
    cr=(xx>=c0)&(xx<c1)&(yy>=top+3)&(yy<bot)
    t=(yy-top)/(bot-top)
    light=np.array([255,206,128])*(0.62+0.38*np.exp(-((t-0.45)/0.35)**2))[...,None]
    light=light*(0.92+0.08*np.clip((xx-c0)/(c1-c0),0,1))[...,None]
    light=light+np.array([-12,6,-14])*np.clip(1-abs(t-0.30)/0.12,0,1)[...,None]  # the green lamp's tint, high up
    o[cr]=light[cr]
    m[ed|cr]=1
    # bloom: the light spills over both edges of the crack
    bl=np.exp(-(np.minimum(abs(xx-c0),abs(xx-c1))/7.0)**2)*((yy>top)&(yy<bot))*(~cr)
    o=o+bl[...,None]*np.array([90,62,30])
    m=np.maximum(m,np.clip(bl*2,0,1))
    # glow on the jamb and the wall next to the crack
    g=np.exp(-((xx-c1)/26.0)**2)*np.clip((yy-top)/(bot-top),0,1)**0.3*((yy>top)&(yy<bot)&(xx>=c1))
    o=o+g[...,None]*np.array([70,52,28])
    # the wedge of light on the floor, fanning out from the crack's foot
    fl=(yy>=c['floor'])
    dx=xx-(c0+c1)/2; dy=yy-c['floor']
    wedge=np.exp(-(dx/(10+dy*0.9))**2)*np.exp(-dy/170.0)*fl
    o=o+wedge[...,None]*np.array([150,112,62])
    m=np.maximum(m,np.clip(np.maximum(g,wedge)*3,0,1))
    if c['occ']:                                     # the owl in front stays the painting
        x0,y0,x1,y1=c['occ']; m[y0:y1,x0:x1]=0
    m=cv2.GaussianBlur(m,(0,0),0.8)
    o=o+rng.normal(0,1.2,o.shape[:2])[...,None]*m[...,None]
    Image.fromarray(np.dstack([np.clip(o,0,255).astype(np.uint8),(np.clip(m,0,1)*255).astype(np.uint8)]),'RGBA').save(f'lay/{n}.png',optimize=True)
    comp=Image.fromarray(a.astype(np.uint8)).convert('RGBA'); comp.alpha_composite(Image.open(f'lay/{n}.png'))
    comp.convert('RGB').save(f'w/chk_{n}.jpg')
