# train_in_tunnel @ cu_nurs_train: the engine's tail sticking out of the tunnel mouth, on the track (rect x 1215, y 377,
# 123 x 90 px). Transparent outside the tail and its shadow.
import numpy as np, cv2
W,H=123,90; X0,Y0=1215,377; S=4
o=np.zeros((H*S,W*S,4),np.float32)
def R(x0,y0,x1,y1,col,a=1.0):
    cv2.rectangle(o,(int((x0-X0)*S),int((y0-Y0)*S)),(int((x1-X0)*S),int((y1-Y0)*S)),(*col,a*255),-1,cv2.LINE_AA)
# shadow
sh=np.zeros((H*S,W*S),np.float32); cv2.rectangle(sh,((1252-X0)*S,(387-Y0)*S),((1316-X0)*S,(421-Y0)*S),1,-1)
sh=cv2.GaussianBlur(sh,(0,0),12)*0.55
o[...,3]=sh*255
# body (black tin), cab roof seen from above, a thin lighter rim
R(1248,384,1311,416,(22,22,26)); R(1250,386,1311,414,(34,34,40)); R(1262,388,1306,412,(28,28,33))
for y in (386,413): R(1250,y,1311,y+1,(70,70,78))
# buffer beam (red) and two brass buffers, a coupling hook
R(1242,384,1249,416,(40,40,150)); 
for by in (389,411): cv2.circle(o,((1240-X0)*S,(by-Y0)*S),3*S,(60,140,175,255),-1,cv2.LINE_AA)
R(1236,398,1242,402,(50,50,55))
# into the dark of the tunnel: fade the right end
xx=np.arange(W*S)/S+X0; f=np.clip((1310-xx)/8,0,1)
o[...,:3]*=(0.25+0.75*f)[None,:,None]
o=cv2.resize(o,(W,H),interpolation=cv2.INTER_AREA)
cv2.imwrite('final/train_in_tunnel_at_cu_nurs_train.png',np.clip(o,0,255).astype(np.uint8))
b=cv2.imread('final/cu_nurs_train.png').astype(np.float32); a=o[...,3:]/255
b[Y0:Y0+H,X0:X0+W]=b[Y0:Y0+H,X0:X0+W]*(1-a)+o[...,:3]*a
cv2.imwrite('w/tt2.png',cv2.resize(b[320:500,1100:1450],(700,360)))
