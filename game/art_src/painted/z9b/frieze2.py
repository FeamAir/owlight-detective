# cu_nurs_frieze: the Kontext answer m2 (on the procedural rose) scaled back so its disc matches the procedural one
# (centre 800,359, R_OUT 303), borders by reflection, the eight dots re-coloured exactly (signs.yaml) keeping m2 shading.
import numpy as np, cv2, math
H,W=720,1600; cx,cy,R=800,359,303
k=cv2.imread('out/cu_nurs_frieze_m2/fit.png')[...,::-1].astype(np.float32)
kx,ky,kr=800.0,352.0,315.0   # measured on the answer: disc centre, outer rim (dot ring 262 -> 252)
s=R/kr; M=np.float32([[s,0,cx-kx*s],[0,s,cy-ky*s]])
o=cv2.warpAffine(k,M,(W,H),flags=cv2.INTER_CUBIC,borderMode=cv2.BORDER_REFLECT)
yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
cols=['#F4F1E8','#D9B740','#8C8C8C','#3F5FA8','#4E8A4A','#A83A32','#7A4C9E','#6FB2D6']
for i,hx in enumerate(cols):
    col=np.array([int(hx[j:j+2],16) for j in (1,3,5)],np.float32)
    t=math.radians(-90+45*i); px,py=cx+252*math.cos(t),cy+252*math.sin(t)
    dd=np.sqrt((xx-px)**2+(yy-py)**2); a=np.clip(20.5-dd+0.5,0,1)
    L=o.mean(2); ins=dd<15; ref=np.median(L[ins])
    sh=np.clip(L/max(ref,1),0.75,1.2)
    o=o*(1-a[...,None])+(col*sh[...,None]*0.93)*a[...,None]
    e=np.exp(-((dd-21)/1.3)**2); o=o*(1-0.25*e[...,None])
cv2.imwrite('final/cu_nurs_frieze2.png',np.clip(o,0,255).astype(np.uint8)[...,::-1])
