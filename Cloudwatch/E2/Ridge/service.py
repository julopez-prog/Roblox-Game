"""Cloudmarch E4 field service. Run with blender -b --factory-startup."""
from pathlib import Path
P=Path(__file__).resolve().parent
exec((P/'build.py').read_text(encoding='utf8').split('def pine(')[0])
lagoon='167681'; night='183D5B'; rust='9B4233'; ivory='F7EBCC'
# Shuttered, open and in-use bays share a footprint.
for i,name in enumerate(['Infirmary','BayClosed','BayActive']):
 init()
 for j in range(2):solid(0,0,.12+j*.2,3.67-j*.31,3.17-j*.24,.23,[slate,gray])
 solid(0,.05,1.05,2.76,2.15,1.45,[cream,ivory])
 for x in (-1.4,1.4):
  for y in (-1.04,1.04):solid(x,y,1.13,.22,.22,1.61,oak)
 for x in (-.96,0,.96):
  solid(x,-1.064,1.03,.54,.086,.9 if x else 1.34,oak if i==1 else night)
  if x:solid(x,-1.12,1.03,.35,.045,.62,cut if i==1 else blue)
 for sign in [-1,1]:
  solid(0,sign*.69,2.04,3.32,1.72,.17,slate if i==1 else lagoon,4,1,-sign*.46)
  for j in range(-4,5):solid(j*.38,sign*.69,2.14,.037,1.7,.035,steel if i==1 else copper,4,1,-sign*.46)
 solid(0,0,2.49,3.45,.13,.14,brass)
 for j in range(3):solid(0,-1.55+j*.13,.095+j*.115,1.23,.37,.12,gray)
 if i==1:
  for sign in [-1,1]:solid(0,-1.18,1,.13,.1,1.45,cut,4,1,0,sign*.59)
 else:
  for x in (-.53,.53):solid(x,-1.24,1.38,.174,.18,.3,light if i==2 else steel,6)
  solid(0,-1.38,1.96,.87,.14,.85,brass,8,1,pi/2)
  solid(0,-1.48,1.96,.56,.09,.56,blue if i==2 else ivory,4,1,0,pi/4)
  solid(0,-1.55,1.96,.29,.05,.29,lagoon,4,1,0,pi/4)
 if i==2:
  solid(.84,.04,2.78,.09,.09,1.67,brass)
  solid(1.24,0,3.33,.79,.08,.51,blue)
 emit(name,(i-1)*4.8,0)
for i,name in enumerate(['Lancer','FieldRifle','Pavise']):
 init()
 if i==0:
  for x in [-.27,.27]:
   for y in [-.55,.54]:solid(x,y,.48,.22,.21,.98,oak,6,.9)
  solid(0,0,1.07,.96,1.96,.78,[oak,cut],8,.88)
  solid(0,-.87,1.54,.64,.58,1.21,[oak,cut],7,.78,.36)
  solid(0,-1.28,1.97,.6,.89,.53,oak,6)
  solid(0,-1.53,2,.65,.078,.59,brass)
 z=1.16 if i==0 else 0
 for x in [-.26,.26]:solid(x,0,z+.39,.32,.38,.76,steel,6)
 solid(0,0,z+.98,1.03,.72,.84,[night,lagoon],8,.86)
 solid(0,0,z+.78,1.04,.73,.14,brass,8)
 solid(0,-.04,z+1.58,.71,.62,.52,cut,8)
 solid(0,-.08,z+1.86,.85,.8,.44,[slate,steel],10,.71)
 solid(0,-.05,z+1.7,.95,.86,.11,brass,10)
 solid(0,-.05,z+2.12,.18,.68,.23,rust,6)
 for x in [-.51,.51]:solid(x,0,z+1.18,.3,.46,.39,steel,7)
 if i==1:
  solid(0,-.44,1.2,1.85,.19,.17,cut,4,1,0,.61)
  solid(-.37,-.5,1.52,1.71,.14,.13,steel,6,1,0,.61)
 else:
  solid(-.61,-.16,1.82,.09,.1,3.61,oak)
  solid(-.61,-.16,3.59,.23,.24,.46,brass,6,.07)
  solid(.46,-.43,z+1,.92,.2,1.2,brass,4,.87)
  solid(.46,-.55,z+1,.74,.1,1.03,night,4,.87)
  solid(.46,-.63,z+1,.36,.09,.36,blue,4,1,0,pi/4)
 emit(name,(i-1)*4.8,-4.55)
init()
solid(0,0,.4,.52,3.04,.61,[night,steel],8,.35)
for j in [-1,1]:
 solid(j*.85,.13,.38,1.72,1.05,.12,[lagoon,steel],4,1,0,0,j*.37)
 solid(j*.25,.91,.79,.11,.92,.9,brass,4,.52)
solid(0,-.58,.71,.4,.85,.27,blue,8,.48)
emit('Kestrel',-4.8,-8.6)
init()
for j in range(3):solid(0,0,.27+j*.36,2.84-j*.35,2.54-j*.31,.38,[basalt,slate,steel][j],8)
for j in [-1,1]:
 solid(j*.41,-.48,1.52,.36,3.44,.41,steel,6)
 solid(j*.41,-.48,1.75,.13,3.37,.09,blue)
 solid(j*.41,-2.24,1.56,.47,.18,.52,brass)
solid(0,.74,1.58,1.67,1.09,.92,night,8)
emit('RailBattery',0,-8.6)
init()
for j in range(5):solid(0,0,.34+j*.54,2.5-j*.37,2.5-j*.37,.58,[cream,gray] if j<3 else [lagoon,night],8,.82)
for j in [0,1]:solid(0,0,2.97,1.67,.14,.16,brass,4,1,0,0,pi*j/2)
solid(0,0,3.2,.57,.57,.67,light,8,.24)
emit('SignalTower',4.8,-8.6)
exec(("(P/'PassageModels.json')"+(P/'passage.py').read_text(encoding='utf8').split("(P/'PassageModels.json')")[1]).replace('PassageModels','FieldService').replace('-2.9,1.0','-4.25,1.0').replace('16.8','20.3'))
