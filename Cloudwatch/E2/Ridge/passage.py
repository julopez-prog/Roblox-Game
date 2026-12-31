"""Author trade and settlement models in Blender. Run with Blender -b --factory-startup."""
from pathlib import Path
P=Path(__file__).resolve().parent
# Share the authoring primitives, palette and Roblox export format with Ridge.
exec((P/'build.py').read_text(encoding='utf8').split('def pine(')[0])
# Mint hall, working dock and a timber wagon. Units match the four-stud grid.
teal='247485';lapis='194361'
init()
for j in range(3):solid(0,-.1,.1+j*.15,3.6-j*.25,3.14-j*.22,.18,[slate,cream,cream][j])
solid(0,.25,1.02,2.68,1.85,1.32,[cream,'BA9260'])
solid(0,-.694,1,.8,.08,1.06,lapis)
for x in [-1.17,-.59,.59,1.17]:
 solid(x,-1,.99,.235,.235,1.22,cream,8)
 for z in (.49,1.5):solid(x,-1,z,.35,.35,.13,brass,8)
solid(0,.04,1.7,3.35,2.7,.23,brass)
for z,w,h in [(1.93,3.28,.37),(2.22,2.27,.23)]:
 solid(0,.05,z,w,w*.81,h,[teal,lapis],4,.72)
solid(0,.05,2.51,1.54,1.54,.42,[cream,brass],12)
solid(0,.05,2.92,1.71,1.71,.5,[teal,'409792'],12,.54)
solid(0,.05,3.26,.98,.98,.31,brass,12,.14)
solid(0,.05,3.56,.25,.25,.4,blue,6,.16)
solid(0,-1.35,1.78,.62,.62,.12,brass,12,1,pi/2)
solid(0,-1.43,1.78,.39,.39,.1,light,4,1,pi/2,pi/4)
emit('MintHall',-4,0)
init()
for j in range(10):solid(.09,j*.35-1.6,.2,2.48,.332,.29,[oak,cut][j%2])
for x in (-1.15,1.15):
 for y in (-1.5,0,1.5):
  solid(x,y,.36,.28,.28,1.11,oak,8)
  solid(x,y,.78,.32,.32,.15,brass,8)
solid(-.78,.66,1.49,.33,.33,2.28,oak,8)
solid(-.78,.66,2.54,.58,.58,.18,brass,8)
solid(.32,.66,2.32,2.52,.226,.26,cut,4,1,0,.18)
solid(.15,.66,1.95,2.1,.18,.17,oak,4,1,0,.61)
solid(1.4,.66,1.58,.064,.064,1.1,steel)
solid(1.4,.66,.86,.48,.48,.48,[brass,oak])
for j in range(3):
 solid(-.66+j*.56,-.87,.64,.54,.54,.59,[cut,oak])
 solid(-.66+j*.56,-.87,.64,.55,.55,.13,steel)
emit('Wharf',0,0)
init()
for y in (-.7,.7):
 for x in (-.96,.96):
  solid(x,y,.46,.99,.99,.18,steel,12,1,0,pi/2)
  solid(x*1.1,y,.46,.77,.77,.1,oak,12,1,0,pi/2)
  solid(x*1.17,y,.46,.34,.34,.15,brass,8,1,0,pi/2)
solid(0,0,.66,1.85,2.6,.31,oak)
for j in (-1,1):solid(j*.88,0,.99,.14,2.6,.52,teal)
for n in range(3):
 for i in range(3-n):solid((i-1+.5*n)*.54,0,1.075+n*.42,.54,.54,2.67,[cut,'D8984E'],8,1,pi/2)
for y in (-.82,.82):solid(0,y,1.25,1.86,.13,1.35,brass,4,.39)
emit('LogCart',4,0)
# Grounded construction kit. Layered slate footings, irregular paving and tiled roofs.
def footing():
 solid(0,0,.05,3.59,3.49,.17,['756554','94816A'],8,.95)
 for i in range(32):
  a=i*pi/16
  x,y=1.49*cos(a),1.43*sin(a)
  solid(x,y,.15,U(.15,.35),U(.2,.44),U(.07,.18),r.choice(['A18E72','746C5F','7C8049','716557']),6,.75,rz=a)
