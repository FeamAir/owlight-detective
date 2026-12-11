"""Бой часов: из одной пробы удара собирает clock_strike_8 / clock_strike_3 (моно 44.1k, Vorbis q5, удар −20 LUFS, пик ≤ −1 dBFS)."""
import sys, subprocess, tempfile, os, wave, numpy as np, pyloudnorm
SR=44100
src, outdir = sys.argv[1], sys.argv[2]
raw=subprocess.run(["ffmpeg","-loglevel","error","-i",src,"-ac","1","-ar",str(SR),"-af","highpass=f=45:poles=2,highpass=f=45:poles=2","-f","f32le","-"],capture_output=True,check=True).stdout
x=np.frombuffer(raw,dtype=np.float32).astype(np.float64)
a=np.abs(x); start=max(0,np.nonzero(a>a.max()*10**(-40/20))[0][0]-int(0.005*SR)); x=x[start:]
# хвост: до −60 dB, плавный спад последних 0,6 с
thr=a.max()*10**(-60/20); end=np.nonzero(np.abs(x)>thr)[0][-1]; x=x[:end]
f=int(0.6*SR); x[-f:]*=np.linspace(1,0,f)**2
m=pyloudnorm.Meter(SR,block_size=0.4)
x*=10**((-20.0-m.integrated_loudness(x))/20)
def build(n, gap, gains):
    L=int(((n-1)*gap)*SR)+len(x); y=np.zeros(L)
    for k in range(n):
        o=int(k*gap*SR); y[o:o+len(x)]+=x*10**(gains[k%len(gains)]/20)
    pk=np.abs(y).max(); lim=10**(-1/20)
    if pk>lim: y*=lim/pk
    return y
def write(name,y):
    path=os.path.join(outdir,name+".ogg")
    with tempfile.TemporaryDirectory() as td:
        w=os.path.join(td,"a.wav")
        with wave.open(w,"wb") as f:
            f.setnchannels(1); f.setsampwidth(2); f.setframerate(SR); f.writeframes((np.clip(y,-1,1)*32767).astype("<i2").tobytes())
        subprocess.run(["ffmpeg","-loglevel","error","-y","-i",w,"-c:a","libvorbis","-q:a","5","-map_metadata","-1",path],check=True)
    print(name, f"{len(y)/SR:.2f}s", f"{m.integrated_loudness(y):.1f} LUFS", f"peak {20*np.log10(np.abs(y).max()):.1f} dBFS")
GAP8=1.5
g=[0,-0.6,-0.2,-0.9,-0.3,-0.7,0,-0.5]          # молоток бьёт не идеально ровно
print("strike", f"{len(x)/SR:.2f}s")
if "3only" not in sys.argv[3:]: write("clock_strike_8", build(8, GAP8, g))
if "8only" not in sys.argv[3:]: write("clock_strike_3", build(3, 2.2, [0,-0.5,-0.2]))
