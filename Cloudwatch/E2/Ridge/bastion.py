"""Saffron east gate. Run in an isolated Blender process, from the E4 material library."""
from pathlib import Path
P=Path(__file__).resolve().parent
exec((P/'build.py').read_text(encoding='utf8').split('def pine(')[0])
sea='235B71'; patina='3D8581'; clay='BA5935'; eave='863D32'; iron='334559';stone='B7ADA0'
def course(x,y,z,w,d,h):
 solid(x,y,z,w,d,h,[stone,gray,cream])
 for k in range(3):solid(x+w*(k-1)/3,y-d/2,z,w*.319,.06,h*.92,[stone,cream,gray][k])
def column(x,y,h):
 solid(x,y,.15,.78,.79,.3,basalt,8)
 solid(x,y,h/2,.64,.66,h,[gray,stone,cream],8,.89)
 for z in (.45,h-.22,h):solid(x,y,z,.76,.76,.13,iron if z!=h else copper,8)
 solid(x,y,h+.29,.95,.95,.55,[clay,eave],4,.08)
 solid(x,y,h+.61,.13,.13,.18,brass,6)
def panel(x,y):
 for i in range(4):course(x,y,.2+i*.34,1.98,.57,.337)
 solid(x,y,1.45,2,.7,.14,slate)
 for i in [-1,0,1]:solid(x+.67*i,y,1.68,.35,.6,.4,[stone,cream])
def gate(stony):
 for j in (-1,1):
  column(j*1.61,0,2.62 if stony else 2.1)
  for i in range(4):
   x=j*(i*.313+.158)
   solid(x,0,1.02,.298,.35,2.03,[iron,steel] if stony else [cut,oak],4,.88)
   for z in [.41,1.53]:solid(x,-.24,z,.08,.08,.08,brass,6)
  for z in [.41,1.53]:solid(j*.65,-.186,z,1.255,.09,.17,copper if stony else iron)
  solid(j*.64,-.238,1,.135,.1,1.57,brass if stony else cut,4,1,0,j*.78)
  solid(j*1.63,-.45,1.51,.24,.22,.38,light,6,.79)
 solid(0,0,2.13,2.88,.62,.26,steel if stony else oak)
 if stony:
  course(0,0,2.43,2.71,.77,.32)
  for j in [-1,1]:solid(0,.26*j,2.83,2.97,.83,.17,sea,4,1,-j*.55)
  solid(0,0,3.06,3,.12,.11,brass)
 for j,c in enumerate((brass,sea,blue)):solid(0,-.36-.09*j,1.76,.68-j*.21,.14,.68-j*.21,c,4,1,0,pi/4)
for k,name in enumerate(('BastionGate','IronGate')):
 init(); gate(k);emit(name,-4.8+k*4.8,0)
init()
for j in (-1,1):
 solid(1.64*j,0,.23,.72,.97,.47,[basalt,slate],8)
 solid(1.67*j,0,.63,.53,.6,.63,[stone,gray],8,.71,0,.2*j)
 for i in range(7):
  solid(j*U(.67,1.72),U(-.79,.72),U(.1,.28),U(.22,.47),.4,U(.15,.4),[slate,stone],5,.57,U(-.4,.4),U(-.4,.4))
 solid(j*1.25,0,.42,.17,.27,1.37,oak,4,.76,0,.89*j)
 solid(j*1.23,-.38,.36,.2,.17,.34,light,6,.08)
emit('GateGap',4.8,0)
init();panel(-1,0);panel(1,0);emit('WallSpan',-4.8,-4.3)
init();panel(-1,0)
for i in range(4):solid(0,1,.2+i*.34,.57,1.98,.337,[stone,gray,cream])
solid(0,1,1.45,.7,2,.14,slate)
for i in range(3):solid(0,.33+.67*i,1.68,.6,.35,.4,cream)
column(0,0,2.21);emit('WallTurn',0,-4.3)
for i,name in enumerate(('Vigil','Prism')):
 init()
 for j in range(6):
  w=2.5-j*.18
  solid(0,0,.22+.38*j,w,w,.4,[gray,stone,cream] if j%2 else [slate,stone],8,.94)
 for j in range(8):
  a=pi*j/4
  solid(.85*sin(a),.85*cos(a),1.51,.16,.18,1.75,sea if j%2 else steel,4,.86,0,0,-a)
 for z,w,c in [(2.1,2.12,brass),(2.28,2.41,sea),(2.44,2.12,steel)]:solid(0,0,z,w,w,.18,c,8)
 if i:
  for j in range(2):solid(0,0,3.54,1.29,1.29,1.84,[blue,'44B3C8',sea],6,.01,j*pi)
  for j in (-1,1):solid(j*.83,0,3,.28,.43,1.6,brass,6,.22,0,j*.26)
 else:
  solid(0,0,2.74,1.41,1.4,.58,oak,8)
  solid(0,-.72,3,.21,2.47,.22,steel)
  for j in (-1,1):
   solid(.64*j,-.79,2.99,1.5,.17,.18,cut,4,1,0,0,.51*j)
   solid(j*.73,0,2.79,.27,.35,.67,brass)
  solid(0,-1.94,3,.41,.46,.38,light,4,.35)
 emit(name,4.8 if not i else -4.8,-4.3 if not i else -8.6)
init()
for j in (-1,1):
 solid(.83*j,0,.65,.24,2.94,.26,oak)
 for k in [-1,1]:
  solid(.94*j,k,.48,1.03,1.03,.29,iron,10,1,0,pi/2)
  solid(1.09*j,k,.48,.69,.69,.2,cut,10,1,0,pi/2)
  solid(.76*j,k,1.31,.16,.23,1.39,cut,4,1,0,-j*.19)
 solid(.47*j,0,2.13,1.33,2.85,.13,[clay,eave],4,1,0,j*.5)
 for k in range(-2,3):solid(.47*j,k*.61,2.2,1.33,.06,.11,brass,4,1,0,j*.5)
solid(0,0,1.26,.68,.68,3.38,oak,8,1,pi/2)
solid(0,-1.56,1.26,.93,.93,.67,[steel,slate],8,.68,pi/2)
solid(0,-1.9,1.26,.69,.69,.12,copper,8,1,pi/2)
emit('Ram',0,-8.6)
init()
for i in range(5):solid(0,0,.12+i*.061,2.8-i*.43,2.8-i*.43,.13,[iron,brass,sea,copper,light][i],8)
for j in (-1,1):
 for k in (-1,1):solid(j*.99,k*.99,.4,.21,.21,.81,steel,5,.12,0,-j*.33)
emit('SnarePad',4.8,-8.6)
exec(("(P/'PassageModels.json')"+(P/'passage.py').read_text(encoding='utf8').split("(P/'PassageModels.json')")[1]).replace('PassageModels','Bastion').replace('-2.9,1.0','-4.25,1.0').replace('16.8','20.3'))
