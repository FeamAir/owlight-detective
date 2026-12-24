# figm8.py BASE OUT TAG CX CY HALF MASKFULL SEED STRENGTH "PROMPT": like fig8 but with a full-frame mask image
import sys, json, subprocess, io, base64, os, numpy as np
from PIL import Image, ImageFilter
F="/tmp/claude-0/-home-user-owlight-detective/2d70e854-6891-5837-8dce-a0065bfdf5bd/scratchpad/wt8/game/art_src/painted/z9b/fal_z9b.py"
base,outp,tag=sys.argv[1:4]; cx,cy,hf=map(int,sys.argv[4:7]); mf=sys.argv[7]; seed=int(sys.argv[8]); st=float(sys.argv[9]); prompt=sys.argv[10]
im=Image.open(base).convert('RGB'); S=768; box=(cx-hf,cy-hf,cx+hf,cy+hf)
cr=im.crop(box).resize((S,S),Image.LANCZOS); mk=Image.open(mf).convert('L').crop(box).resize((S,S),Image.NEAREST)
def uri(x):
    b=io.BytesIO(); x.save(b,'PNG'); return "data:image/png;base64,"+base64.b64encode(b.getvalue()).decode()
p={"prompt":prompt,"image_url":uri(cr),"mask_url":uri(mk),"strength":st,"image_size":{"width":S,"height":S},"num_inference_steps":30,
   "guidance_scale":4.0,"seed":seed,"num_images":1,"enable_safety_checker":True,"output_format":"png"}
od=f'out/fig_{tag}'
r=subprocess.run([sys.executable,F,"fal-ai/flux-general/inpainting",f"слой/деталь {tag} (inpaint кусочка 768)","0.05",od],input=json.dumps(p),text=True,capture_output=True)
print(tag,r.stdout.strip()[-90:],r.stderr[-200:])
if os.path.exists(f'{od}/00.png'):
    o=Image.open(f'{od}/00.png').convert('RGB').resize((2*hf,2*hf),Image.LANCZOS)
    mm=mk.resize((2*hf,2*hf)).filter(ImageFilter.GaussianBlur(1.5)); im.paste(o,box[:2],mm); im.save(outp)
