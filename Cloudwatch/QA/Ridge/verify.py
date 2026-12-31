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
assert {n for n,_ in scripts}==set(baseline)|set('GreyMist Wayfinder FieldHUD League Fronts HarbourService Skyline Compass AtlasDesk SkyTerrain Siege Bastion FieldArmy FieldDesk MarchChart Marchlands WreckAtlas FrontierAtlas RangeStage Instruments EventFXService LanternAtlas VillageBook Watershed Reach VillageWorld E2Server AsterAtlas Islands Starfield Astrolabe Orders Helm Expedition CloudAudio Labels Gestures'.split())
# Studio has two different Helm modules. StarterPlayerScripts contains
# the old naval client, while ReplicatedStorage contains Reach input.
assert sum(n=='Helm' for n,_ in scripts)==2
scripts=[('LegacyHelm' if name=='Helm' and sha(data)==baseline['Helm'] else name,data) for name,data in scripts]
baseline['LegacyHelm']=baseline.pop('Helm')
assert {n for n,_ in scripts}>=set(baseline)|{'Helm'}
assert len(dict(scripts))==len(scripts)
for name,data in scripts:
 if name in baseline and name not in ('CloudAudio','CloudClient','Realm','RealmTests'):
  assert sha(data)==baseline[name],name
report={'unchangedFromE1':len(baseline)-4,'place':sha(place.read_bytes()),'count':len(scripts),'matches':{},'captures':{}}
for name,source in scripts:
 candidates=[root/d/(name+suffix) for d in ('E2','E1','R4','.','..') for suffix in ('.luau','.server.luau')]
 if name=='LegacyHelm':candidates=[root.parent/'Helm.luau']
 matches=[p for p in candidates if p.is_file() and norm(p.read_bytes())==source]
 if matches:
  report['matches'][name]=sha(source)
 else:
  assert name in baseline and name not in ('CloudAudio','CloudClient','Realm','RealmTests')
assert set('GreyMist Wayfinder FieldHUD League Fronts HarbourService Skyline Compass AtlasDesk SkyTerrain Siege Bastion FieldArmy FieldDesk MarchChart Marchlands WreckAtlas FrontierAtlas RangeStage Instruments EventFXService LanternAtlas VillageBook Watershed Reach VillageWorld E2Server AsterAtlas Islands Starfield Astrolabe Orders Helm Expedition CloudAudio Labels Gestures CloudClient CloudAudio E1Server E1Atlas SaffronView Settlement'.split())<=report['matches'].keys()
for p in sorted(Path(__file__).parent.glob('Screens/*.jpg')):
 with Image.open(p) as im:
  im.load()
  report['captures'][p.name]=im.size
with Image.open(root/'E2'/'Aster.png') as im:
 im.load()
 assert im.size==(1400,640)
atlas=json.loads((root/'E2'/'Aster.json').read_bytes())
atlas.update(json.loads((root/'E2'/'Crown'/'Crown.json').read_bytes()))
atlas.update(json.loads((root/'E2'/'Ridge'/'Ridge.json').read_bytes()))
compressed=re.search(rb'fromstring\("([^"]+)"\)',dict(scripts)['AsterAtlas'])[1]
assert json.loads(zstandard.ZstdDecompressor().decompress(base64.b64decode(compressed)))==atlas
assert len(atlas)==45
ruins=json.loads((root/'E2'/'Ridge'/'Wrecks.json').read_bytes())
packed=re.search(rb'fromstring\("([^"]+)"\)',dict(scripts)['WreckAtlas'])[1]
assert json.loads(zstandard.ZstdDecompressor().decompress(base64.b64decode(packed)))==ruins
assert len(ruins)==15 and all(k.startswith("Wreck") and k[5:] in atlas for k in ruins)
atlas.update(ruins)
frontier=json.loads((root/'E2'/'Ridge'/'Frontier.json').read_bytes())
frontier.update(json.loads((root/'E2'/'Ridge'/'PassageModels.json').read_bytes()))
frontier.update(json.loads((root/'E2'/'Ridge'/'FieldService.json').read_bytes()))
frontier.update(json.loads((root/'E2'/'Ridge'/'Bastion.json').read_bytes()))
for name in ('Regalia','Biomes'):
 frontier.update(json.loads((root/'E2'/'Ridge'/(name+'.json')).read_bytes()))
 assert (root/'E2'/'Ridge'/(name+'.blend')).stat().st_size>70000
 with Image.open(root/'E2'/'Ridge'/(name+'.png')) as im: im.verify()
