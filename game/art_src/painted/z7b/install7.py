# zone 7 layers → art_src/painted/patches (RGBA, frame px) and byte copies in assets/patches; new cu_work_automaton base
import numpy as np, cv2, shutil
from PIL import Image
G='../wt6/game/'; K='/tmp/claude-0/z7/kit/'
def rgba(rgb,a,name,size):
    rgb=Image.open(rgb).convert('RGB') if isinstance(rgb,str) else rgb
    a=Image.open(a).convert('L') if isinstance(a,str) else a
    assert rgb.size==tuple(size)==a.size,(name,rgb.size,a.size,size)
    im=rgb.copy(); im.putalpha(a)
    p=G+f'art_src/painted/patches/{name}.png'; im.save(p,optimize=True); shutil.copyfile(p,G+f'assets/patches/{name}.png'); print('ok',name,size)
def sz(n): return Image.open(K+n+'/alpha.png').size
O=lambda n,t:f'out/{n}_{t}/'
for n,t in [('hatch_open_at_cu_gal_hatch','b'),('hatch_open_at_VP-GAL-1','a'),('automaton_tray_at_VP-WORK-1','a'),('automaton_tray_at_cu_work_automaton','b')]:
    rgba(O(n,t)+'res.png',O(n,t)+'mask.png',n,sz(n))
n='shed_open_at_VP-PIER-1'; rgba(O(n,'a')+'res_lock.png',O(n,'a')+'mask_lock.png',n,sz(n))
# frag VP: softened to the pano's sharpness
n='frag_on_ida_desk_at_VP-IDA-1'; r=np.asarray(Image.open(O(n,'c')+'res.png').convert('RGB')); r=cv2.GaussianBlur(r,(0,0),1.1)
rgba(Image.fromarray(r),O(n,'c')+'mask.png',n,sz(n))
rgba('w/frag_cu_rgb.png','w/frag_cu_a.png','frag_on_ida_desk_at_cu_ida_desk',sz('frag_on_ida_desk_at_cu_ida_desk'))
# arm, VP: alpha = old arm ∪ new arm
n='automaton_arm_up_at_VP-WORK-1'
a=np.asarray(Image.open('w/vp_up.png').convert('RGB')).astype(int); b=cv2.imread(K+n+'/painted.png')[...,::-1].astype(int)
m=(np.abs(a-b).sum(2)>12).astype(np.uint8)*255; m=cv2.morphologyEx(m,cv2.MORPH_CLOSE,np.ones((9,9),np.uint8))
m=cv2.dilate(m,np.ones((7,7),np.uint8)); m=cv2.GaussianBlur(m,(0,0),2.5)
rgba('w/vp_up.png',Image.fromarray(m),n,sz(n))
# arm, close-up: new base + raised arm cut to the frame
base=Image.open('w/cu_newbase.png').convert('RGB'); base.save(G+'assets/cu/cu_work_automaton.jpg',quality=92)
bj=np.asarray(Image.open(G+'assets/cu/cu_work_automaton.jpg').convert('RGB')).astype(int)
up=np.asarray(Image.open('w/cu_up.png').convert('RGB')).astype(int)
m=(np.abs(up-bj).sum(2)>18).astype(np.uint8)*255; m=cv2.morphologyEx(m,cv2.MORPH_CLOSE,np.ones((11,11),np.uint8)); m=cv2.morphologyEx(m,cv2.MORPH_OPEN,np.ones((3,3),np.uint8))
m=cv2.dilate(m,np.ones((9,9),np.uint8)); m=cv2.GaussianBlur(m,(0,0),3)
box=(485,0,729,434); n='automaton_arm_up_at_cu_work_automaton'
rgba(Image.fromarray(up.astype(np.uint8)).crop(box),Image.fromarray(m).crop(box),n,sz(n))
