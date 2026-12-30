"""Check the decoded sample seam and level of each repeating studio layer."""
from pathlib import Path
import numpy as np, soundfile as sf, json
out=Path(__file__).parent
data={}
for n in ['March','Sky','Tension','Rain','Court','Glass','Cistern','Quay']:
 x,sr=sf.read(out.parent.parent/'Audio'/('Flow'+n+'.ogg'),always_2d=True)
 assert sr==48000 and x.shape[1]==2 and np.isfinite(x).all()
 jump=float(abs(x[-1]-x[0]).max())
 high=float(np.percentile(abs(np.diff(x,axis=0)),99.9))
 rms=np.sqrt(np.mean(x[:len(x)//4800*4800].reshape(-1,4800,2)**2,axis=(1,2)))
 data[n]=dict(seconds=len(x)/sr,seam=round(jump,6),p999=round(high,6),minRMS100ms=round(float(rms.min()),6))
 assert jump<=max(.003,2*high),n
assert len(set(data[n]['seconds'] for n in ('March','Sky','Tension')))==1
print(data)
(out/'seams.json').write_bytes((json.dumps(data,indent=2)+'\n').encode())