assert all(k+'_Focus' in frontier for k in ('BastionGate','IronGate','GateGap','WallSpan','WallTurn','Vigil','Prism','Ram','SnarePad'))
assert (root/'E2'/'Ridge'/'Bastion.blend').stat().st_size>100000
with Image.open(root/'E2'/'Ridge'/'Bastion.png') as sheet:
 sheet.load()
 assert sheet.size==(1500,1170)
assert all((root/'Interface'/f'{n}.svg').exists() for n in ('EastGate','Garrison','Rebuild'))
assert all(k+'_Focus' in frontier for k in ('Infirmary','BayActive','BayClosed','RailBattery','Lancer','Pavise','FieldRifle','Kestrel','SignalTower'))
with Image.open(root/'E2'/'Ridge'/'FieldService.png') as sheet:
 sheet.load()
 assert sheet.size==(1500,1170)
assert (root/'E2'/'Ridge'/'FieldService.blend').stat().st_size>100000
assert all((root/'Interface'/f'{n}.svg').exists() for n in ('Care','Exchange','FieldArmy'))
packed=re.search(rb'fromstring\("([^"]+)"\)',dict(scripts)['FrontierAtlas'])[1]
assert json.loads(zstandard.ZstdDecompressor().decompress(base64.b64decode(packed)))==frontier
assert len(frontier)==53
assert all(k+'_Focus' in frontier for k in ['Granary','TimberMill','TerraceFarm','Wharf','LogCart','MintHall'])
# Keep the chart on the three-dimensional battlefield surface path.
chart=dict(scripts)['MarchChart']
assert b'ViewportFrame' not in chart and b'PartType.Ball' not in chart
assert all(k in chart for k in (b'Stage.finish',b'"Mist"',b'"Alpine"',b'board.scene'))
for name,code in scripts:
 if name=='VillageWorld':code=code.split(b'-- Only this compatibility path')[0]+code.split(b'assert(record.mini==mini')[1]
 assert not re.search(rb'\bgems?\b',code,re.I),name
for f in (root/'Interface').iterdir():
 if f.suffix in {'.svg','.json','.js'}:assert not re.search(rb'\bgems?\b',f.read_bytes(),re.I),f
atlas.update(frontier)
assert b'CharacterAutoLoads=false' in dict(scripts)['E2Server']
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
latest=json.loads(Path(__file__).with_name('current.json').read_bytes())['release']
if latest in ('Mira','E4','E5','Harbour','Guide'):
 # Keep the historical regional tests separate from this guided campaign.
 qa.update(json.loads(Path(__file__).with_name('E3-Region.json').read_bytes()))
 guide=json.loads(Path(__file__).with_name('Mira.json').read_bytes())
 sessions=guide['guideRuns']
 assert len(sessions)==5 and sessions[0]['start']['info']['Revision']==0
 for idx,session in enumerate(sessions):
  assert session['run']==idx+1 and not any(session['err'])
  assert session['avatar']['absent'] and not session['avatar']['auto']
  assert session['check']['revision']==session['end']['info']['Revision']
  if idx:
   prev=sessions[idx-1]['end']
   assert (prev['info']['Revision'],prev['path'])==(session['start']['info']['Revision'],session['start']['path'])
 assert sessions[-1]['check']['era']==3 and sessions[-1]['check']['crowns']==2
 assert not sessions[-1]['end']['arrow']
 local_turn=guide['localTurn3']
 assert local_turn['turn']=='3/8' and local_turn['arrow'] and local_turn['available']
 assert local_turn['info']['LessonIsland']==1 and local_turn['path']=='Card.End'
 assert [s['check']['revision'] for s in sessions]==[3,8,21,23,36]
 assert len(guide['interactions'])==76
 assert {row['revision'] for row in guide['interactions']}==set(range(36))
 seen=set()
 for row in guide['interactions']:
  assert row['arrow'] and row['available'] and row['path'] and not row['clipped']
  seen.add((row['island'],row['phase']))
 for phase in (1,2,3,4,5,6,7,8,9,10,11,17,18):assert (1,phase) in seen
 for phase in (1,2,11,12,13,15,17,18):assert (2,phase) in seen
 assert guide['simulation']['seeds']==100 and guide['simulation']['victories']==200
 assert guide['migration']['rejected']==2 and guide['migration']['migrated']
 assert not guide['navigation']['paused']['arrow'] and guide['navigation']['resumed']['arrow']
 for name,idx in [('earlyEnd',0),('wrongOrders',1),('wrongArmy',3)]:
  record=guide['navigation'][name]
  assert record['info']['Correction'] and record['arrow']
  start=sessions[idx]['start']
  assert (record['info']['Revision'],record['path'])==(start['info']['Revision'],start['path'])
