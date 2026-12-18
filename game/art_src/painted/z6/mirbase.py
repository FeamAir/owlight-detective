import sys,numpy as np
sys.path.insert(0,'/home/user/owlight-detective/game/tools')
import pano_geom as pg
from pathlib import Path
from PIL import Image
from scipy import ndimage as nd
W=4096;H=2048
M=np.asarray(Image.open('w/doc_mirror.png').convert('RGB'),np.float32)
g=pg.load('VP-IDA-1',W,scene='house',pass_dir=Path('../wt6/builds/qa_pass/house'))
mesh=g.mesh
paper=np.isin(mesh,[6893,6897,6901,6907,6908,6895,6899,6903,6913])
# the doc paper is in the same place (mirror); grow a little to catch the painted cornice line edges? no: exact
L=M.mean(-1,keepdims=True)
tgt=np.array([0x82,0x68,0x48],np.float32)   # faded warm paper
Lm=np.median(L[paper])
Lp=L[paper].mean(); Lf=Lp+(L-Lp)*0.5   # faded: half the stripe contrast
tgt=np.array([0xB0,0x88,0x5C],np.float32)
new=Lf*(tgt/tgt.mean())*1.05
# keep a bit of the original chroma variation (aging), mostly the new hue
rec=new
pm=nd.gaussian_filter(paper.astype(np.float32),1.0)[...,None]
out=M*(1-pm)+rec*pm
# rug: fade a little (Ida is poorer)
rug=np.isin(mesh,[6917,6918,6919,6920,6921])|(np.isin(mesh,[6891]) & False)
Image.fromarray(out.clip(0,255).astype(np.uint8)).save('w/mir_base.png')
Image.fromarray(out.clip(0,255).astype(np.uint8)).resize((2000,1000)).save('w/v.jpg')
