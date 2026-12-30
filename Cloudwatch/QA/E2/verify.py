"""Run from the repository with Python, zstandard and Pillow. Check the saved file itself."""
from pathlib import Path
import struct, zstandard, io, hashlib, json
from PIL import Image

root=Path(__file__).resolve().parents[2]
place=root/'Cloudwatch.rbxl'
# Read the INST and PROP streams as in the R4 parity check.
def sha(d):return hashlib.sha256(d).hexdigest()
def norm(t):return t.replace(b'\r\n',b'\n').rstrip()
def scan(p):
 fs=io.BytesIO(p.read_bytes())
 assert fs.read(8)==b'<roblox!'
 fs.seek(32)
 out=[]; types={}
 while True:
  tag,c,u,_=struct.unpack('<4sIII',fs.read(16))
  data=fs.read(c or u)
  if c:data=zstandard.ZstdDecompressor().decompress(data,max_output_size=u)
  assert len(data)==u
  if tag==b'END\0':break
  if tag not in (b'INST',b'PROP'):continue
  q=io.BytesIO(data)
  num=lambda:struct.unpack('<I',q.read(4))[0]
  string=lambda:q.read(num())
  k=num();name=string()
  if tag==b'INST':
   q.read(1);types[k]=[name,num(),{}]
  elif name in [b'Name',b'Source']:
   assert q.read(1)==b'\1'
   types[k][2][name]=[string() for i in range(types[k][1])]
 for kind,n,props in types.values():
  if b'Source' in props:
   for nm,v in zip(props[b'Name'],props[b'Source']):out.append((nm.decode(),norm(v)))
 return out

scripts=scan(place)
baseline=json.loads(Path(__file__).with_name("baseline.json").read_bytes())
assert {n for n,_ in scripts}==set(baseline)|set('LanternAtlas VillageBook Reach VillageWorld Islands Expedition Orders E2Server'.split())
assert len(dict(scripts))==len(scripts)
for name,data in scripts:
 if name in baseline and name!='CloudClient':
  assert sha(data)==baseline[name],name
report={'unchangedFromE1':len(baseline)-1,'place':sha(place.read_bytes()),'count':len(scripts),'matches':{},'captures':{}}
for name,source in scripts:
 candidates=[root/d/(name+suffix) for d in ('E2','E1','R4','.','..') for suffix in ('.luau','.server.luau')]
 matches=[p for p in candidates if p.is_file() and norm(p.read_bytes())==source]
 if matches:
  report['matches'][name]=sha(source)
 else:
  assert name in baseline and name!='CloudClient'
assert set('LanternAtlas VillageBook Reach VillageWorld Islands Expedition Orders E2Server CloudClient CloudAudio E1Server E1Atlas SaffronView Settlement'.split())<=report['matches'].keys()
for p in sorted(Path(__file__).parent.glob('*.jpg')):
 with Image.open(p) as im:
  im.load()
  report['captures'][p.name]=im.size
with Image.open(root/'E2'/'Lantern.png') as im:
 im.load()
 assert im.size==(1400,640)
atlas=json.loads((root/'E2'/'Lantern.json').read_bytes())
report['triangles']={k:v[0] for k,v in atlas.items()}
for k,(count,parts) in atlas.items():
 assert count==sum(len(v[1])//4 for v in parts.values())
print('Direct source matches',len(report['matches']),'of',len(scripts),'including all 9 changes. E1 comparison',report['unchangedFromE1'],'Captures',len(report['captures']),report['place'])
Path(__file__).with_name('binary.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf-8')
