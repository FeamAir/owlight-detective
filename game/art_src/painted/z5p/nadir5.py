# nadir.py IN OUT ANGLE_DEG RADIUS_PX [cap_deg=72] : heal the nadir star in a top-down view by interpolating along a direction
import sys,numpy as np;from PIL import Image;from scipy import ndimage as nd
from scipy.ndimage import map_coordinates as mc
A=np.asarray(Image.open(sys.argv[1]).convert('RGB'),np.float32);H,W=A.shape[:2]
ang=np.radians(float(sys.argv[3]));R=float(sys.argv[4]);cap=float(sys.argv[5]) if len(sys.argv)>5 else 72
N=1024;f=N/2/np.tan(np.radians(90-cap+8))
j,i=np.mgrid[0:N,0:N];u=(i-N/2+0.5)/f;v=(j-N/2+0.5)/f
# dir: x=u,z=v,y=-1
yaw=np.arctan2(u,v);pit=np.arctan2(-1,np.hypot(u,v))
ex=((yaw/(2*np.pi))+0.5)*W-0.5;ey=(0.5-pit/np.pi)*H-0.5
D=np.stack([mc(A[...,c],[ey,ex],order=1,mode='wrap') for c in range(3)],-1)
Image.fromarray(np.clip(D,0,255).astype(np.uint8)).save('nadir_before.jpg')
# heal: for each pixel inside disc, interpolate along direction ang between the disc boundary points
dx,dy=np.sin(ang),np.cos(ang)
cx=cy=N/2
X=i-cx;Y=j-cy
t=X*dx+Y*dy; s=-X*dy+Y*dx   # t along dir, s across
inside=X**2+Y**2<R**2
h=np.sqrt(np.maximum(R**2-s**2,0))+3
p1x=cx+(-h)*dx-s*dy;p1y=cy+(-h)*dy+s*dx
p2x=cx+h*dx-s*dy;p2y=cy+h*dy+s*dx
w=np.clip((t+h)/(2*h),0,1)
Dlo=np.stack([nd.gaussian_filter(D[...,c],5) for c in range(3)],-1)
S1=np.stack([mc(Dlo[...,c],[p1y,p1x],order=1) for c in range(3)],-1);S2=np.stack([mc(Dlo[...,c],[p2y,p2x],order=1) for c in range(3)],-1)
F=S1*(1-w[...,None])+S2*w[...,None]
Fs=np.stack([nd.gaussian_filter(F[...,c],(0,1.5)) for c in range(3)],-1)  # smooth across-direction streaks? keep along
Fs=np.stack([nd.gaussian_filter(F[...,c],(5,1.3)) for c in range(3)],-1)
Dl=D.mean(-1);hp=Dl/np.maximum(nd.gaussian_filter(Dl,3),1)
ringm=(X**2+Y**2>(R+10)**2)&(X**2+Y**2<(R+60)**2)
pm=ringm&(D[...,0]>D[...,1]+5);sd=np.median(np.abs(hp[pm]-np.median(hp[pm])))*1.4;sd*=float(__import__('os').environ.get('SDK','1'));print('sd',sd)
nz=nd.gaussian_filter(np.random.default_rng(1).normal(0,1,(N,N)),1.0);nz=nz/nz.std()*sd
F=Fs*(1+nz*(Fs[...,0]>Fs[...,1]+5))[...,None]
n=0
m=nd.gaussian_filter(inside.astype(np.float32),4)[...,None]
D2=D*(1-m)+(F+n)*m
Image.fromarray(np.clip(D2,0,255).astype(np.uint8)).save('nadir_after.jpg')
# back to equirect for rows with pitch<-cap+?; blend
r0=int((0.5+(cap)/180)*H)
yy,xx=np.mgrid[r0:H,0:W];py=(0.5-(yy+0.5)/H)*np.pi;yw=((xx+0.5)/W-0.5)*2*np.pi
rr=1/np.tan(-py);uu=rr*np.sin(yw);vv=rr*np.cos(yw)
ii=uu*f+N/2-0.5;jj=vv*f+N/2-0.5
Bk=np.stack([mc(D2[...,c],[jj,ii],order=1) for c in range(3)],-1)
Mk=mc(m[...,0],[jj,ii],order=1)[...,None]
O=A.copy();O[r0:]=A[r0:]*(1-Mk)+Bk*Mk
Image.fromarray(np.clip(O,0,255).astype(np.uint8)).save(sys.argv[2])
