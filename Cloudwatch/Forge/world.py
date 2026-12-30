"""Blender batch. Run with Cloudmarch.blend open. Emits source, plates and rigged game mesh records."""
import bpy, json, math, random, sys
from math import cos,sin,pi
from mathutils import Vector as V, Matrix, Euler
from pathlib import Path
here=Path(__file__).resolve().parent
R=here.parent/'R4'
scene=bpy.data.scenes.new('Cloudmarch • Living world')
bpy.context.window.scene=scene
scene.world=bpy.data.worlds.new('Plateau')
scene.world.color=(.22,.32,.45)
scene.view_settings.view_transform='AgX'
scene.view_settings.look='AgX - Medium High Contrast'
clans=['Sunward','Rainvale','Nightfin','Rosethorn']
liveries=[('F77931','FFCD65','FAE1B5','A34820'),('9566ED','ABDDE2','E4DFFD','473374'),('2867C9','5EF4E6','9AC2DA','123352'),('D83761','EADA8A','CCE7CF','3B6350')]
iron='293A4C';rim='657687';ink='132333';wood='925237';gold='FBB449';light='FEF2CD';jade='378672'
registry={};parts={};protos={};colors={};meshes={};lod=False;group='Hull'
def start(name):
 global parts,group,key
 parts={};group='Hull'; key=name
