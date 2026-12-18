import cv2, numpy as np
Q=[(0.3824,0.3359),(0.6176,0.3359),(0.3291,0.697),(0.6709,0.697)]
def quad(u,v):
    a=np.array(Q[0])+(np.array(Q[1])-Q[0])*u; b=np.array(Q[2])+(np.array(Q[3])-Q[2])*u; return a+(b-a)*v
def pt(k,rr):
    a=2*np.pi*k/8; return quad(0.5+0.5*rr*np.sin(a),0.5-0.5*rr*np.cos(a))*[1600,720]
src=np.array([(1313.4,662.5),(1502.7,688.3),(1580.2,752.3),(1502.3,815.8),(1312.9,841.4),(1124.7,815.6),(1046.2,752.0),(1125.3,688.6),(1311.6,753.1)],np.float32)
dst=np.array([pt(k,0.8) for k in range(8)]+[pt(0,0)],np.float32)
H,_=cv2.findHomography(src,dst,0)
err=cv2.perspectiveTransform(src[None],H)[0]-dst; print('fit err px',np.abs(err).max().round(2))
np.save('w/dial2_H.npy',H)
im=cv2.imread('esr/dial_x4/00.png')
o=cv2.warpPerspective(im,H,(1600,720),flags=cv2.INTER_CUBIC,borderMode=cv2.BORDER_REPLICATE)
cv2.imwrite('w/dial2_warp.png',o)
