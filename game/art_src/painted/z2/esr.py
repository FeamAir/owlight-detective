import sys, json, subprocess
sys.path.insert(0,'/home/user/owlight-detective/game/art_src/painted/r8')
from seqpaint2 import uri
from PIL import Image
src,od,note=sys.argv[1:4]
p={"image_url":uri(Image.open(src).convert('RGB')),"scale":2,"model":"RealESRGAN_x4plus","output_format":"png"}
r=subprocess.run([sys.executable,'/home/user/owlight-detective/game/art_src/painted/z2/fal_z2.py','fal-ai/esrgan',note,'0.010',od],input=json.dumps(p),text=True,capture_output=True)
print(r.stdout[-200:],r.stderr[-300:])
