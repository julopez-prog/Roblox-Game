"""Cloudmarch • Eight horizons. Run in an isolated Blender process, from the E4 material library."""
from pathlib import Path
P=Path(__file__).resolve().parent
exec((P/'build.py').read_text(encoding='utf8').split('def pine(')[0])

# Front is -Y. Five-sided escutcheon, double chamfer, scalloped grip.
for i,(rim,base,core) in enumerate([(cut,oak,cream),(copper,'634232',light),('BCC2CA',steel,'94ABBC'),(brass,'88482A',light),('9CDDE8','303470','BB8CFF'),('A5B6BF','1C2938',blue),(brass,'972740','FF774C'),(light,'3E275C','E2B7FF')]):
 init()
 def shield(y,scale,tint):
  pts=[(0,-1.32),(1.06,-.43),(1.23,.77),(0,1.1),(-1.23,.77),(-1.06,-.43)]
  shell([[(x*scale*q,y+dy,1.45+z*scale*q) for x,z in pts] for dy,q in [(.16,.92),(.05,1),(-.05,.92)]],tint)
 shield(0,1,rim);shield(-.1,.87,basalt);shield(-.18,.8,base)
 def stud(x,z,d,c=rim,y=-.27):
  solid(x,y,z,d,d,.16,c,8,.8,pi/2)
 for side in [-1,1]:
  for z in [1.12,2.14]:stud(side*(.9 if z<2 else 1.04),z,.16)
  if i>1:
   for k in range(i//3+1):
    solid(side*(1.22+.08*k),.12,1.3+.43*k,.77,.17,.37,[base,rim],4,.75,0,-side*.52)
 if i==0:
  for x in [-.44,0,.44]:solid(x,-.28,1.48,.37,.14,1.58 if x==0 else 1.22,[oak,cut])
  for k in range(20):
   a=k*pi/10;stud(.73*cos(a),1.48+.77*sin(a),.22,cream if k%2 else cut,-.42)
 if i in [1,2]:
  for j in [-1,1]:
   solid(0,-.34+.08*j,1.48,.16,.11,1.91,core,4,.94,0,j*.65)
   solid(-j*.33,-.36+.08*j,1.04,.55,.16,.13,rim,4,1,0,j*.65)
   if i==1 and j==-1:solid(-.48,-.44,2.04,.93,.19,.27,copper,4,.73,0,-.65)
   else:solid(j*.57,-.34+.08*j,2.23,.28,.18,.36,cream,4,0,0,j*.65)
 if i in [3,6,7]:
  for j in range(8):
   a=j*pi/4
   solid(.66*sin(a),-.36,1.47+.66*cos(a),.26,.17,.56,rim,4,.05,0,a)
 if i==5:
  solid(0,-.35,1.56,1.51,.83,1.28,[slate,steel,rim],8,.54)
  solid(0,-.79,1.53,1.12,.14,.17,core)
  solid(0,-.87,1.46,.23,.18,1.1,rim,4,.8)
 if i in [3,4,6,7]:
  stud(0,1.47,1.31,rim,-.39)
  solid(0,-.54,1.47,1.08,1.29,.51,[core,blue if i in (4,7) else light,cream,core,base],6,.24,pi/2)
 if i>=6:
  for j in range(-2,3):solid(.36*j,0,2.58,.43,.29,.93 if j%2==0 else .66,rim,4,.06,0,j*.2)
 if i==7:
  for k in range(28):
   a=k*pi/14;stud(1.69*cos(a),1.63+1.66*sin(a),.22,light if k%7 else blue,.16)
 emit('Insignia'+str(i+1),(i%4-1.5)*4.4,-(i//4)*8)
exec(("(P/'PassageModels.json')"+(P/'passage.py').read_text(encoding='utf8').split("(P/'PassageModels.json')")[1]).replace('PassageModels','Regalia').replace('-2.9,1.0','-4.0,1.0').replace('16.8','20.2').replace('3,-21,18','0,-24,16').replace('mat.diffuse_color=(.033,.083,.115,1)','mat.use_nodes=True;mat.node_tree.nodes.get("Principled BSDF").inputs[0].default_value=(.018,.044,.067,1)'))
