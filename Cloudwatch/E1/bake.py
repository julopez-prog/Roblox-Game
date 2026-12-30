# Run after forge.py with Python and zstandard installed.
from pathlib import Path
import json,zstandard,base64
p=Path(__file__).resolve().parent
raw=(p/'Saffron.json').read_bytes()
raw=json.dumps({**json.loads(raw),**json.loads((p/'Relief.json').read_bytes())},separators=(',',':')).encode()
# Keep R4's billows. Replace the square fog-of-war slab with a rounded underside.
d=json.loads(raw)
billows=json.loads((p.parent/'Forge'/'generated.json').read_bytes())['Cloud_Focus'][1]['Hull']
v,t,pal,pr=billows
import math
faces=[x for i in range(0,len(t),4) if t[i+3]==1 for x in t[i:i+4]]
for x,y,size in [(-.55,0,1.83),(.7,.1,1.61),(0,-.56,1.65),(0,.64,1.63)]:
 index=len(v)//3
 for lat in range(6):
  angle=math.pi*(lat/5-.5)
  for i in range(10):
   a=math.pi*i/5
   v.extend([round(1000*(x+size*math.cos(angle)*math.cos(a))),round(1000*(y+size*math.cos(angle)*math.sin(a))),round(1000*(.28+size*.68*math.sin(angle)))])
   if lat:
    left=index+10*(lat-1)+i
    right=index+10*(lat-1)+(i+1)%10
    if lat>1:faces.extend([left,right,left+10,0 if lat<=2 else 1])
    if lat<5:faces.extend([right,right+10,left+10,0 if lat<=2 else 1])
d['Mist_Focus']=[len(faces)//4,{'Hull':[v,faces,pal,pr[1:]]}]
raw=json.dumps(d,separators=(',',':')).encode()
for tri,parts in json.loads(raw).values():
 assert tri==sum(len(r[1])//4 for r in parts.values())
b=base64.b64encode(zstandard.ZstdCompressor(level=16).compress(raw)).decode()
(p/'E1Atlas.luau').write_bytes(('''-- Generated from Saffron.blend by forge.py and bake.py
local codec=game:GetService("EncodingService")
local compressed=codec:Base64Decode(buffer.fromstring('''+repr(b)+'''))
return game:GetService("HttpService"):JSONDecode(buffer.tostring(codec:DecompressBuffer(compressed,Enum.CompressionAlgorithm.Zstd)))
''').encode())
