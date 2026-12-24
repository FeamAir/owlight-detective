# fig8.py BASE OUT TAG CX CY HALF MX0 MY0 MX1 MY1 SEED "PROMPT": flux inpaint of one small region (crop 2*HALF around CX,CY at 768 px)
import sys, json, subprocess, io, base64, cv2, numpy as np
from PIL import Image, ImageFilter
F="/tmp/claude-0/-home-user-owlight-detective/2d70e854-6891-5837-8dce-a0065bfdf5bd/scratchpad/wt8/game/art_src/painted/z9b/fal_z9b.py"
base,outp,tag=sys.argv[1:4]; cx,cy,hf,mx0,my0,mx1,my1,seed=map(int,sys.argv[4:12]); prompt=sys.argv[12]
im=Image.open(base).convert('RGB'); S=768
box=(cx-hf,cy-hf,cx+hf,cy+hf); cr=im.crop(box).resize((S,S),Image.LANCZOS)
k=S/(2*hf); m=Image.new('L',(S,S),0); a=np.zeros((S,S),np.uint8)
cv2.rectangle(a,(int((mx0-box[0])*k),int((my0-box[1])*k)),(int((mx1-box[0])*k),int((my1-box[1])*k)),255,-1); m=Image.fromarray(a)
def uri(x,f='PNG'):
    b=io.BytesIO(); x.save(b,f); return "data:image/png;base64,"+base64.b64encode(b.getvalue()).decode()
p={"prompt":prompt,"image_url":uri(cr),"mask_url":uri(m),"strength":0.97,"image_size":{"width":S,"height":S},"num_inference_steps":30,
   "guidance_scale":4.0,"seed":seed,"num_images":1,"enable_safety_checker":True,"output_format":"png"}
od=f'out/fig_{tag}'
r=subprocess.run([sys.executable,F,"fal-ai/flux-general/inpainting",f"фигурка/деталь {tag} (inpaint кусочка 768)","0.05",od],input=json.dumps(p),text=True,capture_output=True)
print(tag,r.stdout.strip()[-90:],r.stderr[-200:])
import os
if os.path.exists(f'{od}/00.png'):
    o=Image.open(f'{od}/00.png').convert('RGB').resize((2*hf,2*hf),Image.LANCZOS)
    mm=m.resize((2*hf,2*hf)).filter(ImageFilter.GaussianBlur(3))
    im.paste(o,box[:2],mm); im.save(outp)
