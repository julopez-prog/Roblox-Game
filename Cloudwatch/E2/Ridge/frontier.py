"""Author field pieces and their ruined counterparts in Blender. Run with Blender -b --factory-startup."""
from pathlib import Path
P=Path(__file__).resolve().parent
# Share the authoring primitives, palette and Roblox export format with Ridge.
exec((P/'build.py').read_text(encoding='utf8').split('def pine(')[0])
def stall(x,y,c):
 for a in (-.57,.57):
  for b in (-.34,.34):solid(x+a,y+b,.7,.078,.08,1.4,oak)
 solid(x,y-.21,.37,1.29,.54,.66,[oak,cut])
 for i in range(7):
  for j in (-1,1):
   solid(x+(i-3)*.21,y+j*.285,1.45,.213,.69,.066,c if i%2==0 else 'FFEBC7',4,1,-.39*j)
  solid(x+(i-3)*.21,y-.605,1.24,.213,.067,.18,c if i%2==0 else 'FFEBC7')
  solid(x+(i-3)*.17,y-.29,.784,.16,.19,.2,['F6AC32','C9432B','78A53A'][i%3],6,.72)
def district(i):
 if i==0:
  solid(0,0,.085,3.35,3.13,.18,['A39685','C1AF8E'],8)
  stall(-.81,.6,'CD5140');stall(.87,.14,'407E92')
  for j in range(3):
   solid(-1+j*.52,-.97,.32,.42,.41,.49,[oak,cut],8,.86)
   solid(-1+j*.52,-.97,.56,.47,.47,.086,steel,8)
 elif i==1:
  solid(0,0,.12,3.45,3.06,.25,'865839')
  for j in range(6):
   for k in range(5):
    x=-1.39+j*.55;y=-1.15+k*.54
    if j<3 and k>2:continue
    solid(x,y,.38,.43,.36,.48,[leaf,'96AC44'] if j<3 else ['DDA239','F5C566'],5,.64,0,U(-.15,.15))
  for y in [-1.43,1.43]:
   solid(0,y,.48,3.45,.09,.11,cut)
   for x in [-1.57,0,1.57]:solid(x,y,.35,.11,.11,.74,oak)
  solid(-.82,.76,.72,1.18,1.06,1,cream)
  solid(-.82,.21,.71,.44,.07,.87,oak)
  for j in [-1,1]:solid(-.82+j*.37,.76,1.43,.98,1.43,.16,'B55436',4,1,0,j*.64)
 elif i in (3,4,5):
  # slate training hall, watchtower and timber hunting lodge
  color=['244F87','138280','9E4137'][i-3]
  solid(0,0,.12,3.42,3.35,.26,['776A58','AE9A79'],8)
  h=1.32 if i!=4 else 2.5
  w=2.6 if i!=4 else 1.69
  solid(0,0,h*.5+.23,w,1.78,h,[cream,'DCC399'] if i!=5 else [oak,cut])
  for x in [-w*.5,w*.5]:
   for y in [-.92,.92]:solid(x,y,.22+h*.5,.21,.21,h+.12,oak)
  for j in (-1,1):
   solid(0,j*.57,h+.61,w+.66,1.44,.17,color,4,1,-.58*j)
   for x in (-w*.36,w*.36):
    solid(x,-.91,h*.65+.18,.31,.12,.44,steel)
    solid(x,-.98,h*.65+.18,.18,.08,.34,light)
   solid(0,j*1.17,h+.24,w+.68,.12,.13,brass)
  solid(0,0,h+1.03,w+.66,.17,.16,brass)
  solid(0,-.93,.74,.67,.11,1.04,'4B3229')
  solid(.72,.12,h+1.38,.074,.074,1.57,oak)
  solid(1.09,.10,h+1.91,.74,.086,.46,color)
  if i==4:
   for k in range(5):solid((k-2)*.51,-1.12,1.89,.35,.38,.37,cream)
   for z in [1.62,1.82]:solid(0,0,z,2.58,2.5,.22,slate)
   for a in [0,1.57]:solid(0,-1.38,2.18,.20,.12,.74,'90FFE5',4,1,0,a)
  if i==3:
   for j in [-1,1]:
    solid(j*1.3,0,1.12,.68,1.98,1.91,slate)
    solid(j*1.3,0,2.19,.62,1.57,.58,color,4,.46)
    solid(0,-1.16,1.52,.117,.12,1.36,light,4,1,0,.70*j)
  if i==5:
   for j in range(3):solid(-1.18+j*.25,-1.12,.51,.135,.143,1.03,oak,5,.85,0,j*.14)
   for j in [-1,1]:solid(.79,-1.17,.66,.18,.12,1.19,cream,4,1,0,j*.76)
 else:
  for j in range(3):
   solid(0,0,.2+j*.38,3.86-j*.06,.69-j*.06,.38,['A59585','BCB5A5'])
   for a in range(4):solid(-1.41+a*.93,0,.23+j*.38,.87,.73-j*.06,.33,r.choice(['8C8A82','B3AA92','D4C8AD']))
  solid(0,0,1.21,3.93,.95,.19,'615A56')
  for j in range(6):solid(-1.62+j*.65,0,1.48,.41,.81,.43,cream)
  for x in [-1.56,1.56]:solid(x,0,.64,.45,1,1.28,slate)
  solid(-1.55,0,2.14,.071,.072,1.88,oak)
  solid(-1.13,0,2.79,.84,.08,.51,'327AC6')
