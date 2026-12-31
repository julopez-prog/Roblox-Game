"""Run in Blender background mode. Mesh and lower cost Studio parts share pivots."""
from pathlib import Path
import bpy, math, json
from mathutils import Vector
p=Path(__file__).resolve().parent
bpy.ops.wm.read_factory_settings(use_empty=True)
atlas={}
mats={}
navy='213451'; gold='FFB535'; cedar='93492C'; dark='492E31'; tile='DA5127'
cream='FFE2A4'; sky='42AEAC'; sun='FFE579'; iron='7683A2'
def start(name,x):
 global origin,parts,vs,tris,pal,collection
 origin=x
 parts,vs,tris,pal=[],[],[],[]
 collection=bpy.data.collections.new(name)
 bpy.context.scene.collection.children.link(collection)
def b(tag,c,x,y,z,w,d,h,r=0,n=4,tip=1,a=0):
 if c not in mats:
  m=bpy.data.materials.new(c)
  m.diffuse_color=[(int(c[i:i+2],16)/255)**2.2 for i in (0,2,4)]+[1]
  m.use_nodes=True
  shader=next(n for n in m.node_tree.nodes if n.type=="BSDF_PRINCIPLED")
  shader.inputs['Base Color'].default_value=m.diffuse_color
  shader.inputs['Roughness'].default_value=.51
  if c in (gold,iron):
   shader.inputs['Metallic'].default_value=.42
  mats[c]=m
 if n==4:bpy.ops.mesh.primitive_cube_add(size=1)
 else:bpy.ops.mesh.primitive_cone_add(vertices=n,radius1=.5,radius2=.5*tip,depth=1)
 o=bpy.context.object
 o.name=tag
 for group in list(o.users_collection):group.objects.unlink(o)
 collection.objects.link(o)
 o.data.materials.append(mats[c])
 o.scale=w,d,h
 o.location=x+origin,y,z
 o.rotation_euler=(0,r,a)
 bpy.context.view_layer.update()
 mesh=o.data
 mesh.calc_loop_triangles()
 offset=len(vs)//3
 for v in mesh.vertices:
  vs.extend(round(t*1000) for t in (o.matrix_world@v.co-Vector((origin,0,0))))
 if c not in pal:pal.append(c)
 for t in mesh.loop_triangles:tris.extend([offset+i for i in t.vertices]+[pal.index(c)])
 parts.append([x,y,z,w,d,h,0,r,a,c,n,tip])
