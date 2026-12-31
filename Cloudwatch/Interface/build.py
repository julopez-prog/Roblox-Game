"""Build editable local Figma assets from the same art and tokens used by Studio."""
from pathlib import Path
import json, re, html, math
import numpy as np
from xml.etree import ElementTree as ET
out=Path(__file__).resolve().parent
src=out.parent/'E2'
read=lambda p:json.loads(p.read_bytes())
D=read(out/'design.json')
assert json.loads(re.search(r'JSONDecode\(\[==\[(.*?)\]==\]\)',(src/'Astrolabe.luau').read_text(encoding='utf8'))[1])==D
models=read(src/'Aster.json') | read(src/'Crown'/'Crown.json')
K=D['palette']
ink,gold,mint,faint=map(K.get,['ink','gold','mint','faint'])
models.update(read(src/'Ridge'/'Ridge.json'))
models.update(read(src/'Ridge'/'Frontier.json'))
models.update(read(src/'Ridge'/'Wrecks.json'))
models.update(read(src/'Ridge'/'PassageModels.json'))
models.update(read(src/'Ridge'/'FieldService.json'))
models.update(read(src/'Ridge'/'Bastion.json'))
models.update(read(src/'Ridge'/'Biomes.json'))
models.update(read(src/'Ridge'/'Regalia.json'))
boards=[]
def unit(v):
 return np.asarray(v)/np.linalg.norm(v)
eye=unit([.48,-1,.59])
across=unit([1,.48,0])
basis=np.array([across,-np.cross(eye,across),eye])
light=unit([-.6,-.75,1.5])
def rect(x,y,w,h,fill,line,r=10):
 g.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="#{fill}" stroke="#{line}" stroke-width="1.8"/>')
def label(s,x,y,sz,c):
 text.append(dict(value=s,x=x,y=y,size=sz,color=c))
def medal(name,x,y,d,c):
 g.append(f'<g id="{name}"><circle cx="{x}" cy="{y}" r="{d/2}" fill="#112842" stroke="#{c}" stroke-width="2"/>')
 g.append(f'<circle cx="{x}" cy="{y}" r="{d/2-6}" fill="#12253D" stroke="#254562"/>')
 tris=[]
 for verts,indices,colors,_ in models[name+'_Focus'][1].values():
  v=np.reshape(verts,(-1,3))
  for a,b,h,p in np.reshape(indices,(-1,4)):
   points=v[[a,b,h]]
   n=np.cross(points[1]-points[0],points[2]-points[0])
   if np.dot(n,eye)<=0: continue
   rgb=np.frombuffer(bytes.fromhex(colors[p]),dtype=np.uint8)
   color=np.clip(rgb*(.69+.4*max(0,np.dot(unit(n),light))),0,255).astype('u1').tobytes().hex()
   tris.append((points@basis.T,color))
 assert tris,name
 a=np.vstack([t[:,:2] for t,_ in tris])
 center=(a.min(axis=0)+a.max(axis=0))/2
 scale=.82*d/np.ptp(a,axis=0).max()
 for t,color in sorted(tris,key=lambda item:item[0][:,2].mean()):
  pt=(t[:,:2]-center)*scale+[x,y]
  values=" ".join(f"{u:.2f},{v:.2f}" for u,v in pt)
  g.append(f'<polygon fill="#{color}" stroke="#{color}" stroke-width=".32" points="{values}"/>')
 g.append('</g>')
