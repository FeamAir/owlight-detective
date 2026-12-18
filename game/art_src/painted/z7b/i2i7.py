# flux-general img2img + canny of the source: i2i.py SRC OUTDIR NOTE PROMPT STRENGTH CS SEED [MASK→inpainting]
import base64, io, json, subprocess, sys, cv2, numpy as np
from PIL import Image
F="/tmp/claude-0/-home-user-owlight-detective/2d70e854-6891-5837-8dce-a0065bfdf5bd/scratchpad/wt6/game/art_src/painted/z7b/fal_z7b.py"
src,od,note,prompt=sys.argv[1:5]; st,cs,seed=float(sys.argv[5]),float(sys.argv[6]),int(sys.argv[7]); mask=sys.argv[8] if len(sys.argv)>8 else None
def uri(im):
    b=io.BytesIO(); im.save(b,"PNG"); return "data:image/png;base64,"+base64.b64encode(b.getvalue()).decode()
im=Image.open(src).convert("RGB"); W,H=im.size
g=cv2.cvtColor(np.asarray(im),cv2.COLOR_RGB2GRAY); can=cv2.Canny(cv2.GaussianBlur(g,(5,5),0),40,110)
p={"prompt":prompt,"image_url":uri(im),"strength":st,"image_size":{"width":W,"height":H},"num_inference_steps":28,"guidance_scale":3.5,
   "seed":seed,"num_images":1,"enable_safety_checker":True,"output_format":"png",
   "controlnet_unions":[{"path":"InstantX/FLUX.1-dev-Controlnet-Union","controls":[{"control_image_url":uri(Image.fromarray(can)),"control_mode":"canny","conditioning_scale":cs,"end_percentage":0.8}]}]}
model="fal-ai/flux-general/image-to-image"
if mask: p["mask_url"]=uri(Image.open(mask).convert("L")); model="fal-ai/flux-general/inpainting"
r=subprocess.run([sys.executable,F,model,note,"0.086",od],input=json.dumps(p),text=True,capture_output=True)
print(r.stdout[-200:],r.stderr[-300:])
