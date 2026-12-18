# Ida's summary-table notebook on the desk close-up: clear the painted handwriting, draw the empty grid (same as cu_ida_table),
# and the filled state (pale slips in the cells) for the ida_table_filled layer at cu_ida_desk.
import numpy as np, cv2
import sys
a=cv2.imread(sys.argv[1] if len(sys.argv)>1 else 'w/desk_base_r2.png').astype(np.float32)
L,T,R,B=map(np.array,[(762,364),(877,314),(996,366),(816,459)])
TL,TR,BR,BL=L,T,R,B
P=lambda u,v:(1-v)*((1-u)*TL+u*TR)+v*((1-u)*BL+u*BR)
H,W=a.shape[:2]
quad=np.zeros((H,W),np.uint8); cv2.fillConvexPoly(quad,np.array([L,T,R,B],np.int32),255)
quad=cv2.erode(quad,np.ones((3,3),np.uint8))
cup=np.zeros((H,W),np.uint8); cv2.ellipse(cup,(896,436),(33,40),0,0,360,255,-1); cv2.rectangle(cup,(866,396),(926,476),255,-1)
cv2.ellipse(cup,(940,430),(20,22),0,0,360,255,-1)
paper=(quad>0)&(cup==0)&(a.min(2)>95)
paper=cv2.morphologyEx(paper.astype(np.uint8),cv2.MORPH_CLOSE,np.ones((5,5),np.uint8))>0
paper&=(cup==0)&(quad>0)
cl=cv2.dilate(a,np.ones((7,7),np.uint8)); cl=cv2.GaussianBlur(cl,(0,0),4)
# illumination only (no ink): weighted blur over paper pixels
w=paper.astype(np.float32); num=cv2.GaussianBlur(cl*w[...,None],(0,0),10); den=cv2.GaussianBlur(w,(0,0),10)[...,None]+1e-4
tone=num/den*0.97*np.array([0.9,0.96,1.0],np.float32)
empty=a.copy(); empty[paper]=tone[paper]
def grid(img,filled):
    S=4; ov=np.zeros((H*S,W*S),np.uint8); sl=np.zeros((H*S,W*S),np.uint8)
    def Ln(p,q,t): cv2.line(ov,tuple((p*S).astype(int)),tuple((q*S).astype(int)),255,t,cv2.LINE_AA)
    rows=[0.06+k*0.083 for k in range(1,11)]; cols=[0.04,0.2,0.46,0.72,0.97]
    for v in rows: Ln(P(0.04,v),P(0.97,v),3)
    for u in cols[1:4]: Ln(P(u,0.14),P(u,0.94),3)
    if filled:
        for i in range(1,len(rows)):
            for j in range(1,4):
                v0,v1=rows[i-1]+0.012,rows[i]-0.012; u0,u1=cols[j]+0.02,cols[j+1]-0.03
                pts=np.array([P(u0,v0),P(u1,v0),P(u1,v1),P(u0,v1)])*S
                cv2.fillConvexPoly(sl,pts.astype(np.int32),255,cv2.LINE_AA)
    ov=cv2.resize(ov,(W,H),interpolation=cv2.INTER_AREA).astype(np.float32)/255
    sl=cv2.resize(sl,(W,H),interpolation=cv2.INTER_AREA).astype(np.float32)/255
    m=paper.astype(np.float32)
    o=img.copy()
    if filled:
        s=(sl*m)[...,None]; slip=tone*np.array([0.80,0.93,1.0],np.float32)   # BGR: pale yellow slips
        sh=cv2.GaussianBlur(sl,(0,0),1.2)[...,None]*m[...,None]
        o=o*(1-0.18*np.roll(sh,(2,2),(0,1)))       # faint shadow of the slips
        o=o*(1-s)+slip*s
    al=(ov*0.38*m)[...,None]; o=o*(1-al)+np.array([120,120,125],np.float32)*al
    return o
e=grid(empty,False); f=grid(empty,True)
# r2: the folder with the letter pocket lies over the notebook's far corner, in both states (the layer stays under it)
if len(sys.argv)>2:
    tbl=cv2.imread('w/cu_ida_table_fin.png').astype(np.float32)
    srcq=np.float32([(1185,5),(1595,5),(1595,415),(1185,415)])
    LT_=np.float32([115,-50]); LB_=np.float32([54,95]); A=np.float32([float(v) for v in sys.argv[2].split(',')])
    dst=np.float32([A+0.75*LB_,A,A+0.85*LT_,A+0.85*LT_+0.75*LB_])
    fw=cv2.warpPerspective(tbl,cv2.getPerspectiveTransform(srcq,dst),(W,H),flags=cv2.INTER_AREA)*0.78
    fm=np.zeros((H,W),np.float32); cv2.fillConvexPoly(fm,dst.astype(np.int32),1.0); fm=cv2.GaussianBlur(fm,(0,0),0.8)[...,None]
    sh=cv2.GaussianBlur(cv2.warpAffine(fm[...,0],np.float32([[1,0,3],[0,1,4]]),(W,H)),(0,0),3)[...,None]
    e=e*(1-0.45*sh); e=e*(1-fm)+fw*fm; f=f*(1-0.45*sh); f=f*(1-fm)+fw*fm
    print('folder quad',dst.round(1).tolist())
cv2.imwrite('w/cu_ida_desk_fin.png',np.clip(e,0,255).astype(np.uint8))
x0,y0,w0,h0=739,293,257,165
d=np.abs(f-e).max(2)[y0:y0+h0,x0:x0+w0]
al=np.clip(cv2.GaussianBlur(cv2.dilate((d>3).astype(np.uint8)*255,np.ones((5,5),np.uint8)).astype(np.float32),(0,0),1.5),0,255)
rgba=np.dstack([np.clip(f[y0:y0+h0,x0:x0+w0],0,255),al]).astype(np.uint8)
cv2.imwrite('ptch/ida_table_filled_at_cu_ida_desk.png',rgba)
cv2.imwrite('w/cu_ida_desk_filled_preview.png',np.clip(f,0,255).astype(np.uint8))