qa.update(json.loads(Path(__file__).with_name(latest+'.json').read_bytes()))
if latest=='Guide':
 assert qa['terrain']['Outcome']=='PASS' and qa['terrain']['Seeds']==1000
 assert qa['terrain']['Tiles']==1212500
 assert qa['rules']['checks']>=396 and qa['rules']['captures']==4 and qa['rules']['upgrades']==40
 assert [qa['rules']['sizes'][str(i)] for i in range(1,5)]==[15,20,25,60]
 assert qa['campaign']['checks']>=329 and qa['classic']==80 and qa['legacy']['activeWins']==5
 assert qa['ratingProbe']==dict(rankScore=40,verified=40,wins=1,games=1)
 assert qa['wrongTarget']['info']['GuideStep']==1 and qa['wrongTarget']['arrow']
 assert qa['farm']['receipt']=='Farm built'
 assert qa['credits']=='UNKN0WN_7964'
 assert qa['taskOrder']==sorted(qa['taskOrder'],key=['raise','build','research','train','unit'].index)
 assert len(set(qa['taskOrder']))==5
 assert any(k.startswith('Full_') for k in qa['storage'][-1])
 assert len(qa['runs'])>=5
 for row in qa['runs']:
  assert not row['client']['notes'] and not row['server'] and row['save']['valid'] and not row['save']['avatar']
  assert row['name']+'.jpg' in report['captures']
  for track in ('March','Sky','Tension'):
   assert row['audio'][track]=={'1':True,'2':1}
 assert [r['client']['info']['MapSize'] for r in qa['runs'][:4]]==[15,20,25,60]
 assert qa['runs'][3]['save']['revision']<qa['runs'][4]['save']['revision']==qa['rejoined']['revision']
 assert qa['runs'][4]['save']==qa['rejoined']
 assert qa['preferences'][0]==qa['preferences'][1] and qa['preferences'][1]['clean']
 assert qa['preferences'][1]['collectOff'] and qa['preferences'][1]['studyOff']
 assert [x[0] for x in qa['tutorial']]==list(range(1,16))
 assert 'Drill' in qa['research'] and 'Locked' in qa['locked']['Pikeman']
 assert 'Locked' not in qa['unlocked']['Pikeman'] and 'Locked' in qa['unlocked']['Seraph']
 assert 'move AND attack' in qa['trained']['receipt']
 assert qa['storage'][-1]['stone']=='12/12' and qa['expanded']['stone'].endswith('/24')
 assert sorted(x['size'] for x in qa['multiplayer'])==[15,20,25,60,60]
 for test in qa['multiplayer']:
  assert test['Finished'] and test['Report'].count(' true ')==2
  assert 'won +40' in test['Report'] and 'verified protection' in test['Report']
 assert len(qa['finalSuites'])==5
 for checks in qa['finalSuites']:
  assert checks['rules6']>=738 and checks['features']>=363 and checks['legacy']==5
  assert checks['RealmTests']==80 and checks['checks8']>=146 and checks['breachtest']>=418
  assert checks['save']==qa['rejoined']
if latest=='Harbour':
 assert qa["terrain"]["Outcome"]=="PASS" and qa["terrain"]["Seeds"]==1000
 assert qa["rules"]["checks"]>=367 and qa["rules"]["captures"]==4 and qa['rules']['upgrades']==40
 assert qa["current"]["level"] and qa["current"]["moved"]>0
 assert qa["ratingProbe"]==dict(rankScore=40,verified=40,wins=1,games=1)
 assert qa["duel"]["ok"] and "won +40" in qa["duel"]["value"]
 assert len(qa["harbourRuns"])==5
 for row in qa["harbourRuns"]:
  assert not row["client"]["notes"] and not row["server"] and row["save"]["valid"] and not row["save"]["avatar"]
  assert row['name']+'.jpg' in report['captures']
  for track in ('March','Sky','Tension'):
   assert row['audio'][track]=={"1":True,"2":1}
