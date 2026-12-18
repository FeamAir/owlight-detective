# flux-general inpainting of one eye view of Ida's room: idagen.py NAME NOTE PROMPT [STRENGTH SEED]
import base64, io, json, subprocess, sys
from PIL import Image
F="/tmp/claude-0/-home-user-owlight-detective/2d70e854-6891-5837-8dce-a0065bfdf5bd/scratchpad/wt6/game/art_src/painted/z6/fal_z6.py"
n,note,prompt=sys.argv[1:4]; st=float(sys.argv[4]) if len(sys.argv)>4 else 0.95; seed=int(sys.argv[5]) if len(sys.argv)>5 else 3
def uri(p):
    b=io.BytesIO(); Image.open(p).save(b,"PNG"); return "data:image/png;base64,"+base64.b64encode(b.getvalue()).decode()
S=Image.open(f"idv/{n}_init.png").size[0]
STYLE=("photograph of a modest old-fashioned guest bedroom in an old country house, warm faded striped wallpaper, dark "
       "walnut wainscot panels, worn dark wooden floorboards, soft afternoon daylight, dim warm lived-in atmosphere, "
       "realistic film photo, fine textures, no people, no text, ")
p={"prompt":STYLE+prompt,"image_url":uri(f"idv/{n}_init.png"),"mask_url":uri(f"idv/{n}_mask.png"),"strength":st,
   "image_size":{"width":S,"height":S},"num_inference_steps":30,"guidance_scale":3.5,"seed":seed,"num_images":1,
   "enable_safety_checker":True,"output_format":"png",
   "controlnet_unions":[{"path":"InstantX/FLUX.1-dev-Controlnet-Union","controls":[
      {"control_image_url":uri(f"idv/{n}_ctl_depth.png"),"control_mode":"depth","conditioning_scale":0.7,"end_percentage":0.8},
      {"control_image_url":uri(f"idv/{n}_ctl_edges.png"),"control_mode":"canny","conditioning_scale":float(__import__("os").environ.get("CS","0.35")),"end_percentage":0.6}]}]}
r=subprocess.run([sys.executable,F,"fal-ai/flux-general/inpainting",note,"0.130",f"k/ida_{n}_{seed}"],input=json.dumps(p),text=True,capture_output=True)
print(r.stdout[-200:],r.stderr[-300:])
