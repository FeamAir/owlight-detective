# ksq.py NAME TAG X0 PROMPT [SRC]: Kontext on one square window of a close-up (X0 = left edge, side = 720 → 1024 px),
# "materials only", the answer scaled back into the window -> out/NAME_TAG/sq.png (720²) and its place
import sys, json, subprocess, io, base64, os
from PIL import Image
name,tag,x0,prompt=sys.argv[1],sys.argv[2],int(sys.argv[3]),sys.argv[4]
src=sys.argv[5] if len(sys.argv)>5 else f'../wt8/game/assets/cu/{name}.jpg'
im=Image.open(src).convert('RGB'); sq=im.crop((x0,0,x0+720,720)).resize((1024,1024),Image.LANCZOS)
b=io.BytesIO(); sq.save(b,'JPEG',quality=94)
p={"prompt":prompt,"image_url":"data:image/jpeg;base64,"+base64.b64encode(b.getvalue()).decode(),"output_format":"png","safety_tolerance":"2",
   "seed":int(os.environ.get("KSEED","7")),"aspect_ratio":"1:1"}
od=f'out/{name}_{tag}'
r=subprocess.run([sys.executable,'/tmp/claude-0/-home-user-owlight-detective/2d70e854-6891-5837-8dce-a0065bfdf5bd/scratchpad/wt8/game/art_src/painted/z9b/fal_z9b.py','fal-ai/flux-pro/kontext',f'{name}: Kontext материалы, квадрат x0={x0}','0.04',od],input=json.dumps(p),text=True,capture_output=True)
print(name,r.stdout.strip()[-90:],r.stderr[-200:])
if os.path.exists(f'{od}/00.png'): Image.open(f'{od}/00.png').convert('RGB').resize((720,720),Image.LANCZOS).save(f'{od}/sq.png')
