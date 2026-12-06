import numpy as np, math
from PIL import Image
E1=np.array([12.8,2.4,-51.0]); E2=np.array([15.1,2.4,-49.45])
def dirs(W,conv):
    H=W//2;u=(np.arange(W)+0.5)/W;v=(np.arange(H)+0.5)/H
    Y,P=np.meshgrid((u-0.5)*2*math.pi,(0.5-v)*math.pi)
    if conv=='geo': return np.stack([np.cos(P)*np.cos(Y),np.sin(P),np.cos(P)*np.sin(Y)],-1)
    return np.stack([np.cos(P)*np.sin(Y),np.sin(P),np.cos(P)*np.cos(Y)],-1)
def uv(d,conv):
    if conv=='geo': Y=np.arctan2(d[...,2],d[...,0])
    else: Y=np.arctan2(d[...,0],d[...,2])
    P=np.arcsin(np.clip(d[...,1],-1,1))
    return (Y/(2*math.pi)+0.5)%1.0, 0.5-P/math.pi
def reproject(src, dist1, dist2, W, conv='geo', tol=0.06):
    D=dirs(W,conv); pts=E2+D*dist2[...,None]
    v=pts-E1; r=np.linalg.norm(v,axis=-1); d=v/r[...,None]
    u,vv=uv(d,conv)
    Hs,Ws=src.shape[:2]
    x=u*Ws-0.5; y=vv*Hs-0.5
    xi=np.clip(np.round(x).astype(int)%Ws,0,Ws-1); yi=np.clip(np.round(y).astype(int),0,Hs-1)
    Hd,Wd=dist1.shape
    r1=dist1[np.clip((vv*Hd).astype(int),0,Hd-1),(u*Wd).astype(int)%Wd]
    vis=np.abs(r1-r)<tol*r+0.04
    # bilinear sample
    x0=np.floor(x).astype(int);y0=np.clip(np.floor(y).astype(int),0,Hs-2);fx=(x-x0)[...,None];fy=np.clip(y-y0,0,1)[...,None]
    x0%=Ws;x1=(x0+1)%Ws
    out=(src[y0,x0]*(1-fx)*(1-fy)+src[y0,x1]*fx*(1-fy)+src[y0+1,x0]*(1-fx)*fy+src[y0+1,x1]*fx*fy)
    return out,vis,r