if latest=='E5':
 runs=qa['siegeSessions']
 mix=qa['musicObservations']
 for probes in mix.values():
  for v in probes:
   tracks=v['layers']
   assert all(tracks[k]['playing'] and tracks[k]['starts']==1 for k in ('March','Sky','Tension'))
   assert max(t['at'] for t in tracks.values())-min(t['at'] for t in tracks.values())<.015
 assert mix['airRaid'][0]['layers']['Tension']['level']==0 and mix['airRaid'][-1]['layers']['Tension']['level']>0
 assert len(runs)==len(qa['steps'])==5 and [r['slot'] for r in runs]==list('AABCD')
 assert qa['siegeRules']['checks']>=418 and qa['regression']['fieldTest']['combat']==6
 assert qa['regression']['impact5']['residue']==0 and qa['regression']['impact5']['impacts']==20
 assert qa['regression']['tourTest']['victories']==200 and qa['regression']['surveytest']['accepted']==1000
 for i,row in enumerate(runs):
  assert row['run']==i+1 and row['sha']==report['place'] and row['info']['Save']=='Studio'
  assert row['before']['revision']==row['info']['Revision']<row['after']['revision']
  assert row['after']['latest']['rev']+1==row['after']['revision']==row['shots'][-1]['rev']
  assert not any(row['errors']) and row['avatar']['absent'] and not row['avatar']['auto']
  assert [k[1:] for k in qa['steps'][i].split() if k.startswith('@')]==[v['id'] for v in row['shots']]
  assert 'secret' not in row['after']['wall']
  for v in row['shots']:
   assert v['playing']['Sky'] and v['playing']['March'] and not v['clipped']
   assert v['id']+'.jpg' in report['captures'] and 'Alpine' in v['scene'] and 'Mist' in v['scene']
   assert 'WallSpan' in v['scene'] and 'WallTurn' in v['scene']
 one,two,three,four,five=runs
 assert one['after']==two['before']
 assert not one['after']['open'] and one['after']['wall']['hp']==0
 assert '4 hold' in one['shots'][1]['line'] and '1 guard' in one['shots'][1]['line']
 assert two['after']['wall']['hp']==8 and two['after']['wood']==two['before']['wood']-10
 assert two['after']['army']['1']['hp']==5
 assert two['shots'][-1]['notice']=='Gate rebuilt · 8 HP'
 assert three['after']['wall']['spent']=={'Bell':1,'Vane':1,'Cable':1}
 assert four['after']['wall']['spent']=={'Net':1} and four['after']['wall']['fused']
 assert four['after']['wood']==four['before']['wood']-3 and four['after']['wall']['hp']==14
 assert five['before']['gold']==five['before']['wood']==five['before']['stone']==0
 assert five['after']['wall']['trail'] and not five['after']['open'] and five['after']['wood']==2 and five['after']['stone']==0
