import numpy as np
from scipy import ndimage as nd
def edges(a):
    l=nd.gaussian_filter(a.mean(-1),1.5); e=np.hypot(nd.sobel(l,0),nd.sobel(l,1))
    return e
def refine(v,e,valid,B=96,R=20,step=48):
    """warp e onto v by a smooth field of local shifts (block matching on edges)."""
    S=v.shape[0]; ev=edges(v); ee=edges(e)
    cs=np.arange(B//2,S-B//2+1,step); n=len(cs)
    dX=np.zeros((n,n)); dY=np.zeros((n,n)); ok=np.zeros((n,n),bool)
    for i,cy in enumerate(cs):
        for j,cx in enumerate(cs):
            a=ev[cy-B//2:cy+B//2,cx-B//2:cx+B//2]
            if a.std()<2 or not valid[cy,cx]: continue
            y0,y1=max(0,cy-B//2-R),min(S,cy+B//2+R); x0,x1=max(0,cx-B//2-R),min(S,cx+B//2+R)
            b=ee[y0:y1,x0:x1]
            a0=(a-a.mean())/(a.std()+1e-6)
            best=(-1e9,0,0)
            # FFT correlation
            H,W=b.shape
            F=np.fft.rfft2(b,(H+B,W+B))*np.conj(np.fft.rfft2(a0,(H+B,W+B)))
            c=np.fft.irfft2(F,(H+B,W+B))[:H-B+1,:W-B+1]
            k=np.unravel_index(np.argmax(c),c.shape)
            dy=y0+k[0]-(cy-B//2); dx=x0+k[1]-(cx-B//2)
            if abs(dy)<=R and abs(dx)<=R:
                dX[i,j]=dx; dY[i,j]=dy; ok[i,j]=True
    # fill & smooth
    for A in (dX,dY):
        m=ok.astype(float)
        if m.sum()==0: continue
        f=nd.gaussian_filter(A*m,1.0)/np.maximum(nd.gaussian_filter(m,1.0),1e-3)
        A[:]=np.where(ok,nd.median_filter(np.where(ok,A,f),3),f)
        A[:]=nd.gaussian_filter(A,0.8)
    yy,xx=np.mgrid[0:S,0:S].astype(np.float32)
    from scipy.ndimage import map_coordinates, zoom
    def up(A):
        g=np.interp(np.arange(S),cs,np.arange(n))
        return map_coordinates(A,[g[:,None]*np.ones((1,S)),np.ones((S,1))*g[None,:]],order=1)
    UX,UY=up(dX),up(dY)
    out=np.stack([map_coordinates(e[...,c],[yy+UY,xx+UX],order=1,mode='nearest') for c in range(3)],-1)
    return out, float(np.abs(dX[ok]).mean() if ok.any() else 0), float(np.abs(dY[ok]).mean() if ok.any() else 0)
