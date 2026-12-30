"""Rebuild Studio mix from the project's own recordings. Requires numpy, soundfile and FFmpeg."""
from pathlib import Path
import numpy as np, soundfile as sf, subprocess as sp
base=Path(__file__).resolve().parent
def export(name,x):
 x=np.ascontiguousarray(x,dtype='<f4')
 sp.run(['ffmpeg','-y','-v','error','-f','f32le','-ar','48000','-ac','2','-i','pipe:0','-c:a','libvorbis','-q:a','6',str(base/('Flow'+name+'.ogg'))],input=x.tobytes(),check=True)
def read(n):
 x,s=sf.read(base/(n+('.wav' if n=='Aegis' else '.ogg')),always_2d=True)
 assert x.shape[1]==2 and s==48000
 return x
for n in ['March','Tension','Sky','Quay','Rain','Glass','Cistern','Court']:
 x=read(n)
 # Retain the original pulse, crossing into the next phrase over a complete bar.
 k=(3 if n in ['March','Tension','Sky'] else 1)*48000
 t=np.linspace(0,np.pi/2,k)[:,None]
 y=np.concatenate((x[k:-k],np.cos(t)*x[-k:]+np.sin(t)*x[:k]))
 export(n,.85*np.tanh(y*1.34))
for n in ['Aegis','Latch','Select','Reward','Drive','Impact','Step','Hoof','Reveal','Splash','Gravel','Bloom']:
 x=read(n)
 power=np.max(abs(x),axis=1)
 i=np.where(power>power.max()*.012)[0]
 x=x[max(0,i[0]-600):i[-1]+6000].copy()
 dur=min(len(x)//3,3300)
 x[-dur:]*=np.cos(np.linspace(0,np.pi/2,dur))[:,None]**2
 x[:96]*=np.linspace(0,1,96)[:,None]
 gain=min(.78/np.max(abs(x)),.079/np.sqrt(np.mean(x**2)))
 export(n,x*gain)