if latest=='E4':
 sessions=qa['fieldSessions']
 assert len(sessions)==5 and qa['rules']['combat']==6 and qa['rules']['checks']>=260
 assert qa['regression']['tourTest']['victories']==200
 assert qa['regression']['surveytest']['accepted']==1000 and not qa['regression']['surveytest']['failures']
 assert [row['slot'] for row in sessions]==list('AABCB')
 assert len(qa['steps'])==len(sessions)
 assert qa['rules']['Repair']==qa['rules']['Discharge']=='care'
 assert qa['rules']['Expiry']=='lost'
 for i in (0,3,8):
  assert qa['rules'][f'replacements{i}']==dict(active=12+i,recovered=5,lost=3)
 for i,row in enumerate(sessions,1):
  assert row['run']==i and row['sha']==report['place'] and row['info']['Save']=='Studio'
  assert row['before']['revision']==row['info']['Revision']<row['after']['revision']
  assert row['after']['revision']==row['shots'][-1]['rev']
  assert not any(row['errors']) and row['avatar']['absent']
  assert [k[1:] for k in qa['steps'][i-1].split() if k.startswith('@')]==[v['id'] for v in row['shots']]
  # The request carries the expected revision before the order was accepted.
  assert row['after']['latest']['rev']+1==row['after']['revision']
  for v in row['shots']:
   assert v['playing']['Sky'] and v['playing']['March'] and not v['clipped']
   assert v['id']+'.jpg' in report['captures'] and 'Alpine' in v['scene'] and 'Mist' in v['scene']
 one,two,three,four,five=sessions
 assert one['after']==two['before'] and three['after']==five['before']
 assert one['after']['corps']['men']['2']['move']==0
 assert one['after']['gold']==146 and one['after']['corps']['men']['2']['role']=='Rider'
 assert two['shots'][0]['line'].startswith('Hit 5 · reply 5 · HP after 5 / 5')
 assert 'Dealt 5 · received 5 · 5 HP' in two['after']['corps']['history'].values()
 assert three['before']['corps']==four['before']['corps']
 assert three['after']['wood']==0 and four['after']['wood']==2
 assert three['after']['turn']==four['after']['turn']==14
 assert three['after']['corps']['men']['2']['state']=='care' and three['after']['corps']['men']['2']['due']==16
 loss=four['after']['corps']['men']['2']
 assert loss['state']=='lost' and loss['fell']==12 and loss['lostAt']==14
 rider=five['after']['corps']['men']['2']
 assert rider['state']=='active' and rider['xp']==4 and not rider['ready']
assert len(qa['tests'])>=5
if latest in ('E3-Region','Mira','E4','E5','Harbour','Guide'):
 first,second,third,fourth,fifth=qa['tests']
 assert first['save']['wood']==4 and first['save']['route']['cart']['qty']==6
 assert not first['save']['route']['open'] and second['before']['route']['cart']==first['save']['route']['cart']
 assert first['save']['turn']==second['save']['turn']==2 and second['save']['wood']==10 and not second['save']['route'].get('cart')
 assert second['save']['route']['region']['bank']['gold']==1 and third['save']['route']['region']['consumed']==10
 assert fourth['save']['wood']==3 and fifth['save']['route']['cart']['port']
 for row in qa['tests']:
  assert row['trade']['checks']==20 and row['regtest']['migration'] and row['regtest']['checks']==72
  assert row['surveytest']['accepted']==1000 and row['surveytest']['rejected']==0
  assert row['save']['diamonds']==3
  for step in row['steps']:
   sc=step['scene']
   assert not step['ui']['clipped'] and sc['labels']['diamonds']
   assert all(sc['audio'][k]['playing'] for k in ('Sky','March'))
   if sc['mode']=='Crossing':
    assert all(sc['surface'][key] for key in ('Mist','Alpine','TerraceFarm','Granary','Wharf','TimberMill'))
    assert sc['counts']['Slate']>50 and sc['counts']['Glass']>0
if latest=='E3-Passage':
 sessions={r['session']:r for r in qa['tests']}
 before=sessions[8]['save']
 after=sessions[9]['save']
 assert before['wood']==4 and before['route']['cart']['qty']==6 and not before['route']['open']
 assert before['turn']==after['turn']==7 and after['wood']==10 and not after['route'].get('cart')
 assert sessions[10]['save']['wood']==10 and sessions[14]['save']['route']['cart']['port']
 for i in range(7,15):assert sessions[i]['trade']['checks']==20
for i,row in enumerate(qa['tests']):
 assert not row['errors'] and row['avatar']['absent'] and row['features']['checks']==327 and row['legacy']['activeWins']==5 and row['guidance']['checks']>=30
 assert row['play']['info']['Save']=='Studio'
 if i:assert row['play']['info']['Revision']==qa['tests'][i-1]['save']['revision']
assert qa['localPlaceSHA256']==report['place']
parity=[qa['localSources'],qa['connectedSources'],qa['afterTesting']]
assert parity[0]==parity[1]==parity[2]
for name,expected in parity[0].items():
 data=dict(scripts)[name]
 checksum=0
 for byte in data:checksum=(31*checksum+byte)&0xffffffff
 assert f'{len(data)}.{checksum}'==expected,name
