import bpy, math, json
from pathlib import Path
root=Path(__file__).resolve().parent
coll=bpy.data.collections.new("Cloudmarch • model library")
bpy.context.scene.collection.children.link(coll)
items={}
def model(name):
 global parts
 parts=[]
 items[name]=parts
def shape(x,y,z,w,d,h,c,n=4,tip=1,angle=0):
 parts.append([x,y,z,w,d,h,c,n,tip,angle])
def box(x,y,z,w,d,h,c):
 shape(x,y,z,w,d,h,c)
def roof(x,y,z,w,h,c):
 shape(x,y,z,w,w,h,c,4,.035)
wood='91533B'; leaf='368849'; gold='FFC442'; trim='FF813A'; white='FFFADE'; ink='243054'
model('Cloud')
box(0,0,1.32,4.05,4.05,2.64,'B3CBEA')
for x,y,r,h,c in [(-.87,-.8,2.5,3.53,'F0F8FF'),(.74,.78,2.85,3.94,'DFEDFF'),(.91,-1.06,2.06,3.42,'F8FBFF'),(-1,1.15,2.1,3.11,'D1E5FB'),(-.34,.06,2.55,4.52,'FFFFFF')]:
 shape(x,y,1.8+h/2-1,r,r,h-1.8,c,5,.71,x*.35)
model("City")
box(0,0,.18,3.1,2.68,.38,'DAAC69')
for x,y,size,h in [(-.6,.4,1.46,2.1),(.74,.31,1.06,1.31),(-.36,-.72,1.2,1.04),(.78,-.77,.86,.76)]:
 box(x,y,.35+h/2,size,size,h,white)
 roof(x,y,.35+h+size*.31,size*1.22,size*.64,trim)
 box(x,y-size/2-.02,.35+h*.36,.28,.06,h*.52,ink)
 box(x+size/2+.02,y,.35+h*.55,.06,.21,.35,ink)
box(-.6,.4,3.52,.075,.075,1.4,wood)
box(-.19,.4,3.99,.8,.09,.4,trim)
model('Peak')
for x,y,r,h in [(0,.36,3.25,3.54),(1,-.56,2.05,1.84),(-.84,-.93,1.96,2.1)]:
 shape(x,y,h*.34,r,r,h*.68,'B66239',5,.37,.3)
 shape(x,y,h*.84,r*.37,r*.37,h*.32,'FFEBBD',5,.03,.3)
model('Forest')
for i,(x,y) in enumerate([(-1,-.77),(.86,-.88),(-.63,1),(.94,.86),(.02,.02)]):
 h=1.18+i*.21
 box(x,y,h*.36,.32,.32,h*.72,wood)
 shape(x,y,h,1.17,1.2,1.35,('377634','74B533','289159')[i%3],4,.74,.22*i)
 roof(x,y,h+.76,1,.52,'A9D538')
model('Field')
for x,y in [(-1,.65),(-.71,.51),(.77,-1),(1,-.74)]:
 shape(x,y,.24,.19,.19,.5,'82AF30',4,.1)
box(.81,-1,.51,.25,.25,.19,white)
model('Fruit')
box(0,0,.36,1.55,1.3,.72,wood)
for i in range(3):
 for j in range(2):
  shape(i*.49-.5,j*.54-.24,.85,.46,.46,.46,('FC8426','FFD12A')[j],5,.68)
model('Yak')
box(0,0,.82,1.72,.9,.83,'B87347')
for x in [-.54,.54]:
 for y in [-.29,.29]:box(x,y,.35,.28,.27,.7,ink)
