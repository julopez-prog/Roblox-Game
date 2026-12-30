"""Procedural mechanical Foley for the yards. No external recordings."""
import numpy as np
from pathlib import Path
import subprocess
P=Path(__file__).resolve().parent
R=np.random.default_rng(316)
def effect(n,duration,fn):
 t=np.arange(round(48000*duration))/48000
 w=R.standard_normal(len(t))
 def blur(n):return np.convolve(w,np.ones(n)/np.sqrt(n),'same')
 def thump(f,s,rate):
  u=np.maximum(t-s,0)
  return (t>=s)*np.exp(-u*rate)*(np.sin(2*np.pi*(f*u+.2*np.sin(10*u)))+.3*w)
 def snap(s,k):return (t>=s)*np.exp(-np.maximum(0,t-s)*k)*w
 x=fn(t,w,blur,thump,snap)
 g=np.sin(np.pi*np.clip(np.minimum(t,duration-t)*16,0,1)*.5)**2
 x=x*g
 x=np.asarray(x*.66/np.max(abs(x)),dtype='<f4')
 subprocess.run(['ffmpeg','-v','error','-y','-f','f32le','-ar','48000','-ac','1','-i','pipe:0','-c:a','libvorbis','-q:a','5',str(P/('Flow'+n+'.ogg'))],input=x.tobytes(),check=True)
effect('Gust',1.7,lambda t,w,b,h,s:(b(55)+.17*b(9))*(np.sin(np.pi*t/1.7)**2))
effect('Heartbeat',1.1,lambda t,w,b,h,s:h(53,.04,20)+.58*h(46,.27,25))
effect('Stream',2.4,lambda t,w,b,h,s:(b(8)+b(23)+.3*w)*np.sin(np.pi*t/2.4)**.7)
effect('Ruin',1.1,lambda t,w,b,h,s:h(68,.04,5)+sum(s(j*.053,23)*.3 for j in range(1,13))+b(25)*np.exp(-t*3))
for i,name in enumerate(['Aurum','Facet','Timber','Arc','Bore']):
 for j in (1,2,3):
  def sound(t,w,b,h,s):
   air=np.sin(np.pi*t/t[-1])
   base=sum(h([640,1340,165,339,95][i],.06+k*.58/j,13+5*i) for k in range(j))
   if i==0:return base+.47*s(.18,12)+.12*j*b(24)*air
   if i==1:return base+.25*np.sin(2*np.pi*(2330+320*j)*t)*air+.15*w*air
   if i==2:return base+.33*s(.08,14)+.16*(j-1)*np.sign(np.sin((875+184*j)*t))*air*(1+.35*b(11))
   if i==3:return base+air*(.33*w+.19*j*np.sign(np.sin(756*t)))*(w>.45)
   return base+.26*b(22)*air+sum(.23*s(.1+.21*k,20) for k in range(j+1))
  effect(name+str(j),.94,sound)