t=qa['playtests']
assert qa['recovery']['visible'] and qa['recovery']['recovered']
assert qa['recovery']['drift']<0.01
motion=json.loads((root/'E2'/'Ridge'/'Motion.json').read_bytes())
assert len(motion)==37 and json.loads(re.search(rb'JSONDecode\(\[==\[(.*?)\]==\]\)',dict(scripts)['EventFXService'])[1])==motion
for i in range(1,14):
 assert t[f'features{i}']['checks']==327 and t[f'features{i}']['studies']==30
 assert t[f'legacy{i}']['activeWins']==5 and t[f'legacy{i}']['studies']==15
 if i>=5:
  new=t[f'guidance{i}']
  assert new['checks']>=30 and new['legacyCart'] and new['crewRefund']
 av=t[f'avatar{i}']
 assert av['absent'] and not av['model'] and not av['auto'] and av['uptime']>=5
 view=t[f'visual{i}']
 assert not view['character'] and not view['healthUI'] and view['bars']>=1
 v=t[f'play{i}']['info']
 assert v['Save']=='Studio' and not t[f'errors{i}']
 assert v['Revision']==(t[f'save{i-1}']['revision'] if i>1 else 0)
 assert t[f'save{i}']['revision']>v['Revision']
d=qa['device']
for name,step,rev in [('MissTurn',1,0),('MissBeacon',2,0),('MissResearch',4,1),('MissBuild',7,3),('MissCart',10,6)]:
 cue=d[name]['info']
 assert cue['Revision']==rev and cue['LessonStep']==step and cue['Correction'] and d[name]['arrow']
assert t['save1']['study']=='Forestry' and t['play2']['info']['LessonStep']==5
assert t['save2']['field']['crew']['3']['i']==2142 and t['play3']['info']['LessonStep']==9
# The archived test ended at the cart. Mira now continues to food and defense.
assert d['InstantGold']['info']['Revision']==7 and not d['InstantGold']['arrow']
if latest in ('Mira','E4','E5','Harbour','Guide'):assert guide['interactions'][16]['phase']==11 and guide['interactions'][16]['revision']==7
assert 'Storehouse' in d['NeedStore']['line'] and 'stone' in d['NeedStore']['line']
assert t['save3']['queues']['1']['kind']=='Store' and t['save4']['store']
assert t['save5']['stone']==5 and t['save8']['stone']==8 and t['save8']['wood']==8
assert t['save8']['turn']==t['save7']['turn'] and not t['save8']['queues']
assert '0/3 free' in d['ArmyLimit']['line'] and '2/5 free' in d['PostSlots']['line'] and 'No exit' in d['PostSlots']['line']
assert t['visual8']['Works10'].endswith('Barracks_Focus') and t['visual8']['Works11'].endswith('Outpost_Focus')
assert t['save12']['result']=='Victory' and t['save13']['era']==2 and t['save13']['crowns']==1
assert t['save13']['tech']['Forestry'] and not t['save13']['field']['crew']
assert qa['wrecks']['burning']==21 and qa['wrecks']['raid'] and qa['wrecks']['still']
assert len(parity[0])==(39 if latest=='Guide' else 33 if latest=="Harbour" else 26 if latest=="E5" else 24 if latest=='E4' else 22)
with Image.open(root/'LookDev'/'FirstLight.png') as im:
 im.load()
 assert im.size==(1360,864)
assert (root/'LookDev'/'FirstLight.blend').stat().st_size>500000
assert all((root/'Interface'/f'{key}.svg').exists() for key in ['Tasks','Queue','Mira'])
probe=qa['audioLocal']['stats']
assert probe['AudioStalls']==probe['Stops']==probe['MissingScenes']==0 and probe['Wraps']>=2
assert probe['Samples']>1000 and probe['MeanFPS']>=30
assert all(v['clipped']=='' for v in qa['device'].values())
assert sum(n.startswith('Flow') for n in report['audioSeconds'])==39
assert qa['audioLocal']['loaded']['1']==qa['audioLocal']['loaded']['2']==71
print('Direct source matches',len(report['matches']),'of',len(scripts),'including all redesign scripts. E1 comparison',report['unchangedFromE1'],'Captures',len(report['captures']),report['place'])
Path(__file__).with_name('binary.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf-8')
