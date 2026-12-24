# icon10.py ASSET SEED "DESC": icon (256, from the blockout render) on grey → Kontext photo → BiRefNet matte → out/icon_ASSET/final.png
import sys, json, subprocess, io, base64, os
from PIL import Image
F="/tmp/claude-0/-home-user-owlight-detective/2d70e854-6891-5837-8dce-a0065bfdf5bd/scratchpad/wt8/game/art_src/painted/z10/fal_z10.py"
asset,seed,desc=sys.argv[1],int(sys.argv[2]),sys.argv[3]
COMMON=("Turn this simple 3D render into a photorealistic studio photograph of the same object: keep exactly the same object, shape, "
        "proportions, viewing angle, position and framing. Real materials with fine wear, scratches and texture, warm soft light from the top "
        "left, a soft natural shadow. The background is a plain flat medium grey studio backdrop, evenly lit, no gradient. Sharp focus, no "
        "text, no letters, no logos. ")
def uri(im):
    b=io.BytesIO(); im.save(b,"PNG"); return "data:image/png;base64,"+base64.b64encode(b.getvalue()).decode()
def call(model,p,what,est,od):
    if os.path.exists(f"{od}/00.png"): return
    r=subprocess.run([sys.executable,F,model,what,est,od],input=json.dumps(p),text=True,capture_output=True); print(r.stdout.strip()[-120:],r.stderr[-200:])
src=Image.open(f"../wt8/game/assets/items/{asset}.png").convert("RGBA")
flat=Image.new("RGBA",src.size,(128,128,128,255)); flat.alpha_composite(src); flat=flat.convert("RGB").resize((1024,1024),Image.LANCZOS)
g=f"out/icon_{asset}_{seed}"
call("fal-ai/flux-pro/kontext",{"image_url":uri(flat),"prompt":COMMON+desc,"guidance_scale":3.5,"seed":seed,"output_format":"png","safety_tolerance":"2"},
     f"иконка {asset}: рендер → фото (Kontext)","0.04",g)
ph=Image.open(f"{g}/00.png").convert("RGB").resize((1024,1024),Image.LANCZOS)
m=f"{g}/matte"
call("fal-ai/birefnet/v2",{"image_url":uri(ph),"operating_resolution":"1024x1024","output_format":"png","refine_foreground":True},
     f"иконка {asset}: вырезка фона (BiRefNet)","0.002",m)
Image.open(f"{m}/00.png").convert("RGBA").resize((1024,1024),Image.LANCZOS).save(f"{g}/final.png")
print("ok",g)
