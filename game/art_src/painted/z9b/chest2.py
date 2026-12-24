# cu_nurs_chest: the Kontext answer m2 (on the chest mock) put back on the blockout's geometry piece by piece:
# back wall (scale), side wall (wall texture on the blockout's perspective plane), floor, lid (homography),
# front (scale), posts and rail (scale), lock plate (to the blockout's plate). -> final/cu_nurs_chest.png
import numpy as np, cv2
from tex import grain
H,W=720,1600
m=cv2.imread('out/cu_nurs_chest_m2/fit.png').astype(np.float32)
mk=cv2.imread('final/cu_nurs_chest_mock.png').astype(np.float32)
def aff(src,sx,sy,ox_s,oy_s,ox_d,oy_d):      # dst(x,y) = src(ox_s+(x-ox_d)/sx, oy_s+(y-oy_d)/sy)
    M=np.float32([[sx,0,ox_d-ox_s*sx],[0,sy,oy_d-oy_s*sy]])
    return cv2.warpAffine(src,M,(W,H),flags=cv2.INTER_CUBIC,borderMode=cv2.BORDER_REFLECT)
# lantern out of the m2 wall: one panel period (320 px) copied from the left
ip=np.zeros((H,W),np.uint8); cv2.rectangle(ip,(390,274),(1192,322),255,-1); cv2.rectangle(ip,(394,258),(458,330),255,-1); cv2.rectangle(ip,(1120,258),(1186,330),255,-1)
mw=cv2.inpaint(np.clip(m,0,255).astype(np.uint8),ip,9,cv2.INPAINT_TELEA).astype(np.float32)
prof2=m[250:330,20:90].mean(1); prof2=prof2/prof2[2]      # row 252 = index 2
mw[256:325,380:1200]=mw[252,380:1200][None]*prof2[6:75][:,None]
mw[0:325,1100:1600]=mw[0:325,780:1280].copy()          # the lantern and its glow out: one panel period to the left
# rows below 325 (the chest in m2): each column continued down with the vertical profile of the clean left strip
prof=m[300:470,20:90].mean(1); prof=prof/prof[20]       # profile relative to row 320
mw[325:470,240:1600]=mw[320,240:1600][None]*prof[25:170][:,None]
# back wall: m2 dado 65 / floor 440 -> blockout 34 / 383
s=(383-34)/(440-65)
back=aff(mw,s,s,800,65,800,34)
# floor: m2 rows 440..720 -> 383..720 (left floor of m2 is clean)
fl=aff(np.concatenate([m[:, :230]]*8,1)[:, :W],1.0,(720-383)/(720-440),0,440,0,383)
o=back.copy(); yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
o[yy>=383]=fl[yy>=383]
# side wall: a wall rectangle of m2 (x 470..1110, y 0..440: two panels, wallpaper strip at top) onto the
# blockout's side plane: corner x 1275, dado line through VP (800,-270)
src=np.float32([[470,65],[1110,65],[1110,440],[470,440]])
def side_y(x,y0): return -270+(y0+270)*(x-800)/475
dst=np.float32([[1275,34],[1700,side_y(1700,34)],[1700,side_y(1700,383)],[1275,383]])
Hs=cv2.getPerspectiveTransform(src,dst)
sw_full=cv2.warpPerspective(mw,Hs,(W,H),flags=cv2.INTER_CUBIC,borderMode=cv2.BORDER_REFLECT)
srcU=np.float32([[470,0],[1110,0],[1110,65],[470,65]]); dstU=np.float32([[1275,-60],[1700,side_y(1700,-60)],[1700,side_y(1700,34)],[1275,34]])
swu=cv2.warpPerspective(mw,cv2.getPerspectiveTransform(srcU,dstU),(W,H),flags=cv2.INTER_CUBIC,borderMode=cv2.BORDER_REFLECT)
top=yy<side_y(xx,34)
sw_full[top]=swu[top]
swm=(xx>1275)&(yy<side_y(xx,383))
o[swm]=sw_full[swm]*0.82
# corner shading
o*= (1-0.25*np.exp(-((xx-1275)/18)**2))[...,None]
# floor on the right below the side wall line stays floor
# --- chest: lid by homography, front by scale, posts and rail by scale
lidS=np.float32([[400,325],[1170,325],[1348,475],[232,475]]); lidD=np.float32([[436,284],[1166,284],[1340,545],[258,545]])
ipp=np.zeros((H,W),np.uint8); cv2.rectangle(ipp,(394,300),(456,400),255,-1); cv2.rectangle(ipp,(1120,300),(1186,400),255,-1)
ml=cv2.inpaint(np.clip(m,0,255).astype(np.uint8),ipp,7,cv2.INPAINT_TELEA).astype(np.float32)
lid=cv2.warpPerspective(ml,cv2.getPerspectiveTransform(lidS,lidD),(W,H),flags=cv2.INTER_CUBIC)
front=aff(m,1082/1116,0.75,232,475,258,545)
pr=aff(m,1.0,0.89,0,272,5,288)
cm=np.zeros((H,W),np.float32); cv2.fillPoly(cm,[np.int32(lidD)],1,cv2.LINE_AA)
fm=np.zeros((H,W),np.float32); cv2.fillPoly(fm,[np.int32([[256,545],[1342,545],[1335,580],[1300,580],[1245,720],[355,720],[300,580],[258,578]])],1,cv2.LINE_AA)
# legs of the blockout continue down; between them the body
pm=np.zeros((H,W),np.float32)
for x0,x1 in ((405,452),(1133,1182)): cv2.rectangle(pm,(x0+5,288),(x1+5,int(288+(392-272)*0.89)),1,-1)
cv2.rectangle(pm,(440,int(288+(284-272)*0.89)),(1140,int(288+(301-272)*0.89)),1,-1)
for a in (cm,fm,pm): a[:]=cv2.GaussianBlur(a,(0,0),0.8)
o=o*(1-cm[...,None])+lid*cm[...,None]
o=o*(1-fm[...,None])+front*fm[...,None]
o=o*(1-pm[...,None])+pr*pm[...,None]
# lock plate: m2 plate onto the blockout's plate; the old one covered by the body to its left
ly0,ly1=int(545+(548-475)*0.75)-2,int(545+(640-475)*0.75)+3; lx0,lx1=int(258+(740-232)*1082/1116)-3,int(258+(830-232)*1082/1116)+3
ipl=np.zeros((H,W),np.uint8); ipl[ly0:ly1,lx0:lx1]=255; o=cv2.inpaint(np.clip(o,0,255).astype(np.uint8),ipl,7,cv2.INPAINT_TELEA).astype(np.float32)
pl=cv2.resize(m[546:642,738:832],(70,64),interpolation=cv2.INTER_AREA)
o[573:637,765:835]=pl
# contact shadow on the floor around the legs and chest
sh=cv2.GaussianBlur(np.maximum(cm,fm),(0,0),18); o*=(1-0.3*np.clip(sh-np.maximum(cm,fm),0,1))[...,None]
cs2=np.zeros((H,W),np.float32)
for cx in (436,1166): cv2.ellipse(cs2,(cx,394),(34,9),0,0,360,1,-1)
cs2=cv2.GaussianBlur(cs2,(0,0),5); o*=(1-0.45*cs2*cm)[...,None]
vg=0.8+0.2*np.exp(-(((xx-800)/1000)**2+((yy-430)/620)**2)); o=o*vg[...,None]*0.93
o=grain(o,np.random.default_rng(3),2.0)
cv2.imwrite('final/cu_nurs_chest.png',np.clip(o,0,255).astype(np.uint8))