def geo(p,s,c,n=4,tip=1,r=(0,0,0),detail=False,g=None):
 if detail and lod:return
 n=max(5,n//2) if lod and n>6 else n
 m=r if isinstance(r,Matrix) else Euler(r).to_matrix()
 a=[];f=[]
 for layer in (0,1):
  for i in range(n):
   t=pi*(2*i+1)/n;q=(tip if layer else 1)*(.70710678 if n==4 else .5)
   a.append(V(p)+m@V((s[0]*q*cos(t),s[1]*q*sin(t),s[2]*(layer-.5))))
 for i in range(n):
  j=(i+1)%n;f.append((i,j,j+n,i+n))
 f.extend((tuple(reversed(range(n))),tuple(range(n,n*2))))
 parts.setdefault(g or group,[]).append((a,f,c,tuple(p),s,m.to_euler()[:],n,tip,detail))
def beam(a,b,d,c,n=6,tip=1,detail=False,g=None):
 diff=V(b)-V(a)
 geo((V(a)+V(b))*.5,(d,d,diff.length),c,n,tip,V((0,0,1)).rotation_difference(diff).to_matrix(),detail,g)
def wheel(p,r,th,c,ax='y',g=None):
 geo(p,(2*r,2*r,th),c,16,1,(pi/2,0,0) if ax=='y' else (0,pi/2,0),g=g)
def mat(c):
 if c not in colors:
  m=bpy.data.materials.new('Forge '+c);rgb=tuple((int(c[i:i+2],16)/255)**2.2 for i in (0,2,4))
  m.diffuse_color=(*rgb,1);m.use_nodes=True
  bs=m.node_tree.nodes.get('Principled BSDF');bs.inputs['Base Color'].default_value=(*rgb,1)
  bs.inputs['Roughness'].default_value=.31 if c in (iron,rim,gold) else .65
  bs.inputs['Metallic'].default_value=.5 if c in (iron,rim,gold) else .06
  colors[c]=m
 return colors[c]
def finish(scale=1):
 suffix='Map' if lod else 'Focus';name=key+'_'+suffix
 col=bpy.data.collections.new(name);scene.collection.children.link(col)
 data={};tris=0;objs=[]
 for bone,prims in parts.items():
  vs=[];faces=[];palette=[];indices=[];proxy=[]
  for verts,fs,c,p,s,r,n,t,det in prims:
   if c not in palette:palette.append(c)
   faces.extend(tuple(len(vs)+i for i in f) for f in fs);vs.extend(v*scale for v in verts)
   indices.extend([palette.index(c)]*len(fs))
   if not det:proxy.append([*[round(k*scale,3) for k in (*p,*s)],*[round(k,4) for k in r],c,n,round(t,2)])
  mesh=bpy.data.meshes.new(name+' '+bone);mesh.from_pydata(vs,[],faces);mesh.update()
  for c in palette:mesh.materials.append(mat(c))
  for poly,i in zip(mesh.polygons,indices):poly.material_index=i
  mesh.calc_loop_triangles();tris+=len(mesh.loop_triangles)
  o=bpy.data.objects.new(name+' '+bone,mesh);col.objects.link(o);objs.append(o)
  # game payload is sampled from the evaluated Blender datablock, in millistuds
  data[bone]=[[int(round(x*1000)) for v in mesh.vertices for x in v.co], [i for t in mesh.loop_triangles for i in (*t.vertices,t.material_index)],palette,proxy]
  o.hide_render=True
 meshes[name]=objs;registry[name]=[tris,data]
def soldier(role,k):
 mounted=role in ('Rider','Knight');heavy=role in ('Guard','Defender','Knight')
 h=1.17 if mounted else .85
 x=-.15 if mounted else 0
 for j in [-1,1]:
  hip=(x,j*.18,h);knee=(x+(.41 if mounted else .06),j*(.38 if mounted else .22),h-(.14 if mounted else .39))
  foot=(x+.19 if mounted else .1*j,j*(.4 if mounted else .22),.62 if mounted else .11)
  g='Hull' if mounted else ('LegL' if j>0 else 'LegR')
  beam(hip,knee,.31,iron,6,.83,g=g);beam(knee,foot,.26,D,6,.73,g=g)
  geo(foot,(.39,.25,.2),ink,4,.86,g=g)
  geo(knee,(.23,.29,.23),B,6,.77,detail=True,g=g)
  if mounted:geo((foot[0],foot[1],.505),(.34,.27,.056),iron)
 geo((x,0,h+.34),(.62,.78,.78),D,8,1.28)
 geo((x+.04,0,h+.54),(.71,1.03 if heavy else .91,.46),A,8,1.17)
 geo((x,0,h+.045),(.78,.99,.17),iron,8);geo((x+.38,0,h+.135),(.07,.3,.31),B)
 for j in [-1,1]:
  pivot=(x,j*.48,h+.61);elbow=(x+.19,j*.62,h+.3)
  grip=(.6,j*.43,1.46) if mounted else (x+.46,j*.55,h+.27)
  beam(pivot,elbow,.32,iron);beam(elbow,grip,.28,C,6,.73)
  geo(pivot,(.52,.45,.39 if heavy else .29),A,6,.68)
  geo(grip,(.25,.2,.22),ink,6)
  geo((x+.03,j*.49,h+.73),(.39,.43,.06),B,6,.77,detail=True)
  if k==1:geo((x-.44,j*.255,h+.24),(.16,.5,1.08),A,4,.55,(0,.31,.21*j))
  if k==2:geo((x-.445,j*.22,h+.39),(.34,.32,.86),rim,8,.82);geo((x-.445,j*.22,h+.7),(.36,.34,.10),B,8)
  if k==3:beam((x,j*.32,h+.59),(x-.32,j*.85,h+.98),.37,jade,5,.05)
 geo((x+.035,0,h+.96),(.68,.7,.59),ink,10,.97)
 geo((x+.059,0,h+1.18),(.82,.84,.32),A,10,.68)
 geo((x+.1,0,h+1.1),(.92,.9,.085),B,10)
 geo((x+.32,0,h+.966),(.23,.56,.165),B,8,.83)
 geo((x+.418,0,h+.996),(.041,.4,.04),light,4,detail=True)
 if k==0:geo((x-.05,0,h+1.36),(.46,.16,.13),B,6,.64)
 if k==1:geo((x,0,h+1.31),(.61,.82,.3),C,5,.08)
 if k==2:beam((x-.25,.22,h+1),(x-.43,.22,h+1.59),.05,B)
 if k==3:
  for j in [-1,1]:beam((x-.16,j*.26,h+1.2),(x-.37,j*.52,h+1.6),.19,D,5,.04)
 if role in ('Warrior','Defender','Guard','Swordsman'):
  if role=='Defender':
   if k==0:wheel((.47,-.65,1.01),.72,.15,A,'x');wheel((.565,-.65,1.01),.54,.10,B,'x')
   else:
    for j in [-1,0,1]:
     geo((.55-.081*abs(j),-.59+j*.38,1.05),(.19,.43,1.72-(.38 if k==3 else .14)*abs(j)),A if j else D,4,1,(0,0,j*(.4 if k==1 else .14)))
     geo((.665,-.59+j*.38,1.18),(.06,.19,.87),B,4,.57,detail=True)
  if role=='Guard':
   for j in [-1,0,1]:beam((-.14,j*.14,2.02),(-.45,j*.43,2.93-.23*abs(j)),.24,B,5,.26)
   geo((-.35,0,1.16),(.25,1.41,1.69),D,4,.79,(0,.2,0))
  if role!='Defender':
   beam((.46,-.55,.8),(.52,-.55,1.33),.12,ink)
   top=(1.05,-.55,2.26) if role=='Swordsman' else (.64,-.55,2.76 if role=='Guard' else 1.93)
   beam((.52,-.55,1.22),top,.27 if role=='Swordsman' else .125,C,4,.21)
   geo((.53,-.55,1.29),(.52,.145,.08),B)
   if role=='Warrior':geo((.53,-.55,1.72),(.52,.29,.38),rim,6,.84)
 if role=='Archer':
  arch=[(.31,-.58,.15),(.73,-.58,.58),(.84,-.58,1.13),(.73,-.58,1.78),(.28,-.58,2.32)]
  for a,b in zip(arch,arch[1:]):beam(a,b,.116,B,5)
  beam(arch[0],arch[-1],.032,C);beam((-.38,.21,.92),(-.68,.34,1.99),.23,wood)
 if mounted:
  geo((-.18,0,1.05),(.85,.52,.15),ink,6)
  if k in (0,2):
   if k==0:
    for j in [-1,1]:
     xx=1.068*j;g='Rear' if j==-1 else 'Front'
     wheel((xx,0,.46),.46,.29,ink,g=g)
     wheel((xx,0,.46),.32,.31,rim,g=g)
     wheel((xx,0,.46),.209,.33,D,g=g)
     geo((xx,0,.46),(.51,.36,.068),B,g=g)
     for z in [-1,1]:beam((xx,z*.204,.46),(.62 if j>0 else -.33,z*.204,1.08),.12,iron,g='Hull')
    geo((-.78,0,1),(.49,.69,.37),A,4,.88)
    for n in range(4):geo((-.935+n*.1,0,1.19),(.055,.58,.05),iron,detail=True)
   else:
    for j in [-1,1]:
     geo((0,j*.44,.36),(2.83,.36,.58),D,6,.64)
     geo((.09,j*.44,.32),(2.55,.4,.10),B,6)
     wheel((-.99,j*.44,.54),.25,.55,iron,'x')
   geo((0,0,.68),(1.58,.55,.65),A,6,.72)
   geo((.54,0,1),(.64,.58,.48),C,6,.65)
   geo((.83,0,1.15),(.19,.42,.23),B,6)
   beam((.6,-.46,1.46),(.6,.46,1.46),.071,iron)
   beam((.57,0,.97),(.6,0,1.46),.11,iron)
   if heavy:
    for j in [-1,1]:geo((-.71,j*.49,.89),(.8,.39,.62),D,4,.93);geo((-.71,j*.49,1.19),(.84,.41,.11),B)
  else:elk((0,0,0),k==3,heavy)
def elk(p,antler=True,armor=False):
 def pt(x,y,z):return V(p)+V((x,y,z))
 geo(pt(-.11,0,.795),(1.99,.76,.71),D,9,.85)
 beam(pt(.49,0,.84),pt(.94,0,1.56),.57,D,8,.59)
 geo(pt(1.05,0,1.51),(.74,.53,.46),A if armor else C,7,.74)
 for j in [-1,1]:
  for b in [-1,1]:
   g='Hoof'+str(j)+str(b)
   a=pt(j*.65,b*.24,.8);q=pt(j*.84,b*.29,.36);u=pt(j*.71,b*.31,.098)
   beam(a,q,.23,D,6,.66,g=g);beam(q,u,.138,C,6,.83,g=g);geo(u,(.28,.2,.19),iron,g=g)
  beam(pt(.88,j*.17,1.61),pt(.63,j*.51,2.14),.17,B,6,.25)
  if antler:
   for w in [.0,.24]:beam(pt(.78,j*.4,1.94+w*.69),pt(1+w,j*(.57+w),2.21+w),.098,B,5,.15)
  geo(pt(1.14,j*.239,1.57),(.15,.06,.083),ink)
 beam(pt(-.87,0,.88),pt(-1.36,0,.42),.26,C,5,.32)

def city(k):
 geo((0,0,.105),(3.54,3.31,.21),iron,8,.98)
 geo((0,0,.248),(3.38,3.18,.12),C,8,.99)
 for j in range(5):geo((.36,-1.52+j*.11,.22+j*.07),(1.0,.25,.13),rim)
 for j in [-1,1]:
  x=1.01*j;z=1+j*.16
  geo((x,.13,.62),(.74,1.5,.72),D,4,.91)
  geo((x,.13,.97),(.89,1.66,.15),A,4,.86)
  for y in (-.38,-.04,.3,.64):geo((x+.38*j,y,.65),(.08,.19,.36),B,detail=True)
  for y in [-.56,.59]:beam((x,y,.6),(x*.65,y,1.8),.12,iron,4)
 if k==0:
  geo((0,.31,1.04),(1.59,1.74,1.57),C,6,.68)
  for i in range(4):
   geo((0,.31,1.36+i*.25),(1.91-.23*i,1.87-.21*i,.24),A if i%2==0 else D,6,.78)
  for j in [-1,1]:
   for i in range(4):
    x=j*(.61+.25*i)
    geo((x,.05,1.58+.15*i),(.29,1.75,.107),gold,4,1,(0,-j*.49,0))
    for u in range(4):geo((x,.05+(u-1.5)*.424,1.64+.15*i),(.253,.38,.038),iron,4,1,(0,-j*.49,0),True)
  wheel((0,-.565,1.36),.41,.21,gold);wheel((0,-.7,1.36),.29,.08,A)
 elif k==1:
  for i in range(3):
   z=.68+i*.59
   for j in [-1,1]:geo((j*(.83-.16*i),.29,z),(.33,1.53,.98),C,6,.84)
   geo((0,.2,z+.44),(2.7-.47*i,2.05,.26),A,4,.8)
   geo((0,.2,z+.58),(2.32-.45*i,1.85,.05),B)
   for j in [-1,1]:geo((j*(1.2-.22*i),.1,z+.61),(.16,1.95,.32),D,4,.86,(0,j*.35,0))
  geo((0,-.87,1.14),(.55,.12,1.56),B,4,.6)
  geo((0,-1.18,.36),(1.11,.76,.18),B,8)
 elif k==2:
  geo((0,-.35,.38),(1.76,2.12,.17),B,6)
  for i in range(5):geo(((i-2)*.32,.42,1.29),(.28,1.49,2.38-abs(i-2)*.31),iron if i%2 else A,4,.49,(-.19,0,0))
  for r,c,y in [(.74,rim,-.32),(.59,ink,-.39),(.31,B,-.56)]:wheel((0,y,1.23),r,.26,c)
  for i in range(8):
   t=i*pi/4;beam((0,-.54,1.23),(.62*cos(t),-.54,1.23+.62*sin(t)),.12,C)
 else:
  geo((0,.2,.91),(1.73,1.86,1.27),jade)
  geo((0,.2,1.95),(2.4,2.37,1.47),'7DCBCD',4,.14)
  for j in [-1,1]:
   for a in [-1,1]:beam((1.2*j,.2+1.19*a,1.25),(.15*j,.2+.15*a,2.71),.126,B,4)
   for i in range(5):
    x=j*(.8+.15*sin(i*2.3));geo((x,-.83,.59+i*.29),(.45,.44,.48),jade if i%2 else A,6,.43)
   beam((j*.84,-.79,.37),(j*.84,-.79,1.59),.099,iron)
 geo((0,.28,2.48 if k!=3 else 2.76),(.43,.48,1.03),D,6,.8)
 geo((0,.28,3 if k!=3 else 3.28),(1.26,.92,.15),B,8,.73)
def guardian(k):
 if k==0:
  geo((0,0,.51),(.61,.65,.86),A,8,.61)
  for j in [-1,1]:
   beam((j*.12,0,.51),(j*.22,0,.01),.093,D)
   for i in range(6):
    end=(j*(1.03+.12*i),.15+i*.09,1.64-.17*i)
    beam((j*.12,0,.51),end,.354,'FFD477' if i%2==0 else 'FF6919',6,.06,g='WingL' if j>0 else 'WingR')
    beam((0,.09,.39),(j*(.12+i*.083),1.17,.37-i*.21),.177,'EA4623',5,.03)
  beam((0,0,.62),(0,-.338,1.11),.31,B)
  geo((0,-.39,1.14),(.39,.52,.36),A,7,.74);beam((0,-.44,1.11),(0,-.86,1.01),.2,B,5,.05)
  for j in [-1,1]:beam((j*.11,-.36,1.22),(j*.32,.16,1.47),.13,B,6,.1)
 elif k in (1,2):
  def pt(i):
   t=i/14
   return (1.24*cos(t*4.65+1.2),.82*sin(t*4.65+1.2),.38+(.81 if k==1 else .17)*t+.34*sin(9*t))
  for i in range(14):
   p=pt(i);r=.18+i*.026
   beam(p,pt(i+1),r,A if i%3 else D,8,1.19)
   beam(p,V(p)+V((-.18,.05,r+.23)),.2,B,5,.07)
  p=V(pt(14));geo(p,(.68,.85,.57),A,8,.71)
  for j in [-1,1]:
   beam(p,p+V((j*.32,.31,.72 if k==1 else .22)),.15,C,5,.04)
   geo(p+V((j*.23,-.205,.091)),(.09,.21,.12),light)
  if k==2:
   for j in [-1,1]:beam(pt(0),V(pt(0))+V((j*.59,.25,.63)),.4,D,5,.08)
 else:elk((0,0,0),True,True)
def building(role,k):
 geo((0,0,.12),(2.92,2.59,.24),D,4,.97)
 if role=='Farm':
  for i in range(5):
   x=(i-2)*.51;z=.32+(.109*i if k==1 else .18 if k==2 else 0)
   geo((x,0,z/2),(.48,2.28,z),wood)
   geo((x,0,z),(.39,2.19,.17),B if k==1 else jade)
   for j in range(5):geo((x,j*.42-.84,z+.19),(.34,.38,.46),A if k==3 and j%2==1 else '93B851',6,.28,detail=True)
  if k==0 or k==3:
   for x in (-1.19,1.19):beam((x,0,.25),(x,0,1.47),.11,wood)
   for j in range(4):geo((.0,.18*j,1.37),(2.67,.16,.086),A if j%2 else C)
  return
 if role=='Mine':
  for j in [-1,1]:
   geo((j*.73,.31,.82),(1.29,1.84,1.59),rim,6,.61)
   beam((j*.8,-.84,.19),(j*.49,-.45,2.23),.23,A,4)
   if k==3:beam((j*1.2,-.41,.37),(0,-.55,1.91),.17,B)
  geo((0,-.43,2.15),(1.81,.54,.29),D);wheel((0,-.81,1.99),.39,.14,B)
  geo((0,-.36,.81),(.81,.81,1.21),ink,6)
  if k==1:geo((0,-1,.87),(.95,.77,.62),B)
  if k==2:geo((1,.59,1.28),(.57,.57,2.14),D,8)
  return
 geo((-.41,.3,.71),(1.61,1.56,.97),C,4,.94)
 for i in [-1,1]:
  geo((-.41+i*.43,.31,1.44),(.98,1.98,.16),A,4,.97,(0,i*(.56 if k==1 else .31),0))
  for j in range(5):geo((-.41+i*.43,-.46+j*.38,1.54),(.93,.063,.1),D,4,1,(0,i*.32,0),True)
  if k==3:
   for a in range(4):geo((-.41+i*.59,.57*a-.41,1.65),(.51,.51,.46),jade,5,.12)
 if role=='Windmill':
  geo((.46,-.51,1.26),(.88,.88,2.21),D,8,.51)
  n=[8,5,3,6][k]
  for i in range(n):
   t=2*pi*i/n
   beam((.46,-.97,2.21),(.46+1.17*cos(t),-.97,2.21+1.17*sin(t)),.227,A if i%2 else B,6,1.45 if k==1 else .43)
  wheel((.46,-1.03,2.21),.245,.29,C)
 else:
  for i in range(3):beam((.71,-.76,.45+i*.31),(.71,.96,.45+i*.31),.39,wood if i!=1 else B,8)
  if role=='Sawmill':
   wheel((.86,-.69,1.24),.55,.35,iron);wheel((.86,-.89,1.24),.38,.09,B)
   for i in range(8):
    a=pi*i/4;geo((.86+.58*cos(a),-.74,1.24+.58*sin(a)),(.21,.46,.16),C,4,.78,(0,-a,0))
   if k==0:geo((.79,.1,1.91),(1.5,1.5,.09),gold)
   if k==3:beam((.95,-.09,.27),(.7,-.1,2.02),.24,iron)
  else:
   for j in range(5):geo((-1+j*.3,-.51,.71),(.18,.121,1.03),A if k==2 else wood)

def nature(name):
 if name=='Forest':
  for i,(x,y,h) in enumerate([(-.77,.06,2),(.41,.61,2.53),(.67,-.64,1.67),(-.37,-.87,1.25)]):
   geo((x,y,h*.25),(.24,.26,h*.5),wood,6,.72)
   for l in range(3):geo((x,y,h*(.39+l*.198)),(h*(.68-l*.097),h*(.68-l*.097),h*.52),['22504D','367666','6D985E'][l],7,.07,(0,.03*i,l*.25))
 elif name=='Peak':
  for x,y,h in [(-.62,.21,2.5),(.58,.51,3.27),(.53,-.58,1.85),(-.89,-.55,1.29)]:
   geo((x,y,h*.37),(2.29,2.23,h*.74),'776B62',7,.31)
   geo((x,y,h*.855),(.8,.79,h*.29),'E6ECEB',7,.06)
 elif name=='Cloud':
  geo((0,0,.11),(4,4,1.23),'ACBED7')
  for x,y,h in [(-.68,0,1.25),(.7,.52,1.67),(.67,-.79,1.15)]:
   geo((x,y,h*.68),(2.89,2.79,h),'E1EBF8',8,.65)
 elif name=='Fruit':
  geo((0,0,.58),(.34,.34,1.16),wood,6,.56)
  for j in range(5):
   a=j*pi*.4;geo((.58*cos(a),.58*sin(a),1.19+j*.12),(1.46,1.38,.99),jade,6,.61)
   geo((.94*cos(a),.94*sin(a),1.19+j*.12),(.48,.46,.57),A,7,.62)
 elif name=='Yak':elk((0,0,0),False)
 else:
  for i in range(5):
   x=.91*sin(i*3);y=.9*cos(i*2)
   if name=='Water':geo((x,y,.024),(.56+i*.09,.067,.033),'73C9C9',6)
   elif name=='Sand':geo((x,y,.045),(.56,.49,.19),'C69156',6,.47)
   else:beam((x,y,0),(x+.101,y,.33+i*.036),.18,'C4CD75',5,.06)
for lod in (False,True):
 for k,(A,B,C,D) in enumerate(liveries):
  for role in ['Warrior','Rider','Defender','Archer','Swordsman','Knight','Guard','City','Farm','Lumber Hut','Mine','Sawmill','Windmill','Guardian']:
   start(str(k+1)+role)
   if role=='City':city(k)
   elif role=='Guardian':guardian(k)
   elif role in ('Farm','Lumber Hut','Mine','Sawmill','Windmill'):building(role,k)
   else:soldier(role,k)
   finish(.73 if role=='Guardian' else 1)
 A,B,C,D=liveries[0]
 for n in ['Cloud','Peak','Forest','Field','Fruit','Yak','Water','Sand']:
  start(n);nature(n);finish()
(here/'generated.json').write_text(json.dumps(registry,separators=(',',':')))
(R/'triangles.json').write_text(json.dumps({k:v[0] for k,v in registry.items()},indent=2))
# Swatch atlas with grain, worn lower edges and stable per-material UV islands.
from array import array
random.seed(1429)
img=bpy.data.images.new('Plateau ceramic • 1K',width=1024,height=1024)
px=array('f');swatches=list(colors)
for y in range(1024):
 for x in range(1024):
  c=swatches[(y//128*8+x//128)%len(swatches)]
  t=random.uniform(.97,1.02)*(.87 if y%128<10+(x%11) else 1.)
  px.extend([min(1,int(c[i:i+2],16)*t/255) for i in (0,2,4)]+[1.])
img.pixels.foreach_set(px);img.filepath_raw=str(R/'Plateau.png');img.file_format='PNG';img.save();img.pack()
for i,c in enumerate(swatches):
 mat0=colors[c];nodes=mat0.node_tree.nodes;tex=nodes.new('ShaderNodeTexImage');tex.image=img
 mat0.node_tree.links.new(tex.outputs['Color'],nodes.get('Principled BSDF').inputs['Base Color'])
for name,ls in meshes.items():
 for o in ls:
  uv=o.data.uv_layers.new(name='Plateau')
  for f in o.data.polygons:
   i=swatches.index(o.data.materials[f.material_index].name[6:])
   for j,l in enumerate(f.loop_indices):
    a=j*2*pi/len(f.loop_indices);uv.data[l].uv=((i%8+.5+.46*cos(a))/8,(i//8+.5+.46*sin(a))/8)
scene.render.engine='CYCLES';scene.cycles.samples=3;scene.cycles.use_denoising=True;scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG'
def lamp(p,w,s):
 d=bpy.data.lights.new('Key','AREA');d.energy=w;d.size=s;o=bpy.data.objects.new('Key',d);scene.collection.objects.link(o);o.location=p;o.rotation_euler=(-o.location).to_track_quat('-Z','Y').to_euler()
lamp((4,-10,17),4800,11);lamp((-10,6,14),3900,8)
cam=bpy.data.objects.new('Camera',bpy.data.cameras.new('Survey'));scene.collection.objects.link(cam);scene.camera=cam
cam.data.type='ORTHO';cam.location=(10,-23,12);cam.rotation_euler=(-cam.location).to_track_quat('-Z','Y').to_euler();m=cam.rotation_euler.to_matrix()
def plate(name,keys,cols,spacing=4,rows=4):
 for ls in meshes.values():
  for o in ls:o.hide_render=True;o.hide_viewport=True
 for j,key in enumerate(keys):
  for o in meshes[key]:
   o.hide_render=False;o.hide_viewport=False
   o.location=m@V(((j%cols-(cols-1)/2)*spacing,((rows-1)/2-j//cols)*spacing-1.37,0))
 cam.data.ortho_scale=cols*spacing+1.5
 scene.render.resolution_x=cols*(490 if cols<=4 else 304);scene.render.resolution_y=rows*(490 if cols<=4 else 304)
 scene.render.filepath=str(R/(name+'.png'))
 bpy.ops.render.render(write_still=True,scene=scene.name)
for lod in ('Focus','Map'):
 plate('Studies-'+lod,[str(i)+n+'_'+lod for n in ('City','Warrior','Rider','Guardian') for i in range(1,5)],4)
plate('Forces',[str(i)+n+'_Focus' for i in range(1,5) for n in ('Warrior','Defender','Archer','Rider','Swordsman','Knight','Guard')],7)
plate('Works',[str(i)+n+'_Focus' for i in range(1,5) for n in ('City','Farm','Lumber Hut','Mine','Sawmill','Windmill')],6)
# All source models arranged by role with corresponding LOD beneath.
for j,(name,objects) in enumerate(meshes.items()):
 for o in objects:
  o.hide_render=False;o.hide_viewport=False;o.location=((j%14)*4.5,-(j//14)*5,0)
for area in bpy.context.screen.areas:
 if area.type=='VIEW_3D':
  area.spaces.active.region_3d.view_location=(29,-21,0);area.spaces.active.region_3d.view_distance=55
bpy.ops.wm.save_as_mainfile(filepath=str(R/'Cloudmarch-R4.blend'),compress=True)
