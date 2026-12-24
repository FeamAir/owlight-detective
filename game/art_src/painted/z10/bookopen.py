# bookopen.py: cu_study_bookcase_open on the blockout (both Kontext answers, rows 34 and 42, changed the view): each
# surface keeps its outline and light. Colours sampled from the painted study (pan_study_n1_day, the bookcase at yaw
# 227): olive-ochre plaster above a dark wood wainscot with a rail, honey parquet, the red rug's corner; beyond the
# opening the passage (rough lime plaster, old boards with dust); the bookcase's back (plain boards) and its mahogany
# side edge.
import numpy as np, cv2
B=cv2.imread('blk/cu_study_bookcase_open.jpg').astype(np.float32); H,W=720,1600; rng=np.random.default_rng(14)
yy,xx=np.mgrid[0:H,0:W].astype(np.float32); L=B.mean(2)
def nz(sx,sy=None): n=cv2.GaussianBlur(rng.normal(0,1,(H,W)).astype(np.float32),(0,0),sigmaX=sx,sigmaY=sy or sx); return n/(np.abs(n).max()+1e-6)
def poly(p): m=np.zeros((H,W),np.float32); cv2.fillPoly(m,[np.int32(p)],1,cv2.LINE_AA); return m
pas_wall=poly([(615,0),(858,0),(852,372),(655,400),(640,395)])
pas_floor=poly([(645,400),(852,372),(852,660),(800,650),(650,410)])
back=poly([(862,0),(1290,0),(1160,720),(885,720),(850,660),(852,372)])
side=poly([(1290,0),(1548,0),(1350,720),(1160,720)])
rug=poly([(300,720),(470,560),(500,560),(500,720)])
rug=rug*(B[...,2]-B[...,0]>25)
floor=poly([(290,720),(645,405),(655,410),(850,655),(885,720)])*(1-rug)*(1-pas_floor)
left=np.clip(1-pas_wall-pas_floor-back-side-rug-floor,0,1)
def lit(m): return np.clip(L/np.maximum(np.median(L[m>0.5]),1),0.3,2.5)[...,None]
o=np.zeros((H,W,3),np.float32)
# the study wall seen at a slant: horizontal lines run to a vanishing point (815, 250) found from the floor line
VPX,VPY=815.0,250.0
def wline(x0,y0): return y0+(VPY-y0)*(xx-x0)/(VPX-x0)
wtop=wline(300,456); wrail=wline(300,440)
plaster=np.array([74,130,148],np.float32)*(1+0.06*nz(2)[...,None]+0.05*nz(30)[...,None])
wain=np.array([20,38,72],np.float32)*(1+0.18*nz(0.8,10)[...,None])
wain=wain*(1-0.35*(((xx-20)%95)<3))[...,None]                                                 # wainscot boards
rail=np.array([40,70,118],np.float32)
wall=np.where((yy<wrail)[...,None],plaster,np.where((yy<wtop)[...,None],rail,wain))
wl=np.clip(L/np.maximum(np.median(L[left>0.5]),1),0.5,1.8)[...,None]
o+=wall*wl*left[...,None]
oak=np.array([22,46,90],np.float32)*(1+0.18*nz(10,0.8)[...,None]+0.06*nz(1)[...,None])
pl=np.array([120,150,175],np.float32)*(1+0.10*nz(1.5)[...,None]+0.10*nz(14)[...,None])
o+=pl*lit(pas_wall)*0.75*pas_wall[...,None]
fl=np.array([40,52,64],np.float32)*(1+0.2*nz(0.8,12)[...,None])*(1-0.35*(((xx*0.3+yy)%46)<2))[...,None]
o+=fl*lit(pas_floor)*pas_floor[...,None]
bk=np.array([58,84,112],np.float32)*(1+0.25*nz(0.7,16)[...,None]+0.06*nz(1)[...,None])
bk=bk*(1-0.55*(((xx-862+0.15*yy)%92)<3))[...,None]                                            # the back's board joints
o+=bk*lit(back)*0.7*back[...,None]
sd=oak*1.0*(1+0.1*nz(12,0.8)[...,None]); o+=sd*lit(side)*side[...,None]
pq=np.array([32,80,132],np.float32)*(1+0.18*nz(0.8,6)[...,None])*(1-0.3*((((xx+yy)%40)<2)|(((xx-yy)%80)<2)))[...,None]   # herringbone hint
o+=pq*lit(floor)*floor[...,None]
rg=np.array([28,37,95],np.float32)*(1+0.2*nz(0.8)[...,None]); o+=rg*lit(rug)*rug[...,None]
o=o+rng.normal(0,2.0,(H,W))[...,None]
cv2.imwrite('kc/study_bookcase_open_b.png',np.clip(o,0,255).astype(np.uint8))