box(.87,0,1.17,.83,.96,.93,wood)
box(1.31,0,1,.36,.7,.45,'FFCC9E')
for y in [-.57,.57]:roof(.84,y,1.65,.3,.5,white)
for name in ['Warrior','Defender','Archer','Rider','Swordsman','Knight','Guard']:
 model(name)
 z=.58 if name in ['Rider','Knight'] else 0
 if z:parts.extend(items['Yak'])
 for x in [-.31,.31]:box(x,0,z+.32,.43,.54,.65,ink)
 box(0,0,z+.95,1.3,.85,1,trim)
 box(0,0,z+1.72,1.16,1.05,.92,'FFCB94')
 box(0,0,z+2.18,1.38,1.22,.41,ink)
 shape(0,0,z+2.51,1.18,1.08,.45,trim,4,.56)
 for x in [-.24,.24]:box(x,-.547,z+1.78,.12,.052,.2,ink)
 box(0,-.55,z+1.37,1.19,.17,.29,trim)
 box(-.73,-.44,z+1,.84,.34,1.14 if name=='Warrior' else 1.58,gold)
 box(-.73,-.64,z+1,.56,.12,.8,ink)
 box(.9,0,z+1.28,.18,.18,1.78,wood)
 shape(.9,0,z+2.35,.41,.32,1.05,'D3EBFA',4,.04)
 if name=='Archer':box(.91,0,1.42,.13,.88,.15,gold)
 if name in ['Guard','Knight','Swordsman']:box(0,0,z+2.86,.24,1,.55,gold)
model('Mill')
box(0,0,.8,1.51,1.43,1.6,white);roof(0,0,2,1.85,.84,wood)
box(0,-.84,1.7,2.6,.13,.24,gold);box(0,-.86,1.7,.24,.14,2.6,gold)
model('Spark')
shape(0,0,.24,.56,.56,.5,gold,5,.04)
shape(0,0,-.24,.56,.56,.5,'FF6622',5,2)
# Generate the same faceted solids in Blender and export a compact instance stream.
for index,(name,parts) in enumerate(items.items()):
 verts=[];faces=[];colors=[]
 for x,y,z,w,d,h,c,n,tip,angle in parts:
  base=len(verts)
  for side in (0,1):
   for k in range(n):
    a=angle+math.pi/n+k*math.tau/n
    r=(tip if side else 1)*(.70710678 if n==4 else .5)
    verts.append((x+w*r*math.cos(a),y+d*r*math.sin(a),z+h*(side-.5)))
  faces.extend([tuple(base+j for j in reversed(range(n))),tuple(base+n+j for j in range(n))])
  for k in range(n):
   t=(k+1)%n
   faces.append((base+k,base+t,base+t+n,base+k+n))
  colors.extend([c]*(n+2))
 mesh=bpy.data.meshes.new('CM '+name)
 mesh.from_pydata(verts,[],faces)
 palette=list(dict.fromkeys(colors))
 for c in palette:
  mat=bpy.data.materials.get('CM '+c) or bpy.data.materials.new('CM '+c)
  mat.diffuse_color=tuple((int(c[j:j+2],16)/255)**2.2 for j in (0,2,4))+(1,)
  mesh.materials.append(mat)
 for f,c in zip(mesh.polygons,colors): f.material_index=palette.index(c)
 obj=bpy.data.objects.new(name,mesh)
 obj.location=(10+index%5*5,index//5*5,0)
 coll.objects.link(obj)
scene=bpy.data.scenes.new("Cloudmarch")
scene.collection.children.link(coll)
scene.display.shading.color_type='MATERIAL'
scene.render.engine='BLENDER_WORKBENCH'
camera=bpy.data.objects.new("Library view",bpy.data.cameras.new("Orthographic"))
scene.collection.objects.link(camera)
from mathutils import Vector
camera.location=(34,-25,32)
camera.rotation_euler=(Vector((20,7,1))-camera.location).to_track_quat('-Z','Y').to_euler()
camera.data.type='ORTHO'
camera.data.ortho_scale=40
scene.camera=camera
bpy.data.libraries.write(str(root/'Cloudmarch.blend'),{scene},compress=True)
print(scene.name,len(scene.objects))
(root/'CloudKit.luau').write_text('return {\n'+''.join(name+'='+json.dumps(parts,separators=(',',':')).replace('[','{').replace(']','}')+',\n' for name,parts in items.items())+'}\n')
print(len(items),sum(len(p) for p in items.values()))
