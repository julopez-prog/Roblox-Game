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
# Sunward scout captain, surveyor's brass and ceramic kiln
start("Mira",0)
jade="19777A"; hair="372431"; skin="C57648"; shade="25243B"
for s in [-1,1]:
 b("Boot",shade,s*.177,-.044,.163,.3,.42,.31)
 b("Knee",navy,s*.176,0,.437,.264,.31,.35)
 b("Boot trim",gold,s*.177,0,.27,.295,.385,.05)
 b("Linen",cream,s*.398,0,.98,.26,.36,.48,-s*.24)
 b("Glove",cedar,s*.455,-.06,.77,.205,.275,.27,n=8)
 b("Guard",jade,s*.39,0,1.165,.33,.44,.14,n=8)
 b("Rim",gold,s*.39,0,1.11,.345,.46,.05,n=8)
b("Coat",jade,0,0,.789,.814,.59,.796,n=8,tip=.79)
b("Waist",dark,0,0,.748,.76,.56,.116)
b("Clasp",gold,0,-.296,.749,.164,.046,.14,.785)
b("Sash",tile,0,-.273,1.016,.543,.057,.114,-.49)
b("Mantle","173B53",0,.22,.8,.96,.377,.988,n=8,tip=.78)
b("Collar",gold,0,0,1.238,.706,.56,.126,n=8)
b("Head",skin,0,-.048,1.56,.758,.708,.635,n=10,tip=.929)
b("Hair",hair,0,.06,1.826,.883,.773,.428,n=10,tip=.84)
b("Knot",hair,0,.39,2.032,.488,.45,.379,n=10)
b("Band",gold,0,.377,2,.505,.459,.075,n=10)
for s in [-1,1]:
 b("Side lock",hair,s*.342,-.185,1.627,.117,.176,.47,s*.14,n=7)
 b("Drop",gold,s*.376,-.204,1.387,.077,.077,.141,n=7)
 b("Iris",shade,s*.145,-.383,1.562,.086,.039,.119,n=8)
 b("Highlight","FFFEDE",s*.145+.016,-.405,1.586,.022,.02,.028)
 b("Brow",hair,s*.15,-.38,1.682,.142,.041,.031,s*-.12)
b("Smile","833734",0,-.403,1.417,.14,.023,.029)
b("Turban",jade,0,-.047,1.864,.99,.888,.282,n=12,tip=.831)
b("Gold braid",gold,0,-.047,1.778,.978,.903,.054,n=12)
b("Sun disk",gold,0,-.514,1.884,.218,.051,.218,.785)
b("Jewel","DCF7EC",0,-.55,1.884,.123,.034,.123,.785)
b("Plume","FC7641",.343,-.21,2.13,.157,.135,.559,.41,n=8,tip=.07)
b("Compass staff",cedar,.54,-.27,.88,.061,.061,1.753,n=8)
b("Beacon",gold,.54,-.27,1.855,.213,.178,.233,n=8,tip=.5)
b("Prism","A9FFDC",.54,-.27,2.037,.148,.121,.224,n=6,tip=.15)
end()
start("Foundry",3.4)
b("Basalt","524957",0,0,.24,2.76,2.25,.47)
b("Ochre plaster","D18B55",0,0,.93,2.5,2.08,1.21)
b("Kiln",shade,-.56,-1.08,.76,.94,.17,.93)
for i in range(4):
 b("Glaze",["712D28","CF4623","FF8832","FFE17C"][i],-.56,-1.186-i*.025,.53,.75-i*.148,.06,.415-i*.061)
for j in range(6):
 b("Tile","39636D",0,(j-2.5)*.4,1.58,2.73,.387,.194)
for i in range(7):
 b("Stack","9F4C33" if i%2==0 else "B7643A",.56,.35,1.62+i*.191,.91-i*.056,.79-i*.04,.192)
b("Ash",shade,.56,.35,2.95,.754,.691,.231)
for x in [-1.16,.037,1.16]:b("Beams",cedar,x,-1.04,.996,.1,.145,1.254)
for j in range(4):b("Bars",iron,.586,-1.09,.68+.173*j,.74,.074,.127)
end()
start("Skyglass",-3.4)
b("Base",iron,0,0,.187,2.623,2.61,.37,n=10)
b("Tower",cream,0,0,.955,1.913,1.913,1.361,n=10,tip=.838)
for i in range(10):
 a=i*.6283
 b("Arch",navy,.86*math.sin(a),.86*math.cos(a),1,.24,.124,.62,a=-a)
for i in range(5):
 b("Crown",gold if i==0 else jade,0,0,1.664+.21*i,2.123-.19*i,2.123-.19*i,.22,n=12,tip=.92)
b("Dome",gold,0,0,2.722,.839,.839,.351,n=10,tip=.12)
b("Lens",navy,.26,-.63,2.374,.507,1.862,.435,a=.4)
b("Glass","A1FFEE",.624,-1.493,2.374,.449,.03,.38,a=.4)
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
bpy.ops.wm.save_as_mainfile(filepath=str(p/'Lantern.blend'))
(p/'Lantern.json').write_text(json.dumps(atlas,separators=(',',':')))
print({k:v[0] for k,v in atlas.items()})
