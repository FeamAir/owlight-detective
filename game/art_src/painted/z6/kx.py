# Kontext through fal_z6.py: kx.py SRC OUTDIR NOTE PROMPT [SEED]  → OUTDIR/00.png and OUTDIR/fit.png (1600x720)
import base64, io, json, subprocess, sys
from PIL import Image
F="/tmp/claude-0/-home-user-owlight-detective/2d70e854-6891-5837-8dce-a0065bfdf5bd/scratchpad/wt6/game/art_src/painted/z6/fal_z6.py"
src,od,note,prompt=sys.argv[1:5]; seed=int(sys.argv[5]) if len(sys.argv)>5 else 7
im=Image.open(src).convert("RGB"); b=io.BytesIO(); im.save(b,"PNG")
p={"prompt":prompt,"image_url":"data:image/png;base64,"+base64.b64encode(b.getvalue()).decode(),"seed":seed,"guidance_scale":3.5,"output_format":"png","safety_tolerance":"5"}
r=subprocess.run([sys.executable,F,"fal-ai/flux-pro/kontext",note,"0.040",od],input=json.dumps(p),text=True,capture_output=True)
print(r.stdout[-200:],r.stderr[-300:])
try: Image.open(od+"/00.png").convert("RGB").resize(im.size,Image.LANCZOS).save(od+"/fit.png")
except Exception as e: print(e)