def end():
 atlas[collection.name+'_Focus']=[len(tris)//4,{'Body':[vs,tris,pal,parts]}]

# Opal glass buttresses, gilded observatory, split deck and three skyline profiles.
aqua='60F4F2'; blue='116DA1'; indigo='443890'; pink='FF74C4'; brass='D18A38'
def diamond(x,y,z,w,h,c,edge,tilt=0):
 b('Prism',c,x,y,z+h*.31,w,w,h*.62,tilt,5,.83)
 b('Facet',edge,x+math.sin(tilt)*h*.5,y,z+h*.805,w*.83,w*.83,h*.39,tilt,5,.01)
 b('Glint','CCFFFF',x-w*.17,y-w*.45,z+h*.4,.046,.027,h*.39,tilt)
def spire(x,y,s):
 for z,w,h,c,t in [(.55,.64,1.10,cream,1),(1.10,.77,.117,gold,1),(1.48,.84,.7,blue,0),(1.895,.142,.25,gold,.06)]:
  b('Spire',c,x,y,1.06+z*s,w*s,w*s,h*s,n=8,tip=t)
 b('Gilt window',gold,x,y-s*.313,1.06+.67*s,.242*s,.057*s,.58*s)
 b('Glass',aqua,x,y-s*.334,1.06+.692*s,.149*s,.06*s,.43*s)

# Twin ranks. Friendly silhouettes face left of centre. Rivals carry a high crown.
allies=['Longbow','Pikeman','Warden','Falconer','Seraph']
bosses=['Harrier','Cinder','Reef','Rime','Tempest']
for elite,roster in enumerate([allies,bosses]):
 for j,name in enumerate(roster):
  start(name,(j-2)*3.6)
  cloth=(['147481','176AB0','4B489C','3F7663','8A459F'],['853461','A32C29','375096','354569','462C7A'])[elite][j]
  light=(['82F3CA','69D9FE','D9C1FF','EADD82','F8DFFF'],['FF8EA1','FFAE37','50DFFF','C5F3FF','EA6AFF'])[elite][j]
  trim='FFDA84' if not elite else 'EF895F'
  metal='283252' if not elite else '2B183A'
  for sign in [-1,1]:
   x=sign*.255
   b('Boot',metal,x,-.065,.19,.394,.615,.392,n=8,tip=.89)
   b('Greave',trim,x,-.075,.344,.398,.532,.074,n=8)
   b('Armour',cloth,sign*.553,0,1.15,.406,.675,.475,-sign*.18,8,.74)
   b('Gorget',trim,sign*.569,0,1.027,.43,.64,.084,-sign*.18,8)
   b('Gauntlet',metal,sign*.63,-.24,.847,.3,.35,.32,n=8)
  for z,w,h,col,t in [(.655,1.22,.55,cloth,.74),(.407,1.26,.08,trim,.96),(.93,1,.13,metal,1),(1.15,.99,.39,cloth,1.1),(1.38,1.1,.12,trim,1),(1.645,1.02,.454,metal,1),(1.82,1.17,.148,trim,.95),(1.99,1.11,.25,cloth,.65)]:
   b('Livery',col,0,0,z,w,w*.87,h,n=8,tip=t)
  b('Visor',light,0,-.458,1.659,.594,.109,.089)
  b('Kite',trim,0,-.462,1.111,.316,.098,.31,.785)
  b('Heart',light,0,-.524,1.111,.186,.081,.19,.785)
  b('Cloak',cloth,0,.397,.836,1.32,.33,1.245,n=7,tip=.69)
  b('Plume',light,0,.06,2.181,.25,.657,.374,n=6,tip=.32)
  if elite:
   for d in [-1,1]:
    b('Antler',trim,.54*d,0,2.064,.256,.28,.749,d*(.89-j*.082),6,.27)
    diamond(.752*d,0,2.219,.226,.392,cloth,light,d*.33)
  if j in (2,4) and not elite or elite and j==4:
   for d in [-1,1]:
    for i in range(3):
     b('Quill',light if i%2==0 else trim,d*(.846+i*.175),.42,1.72-i*.13,.314,.22,1.285-i*.103,d*(.489+i*.278),6,.06)
  if (j==0 and not elite) or (elite and j==2):
   for d in [-1,1]:
    b('Bow',trim,.84,-.48,1.07+d*.433,.098,.156,.986,d*.48)
   b('String',cream,.617,-.48,1.07,.026,.03,1.75)
   for i in range(3): b('Fletching',light,-.467-.088*i,.375,1.743,.074,.165,.937,-.27)
  else:
   b('Haft',cedar,.772,-.302,1.041,.109,.115,2.081,n=7)
   if j==3 and elite:
    b('Hammer',iron,.77,-.302,1.971,1.052,.624,.649)
    for d in [-1,1]:b('Band',light,.77+d*.392,-.302,1.971,.102,.649,.668)
   else:
    b('Hilt',trim,.772,-.302,1.917,.43,.224,.106)
    diamond(.772,-.302,1.982,.298,.678,cloth,light)
  if j in (1,2) or elite and j==0:
   for y,w,col in [(-.465,1.02,trim),(-.556,.858,cloth),(-.61,.412,light)]:
    b('Shield',col,-.546,y,.933,w,.12,w,.785)
  end()
  for obj in collection.objects:obj.location.y+=3.64*elite
for j,col in enumerate(['49DEB6','F9974D','56DFFF','C1D4FF','E9A8FF']):
 start('Haven'+str(j+1),3.6*(j-2))
 for z,w,h,c,t in [(.397,1.08,.81,'41366B',2.48),(.863,2.81,.146,gold,1),(.988,2.89,.158,col,.93)]:
  b('Terrace',c,0,0,z,w,w,h,n=7,tip=t)
 for i in [-1,0,1]:
  spire(.552*i,0,.63 if i else .955)
 for i in [-1,1]:
  diamond(i*.82,-.477,1.056,.433,.71+.104*j,indigo,col,i*.26)
 end()
 for obj in collection.objects:
  obj.location.y+=7.28
bpy.context.preferences.filepaths.save_version=0
bpy.ops.object.select_all(action='DESELECT')
for screen in bpy.data.screens:
 for area in screen.areas:
  if area.type=='VIEW_3D':
   a=area.spaces.active
   a.shading.color_type='MATERIAL'
   a.shading.show_cavity=True
   a.overlay.show_overlays=False
   a.region_3d.view_distance=21
   a.region_3d.view_location=Vector((0,3.5,1.22))
   a.region_3d.view_rotation=__import__('mathutils').Euler((1.1,0,.065)).to_quaternion()
bpy.ops.wm.save_as_mainfile(filepath=str(p/'Crown.blend'))
(p/'Crown.json').write_text(json.dumps(atlas,separators=(',',':')))

"""Render the eight playable assets with Blender from the saved Aster scene."""
from pathlib import Path
import bpy
from mathutils import Vector
p=Path(__file__).resolve().parent
scene=bpy.context.scene
scene.render.engine='CYCLES'
scene.cycles.samples=8
scene.cycles.use_denoising=True
scene.render.resolution_x=1620
scene.render.resolution_y=1100
scene.render.resolution_percentage=100
scene.render.filepath=str(p/'Crown.png')
scene.world=bpy.data.worlds.new("Slate")
scene.world.color=(.085,.13,.205)
def material(name,rgb):
 m=bpy.data.materials.new(name)
 m.diffuse_color=(*rgb,1)
 m.use_nodes=True
 shader=next(n for n in m.node_tree.nodes if n.type=="BSDF_PRINCIPLED")
 shader.inputs["Base Color"].default_value=m.diffuse_color
 return m
def bevel(o,size):
 m=o.modifiers.new("Edge light",'BEVEL')
 m.width=size
 m.segments=2
for o in list(scene.objects):
 if o.type=='MESH':bevel(o,.018)
def base(name,at,radius,h,mat):
 bpy.ops.mesh.primitive_cylinder_add(vertices=64,radius=radius,depth=h,location=at)
 o=bpy.context.object
 o.name=name
 o.data.materials.append(mat)
 bevel(o,.018)
slate=material("Slate inlay",(.033,.088,.138))
bronze=material("Amber edge",(.63,.30,.075))
for y in (0,3.64,7.28):
 for i in range(-2,3):
  x=i*3.6
  base("Band",(x,y,-.163),1.51,.139,bronze)
  base("Stone",(x,y,-.056),1.53,.11,slate)
bpy.ops.mesh.primitive_plane_add(size=200,location=(0,0,-.245))
bpy.context.object.data.materials.append(material("Mist",(.015,.039,.073)))
def aim(obj,at):
 obj.rotation_euler=(Vector(at)-obj.location).to_track_quat('-Z','Y').to_euler()
for pt,col,w,z in [((0,8,8),(.54,.69,1),1700,7),((-3,-5,7),(1,.85,.67),870,5),((4,1,6),(.56,.72,1),945,3),((0,-6,3),(.6,.78,1),250,4)]:
 bpy.ops.object.light_add(type='AREA',location=pt)
 l=bpy.context.object
 l.data.energy=w
 l.data.color=col
 l.data.size=z
 aim(l,(0,0,1))
bpy.ops.object.camera_add(location=(2,-23,18))
cam=bpy.context.object
cam.data.type='ORTHO'
cam.data.ortho_scale=18.6
aim(cam,(0,3.65,1.32))
scene.camera=cam
bpy.ops.render.render(write_still=True)