def house(x,y,z,w,d,h):
 for j in range(4):
  solid(x,y,z+.115+j*h/4,w,d,h/4,r.choice(['C3AD85','D1BA91','AF9D80']))
 for a in [-1,1]:
  for b in [-1,1]:solid(x+a*w*.49,y+b*d*.49,z+h*.5,.13,.13,h+.19,oak)
  for j in range(4):
   for col in range(6):
    solid(x+a*w*(.47-.126*j),y+d*((col+.5)/6-.5),z+h+.155*j+.11,w*.21,d*.183,.089,r.choice(['B45935','A44827','CC7244','C35E34','D87649']),4,1,0,a*.49)
 solid(x,y,z+h+.71,.24,d+.29,.16,copper,7,1,pi/2)
 solid(x,y-d*.5-.05,z+h*.46,.52,.12,h*.88,oak)
 solid(x,y-d*.5-.12,z+h*.55,.52,.06,.07,brass)
 for j in (-1,1):
  solid(x+j*w*.34,y-d*.5-.05,z+h*.57,.27,.11,.35,steel)
  solid(x+j*w*.34,y-d*.5-.12,z+h*.57,.18,.05,.21,light)
def crate(x,y,z):
 solid(x,y,z,.59,.59,.52,[cut,oak])
 for j in (-1,1):solid(x+j*.18,y,z,.076,.64,.54,steel)
init();footing()
house(0,.34,.15,2.48,1.94,1.35)
for j in (-1,1):
 crate(j*.93,-1.07,.46)
 crate(j*1.26,-.88,.99)
solid(.79,.82,2,.42,.43,1.28,slate)
solid(.79,.82,2.68,.54,.54,.16,basalt)
emit('Granary',-4,-6.15)
init();footing()
house(-.68,.79,.15,1.38,1.14,.94)
for j in range(6):
 x=-1.26+.5*j
 for i in range(4 if j<3 else 7):
  y=-1.24+.41*i
  solid(x,y,.17,.45,.40,U(.08,.175),r.choice(['71482E','864C2B','674124']),6,.86)
  if j<4:
   for a in [-1,1]:solid(x+.068*a,y,.32,.21,.32,U(.21,.37),r.choice(['659241','5C843A','82AB52']),6,.55,0,a*.45)
  else:
   for a in [-1,1]: solid(x+.114*a,y,.46,.18,.23,U(.45,.74),r.choice(['D5A134','E9B747','FFDC72']),5,.48,0,a*.12)
for side in [-1,1]:
 for j in range(5):solid(side*1.54,j*.73-1.46,.41,.1,.1,.54,oak)
 for h in (.33,.53):solid(side*1.54,0,h,.08,3.08,.078,cut)
emit('TerraceFarm',0,-6.15)
init();footing()
house(.42,.57,.15,1.66,1.45,1.12)
for j in range(5):
 solid(-1.04,.38,.31+j*.19,.32,1.56,.26,[oak,cut],8,1,pi/2)
for side in [-1,1]:
 solid(.51+side*.72,-.94,.41,.17,.33,.64,oak)
solid(.49,-.94,.66,1.97,.72,.15,cut)
solid(.32,-.93,.94,.19,1.07,1.07,steel,16,1,0,pi/2)
solid(.45,-.93,.94,.15,.34,.34,brass,10,1,0,pi/2)
emit('TimberMill',4,-6.15)
(P/'PassageModels.json').write_text(json.dumps(atlas,separators=(',',':')))
sc.world=bpy.data.worlds.new('Twilight')
sc.world.color=(.14,.17,.22)
bpy.ops.object.light_add(type='SUN',location=(1,-4,8))
bpy.context.object.data.energy=5.4
bpy.context.object.rotation_euler=(.48,-.52,-.6)
# Matte slate sweep for the model sheet only. Never export it to Studio.
bpy.ops.mesh.primitive_plane_add(size=90,location=(0,0,-.06))
sweep=bpy.context.object
sweep.name="Presentation | Blue slate"
mat=bpy.data.materials.new("Deep blue slate")
mat.diffuse_color=(.033,.083,.115,1)
sweep.data.materials.append(mat)
bpy.ops.object.light_add(type='AREA',location=(-2,-7,7))
soft=bpy.context.object
soft.data.energy=540
soft.data.shape='DISK'
soft.data.size=6
bpy.ops.object.camera_add(location=(3,-21,18))
cam=bpy.context.object;sc.camera=cam
cam.rotation_euler=(Vector((0,-2.9,1.0))-cam.location).to_track_quat('-Z','Y').to_euler()
cam.data.type='ORTHO';cam.data.ortho_scale=16.8
sc.render.engine='CYCLES';sc.cycles.samples=10;sc.cycles.use_denoising=True
sc.render.resolution_x=1500;sc.render.resolution_y=1170;sc.render.resolution_percentage=100
sc.render.filepath=str(P/'PassageModels.png')
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(P/'PassageModels.blend'))
bpy.ops.render.render(write_still=True)
