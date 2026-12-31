"""Terrain extensions. Use Ridgeline bevel topology, independent material samples."""
from pathlib import Path
P=Path(__file__).resolve().parent
library=(P/'build.py').read_text('utf8').split(" emit(['Meadow'")[0]
library=library.replace("][biome]\n wet=biome==3",",['8EA4AD','929EAC','C4D3DE','748690','AEBDCA'],['D2B582','CCAB73','D4AE72','EAC685','C79C63'],['525565','534C5B','484F5D','37424E','595771'],['1B6F7B','26828A','3BA7AA','43ADAD','4DADB5']][biome]\n wet=biome==7")
library=library.replace('if not wet:\n  for i in range(24):','if not wet:\n  for i in range(10):')
library=library.replace('else .79','else .16 if c in wettones else .79')
wettones=['1B6F7B','26828A','3BA7AA','43ADAD','4DADB5']
exec(library)
for i,name in enumerate(['Scree','Dune','Basalt','Shoal']):
 cuttile(i+4)
 emit(name,-6.3+i*4.2,0)
init()
for j in range(6):
 solid(.08*sin(j*.45),0,.21+.27*j,.29-j*.02,.28-j*.02,.32,[cut,oak],7,.83)
for j in range(11):
 a=j*pi*2/11
 for k in range(3):
  d=.21+.35*k
  solid(sin(a)*d,cos(a)*d,1.77+.16*sin(k*2)-k*.038,.28,.52,.083,['437253','508354','79A150'][j%3],4,.68,rx=.48-.41*k,rz=-a)
emit('FanPalm',-2.1,-.2)
init()
for i in range(12):
 stone(U(-1.28,1.26),U(-1.25,1.27),.14,U(.34,.9),U(.41,1.02),r.choice([slate,basalt,gray]))
emit('Shale',2.1,.05)
init()
for i in range(12):
 solid(i*.31-1.71,0,.21,.3,1.68,.39,[gray,slate,cream],4,.94)
 for d in [-.78,.78]:solid(i*.31-1.71,d,.52,.32,.19,.36 if i%3 else .66,gray)
emit('StoneSpan',6.3,.25)
exec(("(P/'PassageModels.json')"+(P/'passage.py').read_text(encoding='utf8').split("(P/'PassageModels.json')")[1]).replace('PassageModels','Biomes').replace('-2.9,1.0','-2.5,1.0').replace('16.8','18.9').replace('3,-21,18','0,-24,10'))