for i,name in enumerate(['Market','Croft','Palisade','Barracks','Outpost','Lodge']):
 init(); district(i); emit(name,(i-2.5)*4,3)
 tt=tt.copy()
 vv=[(x+.13*z,y,min(z,.15)+max(0,z-.15)*(.32+.2*sin(2*x+1.2*y))) for x,y,z in vv]
 cols=[bytes(int(a*.42) for a in bytes.fromhex(c)).hex() for c in cols]
 parts=[[x,y,z*.39,w,d,h*.39,rx,ry,rz,'534544',n,t] for x,y,z,w,d,h,rx,ry,rz,c,n,t in parts]
 for j in range(3):solid(U(-.68,.65),U(-.64,.61),.46,.15,2.05,.14,'392621',4,1,.29,0,j*1.12)
 emit('Wreck'+name,(i-2.5)*4,-.75)
for i,name in enumerate(['Rushes','Goldgrass']):
 init()
 for bunch in range(10):
  x,y=U(-1.5,1.5),U(-1.52,1.52)
  for j in range(6):
   a=U(0,6.28);h=U(.16,.53);x0=x+.19*cos(a);y0=y+.19*sin(a);k=len(vv)
   vv.extend([(x0-.073*sin(a),y0+.073*cos(a),.04),(x0+.073*sin(a),y0-.073*cos(a),.04),(x0+.22*cos(a),y0+.22*sin(a),h)])
   col=r.choice(['7FA740','A6C958','54854B','517432'] if not i else ['C39D50','B6823D','E2CC74'])
   face(k,k+1,k+2,col);face(k+2,k+1,k,col)
 for j in range(6):solid(U(-1.53,1.53),U(-1.53,1.53),.131,.081,.092,.164,'F9D776' if i else 'F6E6AB',5,.76)
 emit(name,i*4-2,-4.3)
(P/'Frontier.json').write_text(json.dumps(atlas,separators=(',',':')))
sc.world=bpy.data.worlds.new('Twilight')
sc.world.color=(.14,.17,.22)
bpy.ops.object.light_add(type='SUN',location=(1,-4,8))
bpy.context.object.data.energy=5.4
bpy.context.object.rotation_euler=(.48,-.52,-.6)
bpy.ops.object.camera_add(location=(3,-21,18))
cam=bpy.context.object;sc.camera=cam
cam.rotation_euler=(Vector((0,0,.46))-cam.location).to_track_quat('-Z','Y').to_euler()
cam.data.type='ORTHO';cam.data.ortho_scale=26
sc.render.engine='CYCLES';sc.cycles.samples=5;sc.cycles.use_denoising=True
sc.render.resolution_x=1880;sc.render.resolution_y=830;sc.render.resolution_percentage=100
sc.render.filepath=str(P/'Frontier.png')
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(P/'Frontier.blend'))
bpy.ops.render.render(write_still=True)
