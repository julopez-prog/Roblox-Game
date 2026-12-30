from pathlib import Path
import struct, zstandard, io, hashlib, json, sys
files=Path(sys.argv[1]) if len(sys.argv)>1 else Path('release')
place=files/'Cloudwatch'/'Cloudwatch.rbxl'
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
s=scan(place)
print(len(s),[a for a,b in s])
report={'binary_sha256':sha(place.read_bytes()),'scripts':len(s),'matches':{}}
for name in ['Realm','CloudKit','Vista','CloudClient','CloudServer','RealmTests','CloudAudio']:
 p=(files/'Cloudwatch' if name in ('CloudClient','CloudAudio') else files)/(name+'.luau')
 d=norm(p.read_bytes())
 actual=[v for n,v in s if name==n]
 if actual!=[d]:print('mismatch',name,len(d),[len(b) for b in actual])
 else:report['matches'][name]=sha(d)
print(report)
assert len(report['matches'])==7
if Path('prepatch.rbxl').exists():
 a,b=scan(Path('prepatch.rbxl')),s
 from collections import Counter
 print('replaced',[n for n,v in (Counter(a)-Counter(b)).elements()],'added',[n for n,v in (Counter(b)-Counter(a)).elements()])
 assert [n for n,v in (Counter(a)-Counter(b)).elements()]==['CloudClient']
 assert sorted(n for n,v in (Counter(b)-Counter(a)).elements())==['CloudAudio','CloudClient']
Path('parity.json').write_text(json.dumps(report,indent=2))
