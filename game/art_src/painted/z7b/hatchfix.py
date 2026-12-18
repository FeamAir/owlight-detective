import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as nd
old=np.asarray(Image.open('r3/hatch_old_VP-GAL-1.png'),np.float32)
base=np.asarray(Image.open('w/pv_hatch_open_at_VP-GAL-1.png').convert('RGB'),np.float32)
H,W=old.shape[:2]
new=np.zeros_like(old)
Y0=400
diff=np.abs(old[...,:3]-base).mean(-1)
mm=np.asarray(Image.open('/tmp/claude-0/z7/kit/hatch_open_at_VP-GAL-1/mask_meshes.png').convert('L').resize((W,H)),np.float32)/255
mm[:345]=0
lm=nd.gaussian_filter(mm,0.6)
old_l=old.copy(); old_l[...,3]=np.minimum(old[...,3],lm*255)
new[Y0:]=old_l[Y0:]
# extend the ladder upward: rows [Y0+12, Y0+12+n) moved up, shifted right a little (rails lean towards the wall)
top=196; n=Y0-top
L=lambda y:78.5-0.0875*(y-700); R=lambda y:214.5-0.0225*(y-700); D=Y0-top+2
xs=np.arange(W,dtype=np.float32)
for y in range(top,Y0):
    ys=y+D; sl,sr=L(y)-L(ys),R(y)-R(ys)
    t=np.clip((xs-L(y))/(R(y)-L(y)),-0.5,1.5); sh=sl+(sr-sl)*t
    xsrc=xs-sh; x0=np.clip(np.floor(xsrc).astype(int),0,W-2); f=(xsrc-x0)[:,None]
    row=old_l[ys,x0]*(1-f)+old_l[ys,x0+1]*f
    row[(xsrc<0)|(xsrc>W-1)]=0
    new[y]=row
# inside the opening the ladder darkens
for y in range(top,230):
    k=np.clip((230-y)/34,0,1); new[y,:,:3]*=1-0.55*k
# opening: inset quad of the closed lid
quad=[(94,149),(257,145),(259,209),(120,212)]
m=Image.new('L',(W,H)); ImageDraw.Draw(m).polygon(quad,fill=255); mo=np.asarray(m.filter(ImageFilter.GaussianBlur(0.8)),np.float32)/255
yy,xx=np.mgrid[0:H,0:W]
dark=np.zeros((H,W,3),np.float32)+np.array([16,11,8])
dark+= (np.clip((212-yy)/70,0,1)*10)[...,None]          # far edge a touch lighter
rf=Image.new('L',(W,H)); d=ImageDraw.Draw(rf)
for x0,x1 in ((70,190),(150,280)):                       # two rafters seen inside
    d.line((x0,150,x1,212),fill=255,width=11)
rfm=np.asarray(rf.filter(ImageFilter.GaussianBlur(1.5)),np.float32)/255
dark=dark*(1-rfm[...,None])+np.array([52,37,25])*rfm[...,None]*(0.6+0.4*np.clip((212-yy)/70,0,1))[...,None]
dark+=np.random.default_rng(2).normal(0,2,(H,W,1))
# opening + the ladder in front of it
op_alpha=mo
lad_a=new[...,3]/255
rgb=base*(1-op_alpha[...,None])+dark*op_alpha[...,None]
rgb=rgb*(1-lad_a[...,None])+new[...,:3]*lad_a[...,None]
# soft shadow of the ladder on the wall below the ceiling
sh=nd.gaussian_filter(np.roll(lad_a,(6,10),(0,1)),6); sh[:216]=0
rgb=rgb*(1-0.35*sh*(1-lad_a))[...,None]
alpha=np.clip(np.maximum.reduce([op_alpha,lad_a,sh*0.9]),0,1)
rgb[Y0:]=np.where((old[Y0:,:,3:]>0),rgb[Y0:],rgb[Y0:])
out=np.dstack([np.clip(rgb,0,255),alpha*255]).astype(np.uint8)
Image.fromarray(out,'RGBA').save('r3/hatch_new_VP-GAL-1.png')
c=base.copy(); a=alpha[...,None]; c=c*(1-a)+rgb*a
o=np.concatenate([base[:700],np.zeros((700,8,3)),c[:700]],1)
Image.fromarray(o.astype(np.uint8)).resize((o.shape[1]*2//2*1,700)).save('r3/hatch_new_cmp.jpg')
