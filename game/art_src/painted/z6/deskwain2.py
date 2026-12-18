# cu_ida_desk: the wainscot below the rail (light striped boards) repainted as the pano's dark walnut panels — mask
# by hand (display coords of the 1200×540 grid ×4/3), desk, card box, lamp, folder, chair kept.
import numpy as np, cv2
from PIL import Image
k=4/3
P=lambda pts: (np.array(pts,np.float32)*k).astype(np.int32)
img=np.asarray(Image.open('../wt6/game/assets/cu/cu_ida_desk.jpg').convert('RGB'))
m=np.zeros((720,1600),np.uint8)
cv2.fillPoly(m,[P([(0,200),(530,82),(530,300),(262,372),(262,395),(0,445)])],255)                 # left wall band
cv2.fillPoly(m,[P([(530,82),(1200,222),(1200,540),(1125,540),(1105,285),(1050,275),(1040,440),(850,430),(848,240),(530,225)])],255)   # right band
for poly in [[(262,368),(530,225),(848,240),(848,268),(720,560),(470,540),(262,385)],   # desk
             [(334,262),(350,228),(430,212),(560,210),(596,262),(596,385),(470,425),(334,335)],                       # card box
             [(585,0),(760,0),(760,88),(668,88),(668,235),(600,235),(600,88),(585,88)],                                     # lamp
             [(677,221),(752,188),(785,246),(709,280)]]:                                 # folder
    cv2.fillPoly(m,[P(poly)],0)
m=cv2.erode(m,np.ones((3,3),np.uint8))
cv2.imwrite('w/desk_wain_mask.png',m)
e=img.copy(); bl=cv2.GaussianBlur(img,(0,0),12); e[m>0]=bl[m>0]
Image.fromarray(e).save('w/desk_wain_edge.png')
v=img.copy(); v[m>0]=(v[m>0]*0.4+np.array([255,0,255])*0.6).astype(np.uint8)
Image.fromarray(v).resize((800,360)).save('w/desk_wain_maskv.jpg')