for i,(key,title,_) in enumerate(D['panels']+[['Instruments','RIDGELINE',''],['Yards','PRODUCTION YARDS',''],['Ownership','CONTROL OF THE GOLD MINE',''],['Wheel','RESEARCH   /   FIELD TRADES',''],['Train','MILITARY BASE   /   TRAIN',''],['Field','FIELD STRUCTURES',''],['Tasks','TASKS   /   AVAILABLE NOW',''],['Queue','WORK QUEUE   /   RESERVATIONS',''],['Mira','MIRA   /   ONE STEP AT A TIME',''],['Crossing','IRIS   /   TIMBER ROAD',''],['Vaults','IRIS   /   TREASURY',''],['Routes','REGIONAL ECONOMY',''],['FieldArmy','IRIS   /   FIELD ARMY',''],['Exchange','TACTICAL FORECAST',''],['Care','HOSPITAL   /   RESCUE CLOCK',''],['EastGate','SAFFRON   /   EAST GATE',''],['Garrison','RAINVALE   /   GARRISON',''],['Rebuild','PALACE CREW   /   REPAIRS',''],['Skyport','CLOUDMARCH   /   PLAY',''],['NewWorld','WORLD   /   TINY',''],['Leagues','SEASON LEAGUES   /   RATING','']]):
 text=[]
 g=['<svg xmlns="http://www.w3.org/2000/svg" width="920" height="520" viewBox="0 0 920 520">']
 rect(1,1,918,518,ink,K['line'],18)
 if i!=3:label(title,460,50,24,gold)
 if i<3:label(['0 of 5 islands secured','Sun gold','Saffron   /   0 ascents'][i],460,92,15,mint)
 if i==0:
  spots=[(u*920,v*520) for u,v in D['waypoints']]
  for (u,v),(a,b) in zip(spots,spots[1:]):
   g.append(f'<line x1="{u}" y1="{v}" x2="{a}" y2="{b}" stroke="#{K["line"]}" stroke-width="2"/>')
  for j,(x,y) in enumerate(spots):
   c=faint if j else gold
   medal('Haven'+str(j+1),x,y,136,c)
   label(D['names'][j],x,y+90,15,c)
  label('Watch captain   /   Fir Gate',460,473,16,gold)
 elif i==1:
  for j,name in enumerate(('SunwardGuard','Longbow','Seraph')):
   x=920*(j+.5)/3
   c=D['trim'][j]
   medal(name,x,255,211,c)
   rect(x-129,380,258,48,K['tile'],c)
   label(D['standards'][j],x,404,16,K['paper'])
 elif i==3:
  J=D['instruments']
  rect(19,20,882,62,J['glass'],J['bezel'],5)
  for k,tag in enumerate(J['gauges']):
   x=78+k*113
   label(tag,x,38,10,J['bezel'])
   label(['1 / 8','12','2 / 8','2 / 8','0','0','5'][k],x,59,16,K['paper'])
   g.append(f'<polygon points="{x-42},41 {x-34},49 {x-42},57 {x-50},49" fill="#{J["bezel"]}"/>')
   rect(x+52,32,1,36,J['shade'],J['shade'],0)
  rect(819,26,77,50,K['tile'],K['line'],4);label('Menu',858,51,14,K['paper'])
  rect(19,98,96,48,K['tile'],K['line'],4);label('Orders',67,122,15,K['paper'])
  rect(19,152,96,48,K['tile'],K['line'],4);label('Tasks',67,176,15,K['paper'])
  rect(158,98,404,45,J['glass'],J['bezel'],4)
  label('Island 1  ·  Beacon by 5 or −5 HP/turn',360,115,14,gold)
  for k in range(8):rect(172+k*47,133,41,2,gold if k==0 else J['shade'],J['shade'],0)
  for k,(asset,tag) in enumerate([('Timber1','Woodcutters'),('Aureole','Palace'),('Market','Market'),('Palisade','Wall'),('TerraceFarm','Farm'),('Bore1','Quarry')]):
   x=109+(k%3)*184
   y=250+(k//3)*135
   medal(asset,x,y,114,gold if k==0 else K['line'])
   label(tag,x,y+69,13,K['paper'])
  rect(601,158,298,263,K['card'],J['bezel'],6)
  medal('Timber1',648,202,64,gold)
  label('FIELD REPORT',771,187,10,mint);label('Woodcutters · Lv. 1',783,215,18,K['paper'])
  label('6/6 HP   ·   4 wood per cut',750,257,14,K['faint'])
  rect(615,283,130,52,J['key'],gold,5);label('Hire · 2 gold',680,309,16,ink)
  rect(755,283,130,52,K['tile'],J['bezel'],5);label('Walls',820,309,15,K['paper'])
  for k,t in enumerate(['Back','End turn']):
   rect(615+k*140,348,130,52,K['tile'],J['bezel'],5);label(t,680+k*140,374,15,K['paper'])
  label('Mira   ·   Tap the woodcutters to hire a worker.',460,486,14,mint)
 elif i==4:
  for j,trade in enumerate(['Aurum','Facet','Timber','Arc','Bore']):
   x=100+180*j
   label(['Gold mine','Diamond mine','Woodcutter','Welder','Quarry'][j],x,91,16,K['paper'])
   for t in [1,2,3]:
    medal(trade+str(t),x,33+134*t,104,[K['faint'],mint,gold][t-1])
    label('LEVEL '+str(t),x,97+134*t,10,[K['faint'],mint,gold][t-1])
 elif i==5:
  for j,(keyname,c,title2,desc) in enumerate([('Aurum2','40AAFF','Owned','Produces gold'),('Aurum2','FF453E','Captured','Production paused'),('WreckAurum2','FF453E','Destroyed','Clear rivals to rebuild')]):
   x=168+292*j
   rect(x-132,95,264,335,'0E243C',c,14)
   label(title2,x,131,20,c)
   medal(keyname,x,244,160,c)
   rect(x-93,344,186,9,'081931','68C5FF',2)
   if j<2:rect(x-92,345,92*(2-j),7,'2D9CFF','2D9CFF',1)
   label(str(6-j*3)+' / 6 HP',x,373,14,K['paper'])
   label(desc,x,402,14,K['paper'])
  label('Shield the village or move a soldier onto the site.',460,469,16,mint)
 elif i==6:
  for r in [78,133,188,208]:
   g.append(f'<circle cx="460" cy="286" r="{r}" fill="none" stroke="#3D6F81" stroke-width="1.5"/>')
  for j,(study,model) in enumerate([["Hunting","Yak"],["Riding","Rider"],["Drill","SunwardGuard"],["Wind","Falconer"],["Mail","Warden"],["Ballista","Longbow"],["Geology","Lode"],["Lore","Waylight"],["Bond","Seraph"],["Resonance","Opal"],["Engineering","Barracks"],["Bulwark","Palisade"],["Mining","Alpine"],["Minting","Foundry"],["Power","Arc1"],["Kiln","Bore1"],["Air","Pikeman"],["Masonry","Outpost"],["Prospect","Aurum1"],["Trade","Market"],["Banking","Storehouse"],["Vault","Aurum2"],["Charters","Haven1"],["Dispatch","Aurum3"],["Forestry","Forestbank"],["Tools","Timber1"],["Mechanization","Timber3"],["Coppice","Lodge"],["Granary",'TerraceFarm'],["Automatic","Timber2"]]):
   ring=j%6
   a=math.radians(j//6*72-90+[0,-18,18,-24,0,24][ring])
   radius=[.155,.305,.305,.45,.45,.45][ring]
   x=460+math.cos(a)*radius*675
   y=282+math.sin(a)*radius*438
   asset={'Yak':'Lodge','Rider':'SunwardGuard','Foundry':'Arc2','Storehouse':'Granary'}.get(model,model)
   c=gold if study=='Forestry' else mint if ring==0 else faint
   medal(asset,x,y-5,31,c)
   label(study,x,y+18,10,c)
  medal('Waylight',460,280,58,gold)
  label('Select a trade',98,217,16,mint)
  label('Study for 1 turn',98,243,13,faint)
  label('Place a worksite',98,264,13,faint)
  label('Hire a worker',98,285,13,faint)
  label('Move and work',98,306,13,faint)
 elif i==7:
  for j,(kind,model) in enumerate([('Guard','SunwardGuard'),('Archer','Longbow'),('Pikeman','Pikeman'),('Rider','Lancer'),('Warden','Warden'),('Falconer','Falconer'),('Seraph','Seraph')]):
   x,y=133+218*(j%4)+(109 if j>=4 else 0),174+157*(j//4)
   c=gold if j<2 else faint
   rect(x-103,y-65,206,137,'112B3D',c)
   medal(model,x-52,y,83,c)
   label(kind,x+44,y-14,16,c)
   label('1 slot · 4 gold' if j<2 else 'Base Lv. '+str(2 if j<5 else 3),x+44,y+16,12,faint)
  label('1 / 3 slots used    ·    1 per troop    ·    Spend 1 diamond if gold is short',460,462,16,mint)
 elif i==8:
  for j,(kind,model,sub) in enumerate([('Hunting lodge','Lodge','Hire a hunter'),('Woodcutters','Timber1','Hire a lumberjack'),('Farm','TerraceFarm','Collect food'),('Military base','Barracks','Train troops'),('Army outpost','Outpost','Heal and support'),('Wall','Palisade','Upgrade an edge')]):
   x,y=172+288*(j%3),175+193*(j//3)
   medal(model,x,y-13,127,gold)
   label(kind,x,y+69,17,K['paper'])
   label(sub,x,y+91,14,mint)
 elif i==9:
  rect(42,107,134,52,K['tile'],K['line'],5);label('Orders',109,133,16,K['paper'])
  rect(42,169,134,52,gold,gold,5);label('Tasks',109,195,16,ink)
  rect(40,261,143,62,'962438','FF8B80',6);label('WOOD  12/12',111,292,14,K['paper'])
  for j,(asset,action,sub) in enumerate([('Aurum2','Upgrade gold mine','4 gold, 2 wood, 2 stone'),('TerraceFarm','Place farm','3 gold, 2 wood'),('Outpost','Research Drill','6 gold'),('SunwardGuard','Train guard','4 gold  ·  10 HP')]):
   x=230;y=86+j*84
   rect(x,y,622,76,K['card'],K['line'],7)
   medal(asset,x+54,y+38,60,gold)
   label(action,x+228,y+38,18,K['paper']);label(sub,x+469,y+38,14,mint)
  label('Supplies collect automatically. Spend wood to make room.',510,460,16,gold)
 elif i==10:
  for j,(asset,tag,head,lines,cta) in enumerate([
    ('Aureole','WHAT YOU NEED','Palace 2',['Cost 12 wood, 6 stone.','Wood 8/8. Need 4 more.','Increase the storage limit.'],'Build Storehouse'),
    ('Granary','0/1 CREWS FREE','Storehouse',['1 turn left.','End turn to finish work.','Cancel to return 4 gold, 6 wood.'],'Cancel job?'),
    ('Longbow','1 SLOT PER TROOP','Archer',['7 HP, 3 damage, 3 range.','0 of 3 army slots free.','Outpost adds 2 slots.'],'Outpost · 2 gold')]):
   x=167+293*j
   rect(x-136,91,272,377,K['card'],K['line'],6)
   label(tag,x,119,13,mint);medal(asset,x,194,105,gold);label(head,x,268,21,K['paper'])
   for row,t in enumerate(lines):label(t,x,309+row*25,13,faint)
   rect(x-111,389,222,49,K['tile'],gold,6);label(cta,x,414,16,gold)
 elif i==23:
  for j,(name,score) in enumerate(zip(['Driftwood','Bronze','Slate','Sunbrass','Prism','Vanguard','Sovereign','Mythos'],['0','400','800','1,400','2,000','2,600','3,200','4,000 + top 500'])):
   x=148+j%4*209;y=150+j//4*195
   medal('Insignia'+str(j+1),x,y,117,gold)
   label(name,x,y+78,17,gold)
   label(score,x,y+99,14,mint)
 elif i in (15,16,17,18,19,20,21,22):
  rows=[
   ('18 active   +   2 booked   /   20 spaces',[('Pavise','Defender','2 slots   /   8 gold'),('Lancer','Rider','2 slots   /   9 gold'),('FieldRifle','Rifle','2 slots   /   14 gold')],'Rider #08 is booked. Upgrade the outpost to recruit again.','Field roster','Inspect outpost'),
   ('Iris road   /   clear line   /   range 1',[('SunwardGuard','Warrior #04','10 → 5 HP'),('Pavise','Exchange','5 hit   /   5 reply'),('Harrier','Rival warrior','10 → 5 HP')],'One Palace bed is open. A fallen soldier risks permanent loss.','Retreat','Strike'),
   ('World turn 14   /   last rescue turn',[('BayClosed','Damaged bay','1 of 1 beds used'),('Infirmary','Repair bay','2 wood   /   1 turn'),('BayActive','Admitted','Out on turn 16')],'Finish repairs before the rescue check. Patients already in care stay.','View patients','Repair bay'),
   ('Timber buys two turns against a battering ram',[('BastionGate','Timber gate','8 HP   /   two hits'),('IronGate','Stone gate','14 HP   /   three hits'),('Ram','Siege ram','5 damage per hit')],'Six stone buys an extra turn to protect the ward.','Keep timber','Upgrade gate'),
   ('Round 2 of 3   /   one order per soldier',[('Vigil','Twin towers','3 each   /   turn'),('Pavise','Hold the gate','4 soldiers'),('Infirmary','Guard ward','Warrior #01')],'Warrior #01 will protect the patients and leave the gate formation.','Undo guard','Resolve turn'),
   ('Bridge cut   /   no outside supplies',[('GateGap','Salvage','2 wood   /   once'),('WallTurn','Patch trail','Costs 2 stone'),('BastionGate','Rebuild gate','Costs 10 wood')],'Use the side path to the ward. Salvage enough timber for one bay.','Inspect ward','Send crew'),
   ('Islands 1 + 2 secured',[('Aureole','Continue · Island 3','Turn 17'),('SunwardGuard','New game','Dominion or Sandbox'),('Alpine','Campaign','See the five islands')],'Your campaign stays saved during a skirmish.','Settings','Continue · Island 3'),
   ('Tiny   /   15 × 15   /   5 villages   /   100 turns',[('Aurum2','Gold mine · Lv 2','4 gold per turn'),('StoneSpan','Crossing','Reach the east bank'),('Bore1','Rock extractor','2 stone per turn')],'Break the palace, then occupy the ruins to claim the village.','World','End turn')]
  sub,cards,hint,left,right=rows[i-15];label(sub,460,96,17,mint)
  for j,(asset,tag,detail) in enumerate(cards):
   x=181+279*j
   rect(x-125,131,250,211,K['card'],K['line'])
   medal(asset,x,210,119,gold)
   label(tag,x,286,18,gold);label(detail,x,316,15,K['paper'])
  label(hint,460,374,15,K['paper'])
  for j,tag in enumerate([left,right]):
   x=264+j*392
   rect(x-172,409,344,66,gold if j else K['tile'],K['line'])
   label(tag,x,442,18,ink if j else mint)
 elif i in (13,14):
  label('World turn 3     /     '+('Gold is shared only after deposit' if i==13 else 'Iris to Saffron     •     direct road'),460,93,17,mint)
  cards=[('Aureole','Saffron','4 gold'),('MintHall','Bank','8 gold'),('Haven2','Iris','3 gold')] if i==13 else [('LogCart','Cart  01','6 wood in transit'),('Wharf','Port detour','2 extra turns'),('Arc2','Forge','2 ore → 2 gold')]
  for j,(asset,tag,detail) in enumerate(cards):
   x=180+280*j
   rect(x-130,126,260,245,K['tile'],K['line'])
   medal(asset,x,217,151,gold)
   label(tag,x,315,21,gold)
   label(detail,x,346,16,K['paper'])
  rect(50,390,820,87,K['card'],K['line'])
  label('Upgrade Iris   /   10 gold' if i==13 else 'Dispatch   /   6 wood held for Iris',460,420,18,gold)
  label('Pay 3 at Iris and 7 from the bank. The bank will have 1 left.' if i==13 else 'Automatic orders pause at a closed bridge or a full Storehouse.',460,449,16,mint)
 elif i==12:
  label('Turn 7     /     Shipment 1     /     6 wood held at the crossing',460,95,17,mint)
  for j,(asset,tag,detail) in enumerate([('Haven2','Iris','6 wood reserved'),('Starbridge','Bridge down','Cart paused'),('Aureole','Saffron','4 of 10 wood')]):
   x=189+271*j
   medal(asset,x,210,136,gold)
   label(tag,x,304,20,gold)
   label(detail,x,335,15,K['paper'])
  for j,(tag,detail) in enumerate([('Repair bridge','2 stone'),('Port detour','+2 turns')]):
   x=282+j*356
   rect(x-157,383,314,84,K['tile'],K['line'])
   label(tag,x,410,19,gold)
   label(detail,x,443,16,mint)
 elif i==11:
  label('04 / 10     •     Forestry',460,99,17,mint)
  for j,(asset,tag) in enumerate([('Bore1','Mining'),('Forestbank','Forestry'),('Lode','Geology')]):
   x=205+j*255
   c=gold if j==1 else K['line']
   medal(asset,x,225,139,c);label(tag,x,323,19,c)
  g.append(f'<polygon points="341,208 372,225 341,242 349,225" fill="#{gold}"/>')
  rect(51,382,818,83,K['card'],K['line'],7)
  medal('SunwardGuard',104,423,65,mint)
  label('Mining won’t unlock cutting. Choose Forestry to unlock woodcutters.',489,423,15,K['paper'])
 else:
  medal('Haven1',294,270,208,gold)
  medal('Harrier',626,270,208,gold)
  label('Fir Gate    /    Watch captain',460,416,20,gold)
  label('In progress    ·    14 HP    ·    Week 2974',460,463,14,mint)
 t=[f'<text font-family="Inter,Arial,sans-serif" font-weight="700" font-size="{l["size"]}" fill="#{l["color"]}" x="{l["x"]}" y="{l["y"]+l["size"]*.35}" text-anchor="middle">{html.escape(l["value"])}</text>' for l in text]
 svg='\n'.join(g+t+['</svg>'])
 ET.fromstring(svg)
 (out/(key+'.svg')).write_bytes(svg.encode())
 boards.append(dict(title=title,art=''.join(g+['</svg>']),text=text))
code="""// Generated by build.py. No external links or remote access.
const boards = """+json.dumps(boards,ensure_ascii=False)+""";
async function main() {
  const font={family:'Inter',style:'Bold'};
  await figma.loadFontAsync(font);
  const center=figma.viewport.center;
  const sheet=figma.createFrame();
  sheet.name="Cloudmarch / Crown Passage";
  sheet.resize(2880,4430);
  sheet.x=center.x-1440; sheet.y=center.y-1115;
  sheet.fills=[{type:'SOLID',color:{r:.02,g:.045,b:.105}}];
  for(let j=0;j<boards.length;j++) {
    const b=boards[j];
    const frame=figma.createNodeFromSvg(b.art);
    sheet.appendChild(frame);
    frame.name=b.title; frame.x=32+948*(j%3); frame.y=32+548*Math.floor(j/3);
    for(const item of b.text) {
      const t=figma.createText();
      frame.appendChild(t);
      t.name=item.value; t.fontName=font; t.fontSize=item.size;
      t.characters=item.value;
      const a=item.color.match(/../g).map(s=>parseInt(s,16)/255);
      t.fills=[{type:'SOLID',color:{r:a[0],g:a[1],b:a[2]}}];
      t.x=item.x-t.width/2; t.y=item.y-t.height/2;
    }
  }
  figma.currentPage.selection=[sheet];
  figma.viewport.scrollAndZoomIntoView([sheet]);
  figma.closePlugin('Crown Passage added');
}
main().catch(e=>figma.closePlugin(String(e)));
"""
(out/'code.js').write_bytes(code.encode())
print([(b['title'],len(b['text']),b['art'].count('<polygon')) for b in boards])
