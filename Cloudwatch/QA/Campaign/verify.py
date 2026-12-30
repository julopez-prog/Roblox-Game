"""Run from the repository with Python, zstandard, Pillow, FFmpeg and ffprobe. Check the saved file itself."""
from pathlib import Path
import base64, re, subprocess, struct, zstandard, io, hashlib, json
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
baseline=json.loads((root/'QA'/'E2'/'baseline.json').read_bytes())
assert {n for n,_ in scripts}==set(baseline)|set('LanternAtlas VillageBook Watershed Reach VillageWorld E2Server AsterAtlas Islands Starfield Astrolabe Orders Helm Expedition CloudAudio Labels Gestures'.split())
# Studio has two different Helm modules. StarterPlayerScripts contains
# the old naval client, while ReplicatedStorage contains Reach input.
assert sum(n=='Helm' for n,_ in scripts)==2
scripts=[('LegacyHelm' if name=='Helm' and sha(data)==baseline['Helm'] else name,data) for name,data in scripts]
baseline['LegacyHelm']=baseline.pop('Helm')
assert {n for n,_ in scripts}>=set(baseline)|{'Helm'}
assert len(dict(scripts))==len(scripts)
for name,data in scripts:
 if name in baseline and name not in ('CloudAudio','CloudClient'):
  assert sha(data)==baseline[name],name
report={'unchangedFromE1':len(baseline)-2,'place':sha(place.read_bytes()),'count':len(scripts),'matches':{},'captures':{}}
for name,source in scripts:
 candidates=[root/d/(name+suffix) for d in ('E2','E1','R4','.','..') for suffix in ('.luau','.server.luau')]
 if name=='LegacyHelm':candidates=[root.parent/'Helm.luau']
 matches=[p for p in candidates if p.is_file() and norm(p.read_bytes())==source]
 if matches:
  report['matches'][name]=sha(source)
 else:
  assert name in baseline and name not in ('CloudAudio','CloudClient')
assert set('LanternAtlas VillageBook Watershed Reach VillageWorld E2Server AsterAtlas Islands Starfield Astrolabe Orders Helm Expedition CloudAudio Labels Gestures CloudClient CloudAudio E1Server E1Atlas SaffronView Settlement'.split())<=report['matches'].keys()
for p in sorted(Path(__file__).parent.glob('Screens/*.jpg')):
 with Image.open(p) as im:
  im.load()
  report['captures'][p.name]=im.size
with Image.open(root/'E2'/'Aster.png') as im:
 im.load()
 assert im.size==(1400,640)
atlas=json.loads((root/'E2'/'Aster.json').read_bytes())
atlas.update(json.loads((root/'E2'/'Crown'/'Crown.json').read_bytes()))
compressed=re.search(rb'fromstring\("([^"]+)"\)',dict(scripts)['AsterAtlas'])[1]
assert json.loads(zstandard.ZstdDecompressor().decompress(base64.b64decode(compressed)))==atlas
assert len(atlas)==23
report['audioSeconds']={}
for p in sorted((root/'Audio').glob('*.ogg')):
 secs=float(subprocess.check_output(['ffprobe','-v','error','-show_entries','format=duration','-of','csv=p=0',str(p)]))
 assert secs>0
 subprocess.run(['ffmpeg','-v','error','-xerror','-i',str(p),'-f','null','-'],check=True)
 report['audioSeconds'][p.stem]=round(secs,3)
bus=re.search(rb'local gain=\{([^}]+)\}',dict(scripts)['CloudAudio'])[1]
keys=set(re.findall(r'(\w+)=',bus.decode()))
assert len(keys)==20 and {'Flow'+k for k in keys}<=report['audioSeconds'].keys()
report['triangles']={k:v[0] for k,v in atlas.items()}
for k,(count,parts) in atlas.items():
 assert count==sum(len(v[1])//4 for v in parts.values())
assert len(report['captures'])>=5
qa=json.loads(Path(__file__).with_name('studio.json').read_bytes())
assert qa['localPlaceSHA256']==report['place']
parity=[qa['localSources'],qa['connectedSources'],qa['afterTesting']]
assert parity[0]==parity[1]==parity[2]
for name,expected in parity[0].items():
 data=dict(scripts)[name]
 checksum=0
 for byte in data:checksum=(31*checksum+byte)&0xffffffff
 assert f'{len(data)}.{checksum}'==expected,name
t=qa['playtests']
for i,r in enumerate([3,4,9,19,22],1):
 key='play'+str(i)+('Queued' if i==3 else 'Finished' if i==4 else 'Saved')
 assert t[key]['revision']==r
assert t['play1Saved']['wood']==6 and t['play1']['info']['FirstEndMs']<45000
assert t['play2']['info']['Revision']==3 and t['play2Saved']['standard']
assert t['play3']['info']['Revision']==4 and t['play3Queued']['qty']==4
assert t['play4Research']['drill'] and t['play4Caravan']['turn']==3 and t['play4Caravan']['wood']==8
assert t['play4Scores']['rows']['1']['mine'] and t['play4Scores']['rows']['1']['points']==11400
assert t['play5']['title']=='Victory' and t['play5Saved']['crest']==3 and t['emberResult']['crowns']==2
assert t['play5Scene']['loaded']==t['play5Scene']['players']==46
assert t['muted']['volume']==0 and t['unmuted']['volume']>0 and t['unmuted']['starts']==t['muted']['starts']==1
assert t['expandedModuleTests']['studies']==11 and t['expandedModuleTests']['activeWins']==5
probe=qa['audioLocal']['probe']
assert probe['stalls']==probe['stopped']==0 and probe['wraps']>=2 and probe['overlap']>=2
assert all(v['clipped']=='' for v in qa['device'].values())
assert qa['device']['End']['revision']==3 and qa['device']['portraitAfter']['mode']=='Eras'
print('Direct source matches',len(report['matches']),'of',len(scripts),'including all redesign scripts. E1 comparison',report['unchangedFromE1'],'Captures',len(report['captures']),report['place'])
Path(__file__).with_name('binary.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf-8')
