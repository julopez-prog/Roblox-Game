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
start('Forester',-3)
for s in (-1,1):
 b('Boot',dark,s*.19,-.05,.16,.29,.48,.3)
 b('Trouser',navy,s*.19,0,.43,.26,.31,.4)
 b('Glove',cedar,s*.48,-.12,.78,.23,.25,.26)
 b('Sleeve',sky,s*.45,0,1,.26,.36,.42,s*-.22)
b('Tunic',sky,0,0,.84,.72,.48,.74,n=8,tip=.86)
b('Belt',dark,0,0,.65,.74,.5,.124)
b('Buckle',gold,0,-.27,.65,.2,.05,.12)
b('Scarf',tile,0,0,1.18,.74,.52,.21)
b('Face','B87548',0,-.04,1.45,.61,.48,.49)
b('Braid',dark,0,.16,1.43,.66,.19,.53)
for x in [-.14,.14]:b('Eye',dark,x,-.29,1.47,.056,.04,.09)
b('Brim',gold,0,0,1.71,1.06,.99,.095,n=10)
b('Hat','F3941B',0,0,1.86,.82,.78,.28,n=10,tip=.54)
b('Band',navy,0,0,1.782,.81,.78,.085,n=10)
b('Haft',cedar,.57,-.22,.91,.082,.098,1.39,.21)
b('Steel',iron,.84,-.22,1.5,.46,.14,.28,.2)
b('Blade',cream,1.056,-.22,1.452,.092,.16,.38,.2)
end()
start('Storehouse',0)
b('Plinth',iron,0,0,.13,3.3,2.56,.26)
b('Mortise',cream,0,0,.9,2.98,2.24,1.48)
for x in (-1.39,-.52,.52,1.39):
 b('Pillar',cedar,x,0,.95,.15,2.35,1.61)
 b('Shoe',dark,x,0,.35,.21,2.38,.27)
for s in (-1,1):
 b('Door',cedar,s*.224,-1.18,.84,.431,.09,1.2)
 b('Crossbeam',gold,s*.226,-1.245,.84,.064,.06,1.15,-s*.34)
 b('Vent',navy,s*.96,-1.154,1.13,.56,.06,.4)
 for i in (-1,0,1):b('Louvre',sky,s*.96,-1.19,1.13+i*.108,.48,.05,.04)
 b('Roof',tile,s*.85,0,2,1.98,2.88,.17,s*.51)
 for j in range(7):b('Seam','F98338',s*.86,(j-3)*.43,2.09,1.99,.07,.06,s*.51)
 b('Fascia',gold,s*.85,-1.45,2.02,2.02,.09,.15,s*.51)
b('Loft',cedar,0,0,1.82,1.74,2.42,.52)
b('Loft',cedar,0,0,2.18,.76,2.42,.26)
b('Seal',gold,0,-1.29,1.98,.39,.12,.39,.785)
b('Ridge',dark,0,0,2.53,.19,2.95,.16)
for x in (-1.24,-.91):
 for z in (.17,.48):b('Timber','C57C43',x,-1.48,z,.31,.41,.29)
end()
start('Eastgate',3.8)
for s in (-1,1):
 b('Tower',cream,0,s*1.25,1,.97,.88,2)
 for z,c in [(.22,iron),(1.85,cedar),(2.1,tile)]:
  b('Cap',c,0,s*1.25,z,1.1,1,.24)
 b('Spire',gold,0,s*1.25,2.54,1.16,1.14,.69,n=6,tip=.14)
 b('Light',navy,.49,s*1.25,1.25,.07,.25,.57)
b('Gate beam',cedar,0,0,1.78,.82,2.71,.25)
b('Lintel',tile,0,0,2.05,.99,2.51,.31)
for s in (-1,1):b('Crest',sun,s*.54,0,2.02,.12,.45,.45)
end()
from mathutils import Euler
bpy.context.preferences.filepaths.save_version=0
bpy.ops.object.select_all(action='DESELECT')
for screen in bpy.data.screens:
 for area in screen.areas:
  if area.type=='VIEW_3D':
   v=area.spaces.active
   v.shading.type='SOLID'
   v.shading.color_type='MATERIAL'
   v.shading.show_cavity=True
   v.overlay.show_overlays=False
   v.region_3d.view_distance=12
   v.region_3d.view_location=Vector((0,0,1.25))
   v.region_3d.view_rotation=Euler((1.141,0,.35)).to_quaternion()
bpy.ops.wm.save_as_mainfile(filepath=str(p/'Saffron.blend'))
(p/'Saffron.json').write_text(json.dumps(atlas,separators=(',',':')))
print({k:v[0] for k,v in atlas.items()})
