import sys, numpy as np, align
from PIL import Image
S=1024
def fit(v, E, lo=0.8, hi=1.25):
    er=align.edges(Image.fromarray(v.astype(np.uint8)),400); h,w=er.shape; best=None
    for s in np.arange(lo,hi,0.01):
        Es=E.resize((round(S*s),round(S*s)),Image.LANCZOS); ep=align.edges(Es,round(400*s))
        H2,W2=h+ep.shape[0],w+ep.shape[1]
        c=np.fft.irfft2(np.fft.rfft2(er,(H2,W2))*np.conj(np.fft.rfft2(ep,(H2,W2))),(H2,W2))
        i=np.unravel_index(np.argmax(c),c.shape)
        dy=i[0] if i[0]<H2//2 else i[0]-H2; dx=i[1] if i[1]<W2//2 else i[1]-W2
        if best is None or c[i]>best[0]: best=(c[i],s,dx*S/400,dy*S/400)
    return best
def place(v,E,s,dx,dy):
    Es=E.resize((round(S*s),round(S*s)),Image.LANCZOS)
    C=Image.fromarray(v.astype(np.uint8)); C.paste(Es,(int(round(dx)),int(round(dy))))
    valid=np.zeros((S,S),bool); x0,y0=max(0,int(round(dx))),max(0,int(round(dy)))
    valid[y0:min(S,int(round(dy))+Es.height),x0:min(S,int(round(dx))+Es.width)]=True
    return np.asarray(C,np.float32),valid
if __name__=='__main__':
    for y in sys.argv[1:]:
        v=np.asarray(Image.open(f'vw_{y}.png').convert('RGB'),np.float32)
        E=Image.open(f'KV_{y}/00.png').convert('RGB').resize((S,S))
        b=fit(v,E); e,_=place(v,E,*b[1:])
        print(y,'score %.0f s %.2f dx %.0f dy %.0f'%b)
        o=(v*0.5+e*0.5); Image.fromarray(o.clip(0,255).astype(np.uint8)).resize((512,512)).save(f'al_{y}.jpg')
