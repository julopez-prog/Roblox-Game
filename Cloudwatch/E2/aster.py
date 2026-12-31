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
  b('Spire',c,x,y,z*s,w*s,w*s,h*s,n=8,tip=t)
 b('Gilt window',gold,x,y-s*.313,.67*s,.242*s,.057*s,.58*s)
 b('Glass',aqua,x,y-s*.334,.692*s,.149*s,.06*s,.43*s)
start('Aureole',0)
for z,w,h,c in [(.086,3.62,.18,navy),(.2,3.42,.099,gold),(.327,3.24,.169,cream),(.79,2.41,.88,'D99E73'),(1.25,2.65,.106,gold),(1.46,2.54,.327,'713663')]:
 b('Tier',c,0,0,z,w,w,h,n=8,tip=.91)
for j in range(3): b('Porch',cream,0,-1.62+.088*j,.147+.119*j,1.29-j*.082,.482,.162)
for i in [-1,1]:
 spire(1.195*i,-.772,.947)
 spire(1.09*i,.612,1.23)
 for j in range(3):
  b('Wing',gold if j%2==0 else sun,i*(.683+j*.245),-.046,2.252+.145*j,.237,.21,1.182-j*.045,i*(.47+.1*j),6,.09)
 b('Jamb',gold,.411*i,-1.111,.795,.121,.23,.967)
b('Portal',navy,0,-1.143,.745,.74,.18,.89)
b('Sunstone',sun,0,-1.242,1.208,.486,.181,.458,n=6,tip=0)
for z,w,h,c,t in [(1.781,1.37,.49,cream,1),(2.021,1.54,.14,gold,1),(2.29,1.49,.415,blue,.81),(2.641,1.213,.323,'1CAFD0',.59),(2.88,.725,.194,aqua,.12),(3.052,.268,.38,gold,0)]:
 b('Dome',c,0,0,z,w,w,h,n=12,tip=t)
for j in [-1,0,1]: b('Clerestory',navy,j*.322,-.622+abs(j)*.069,1.757,.156,.116,.295)
end()
start('Starbridge',-4.44)
for j in range(11):
 b('Plank',('CC8749','ECAD69','B06A3C')[j%3],0,-1.81+j*.362,.073,2.54,.337,.147)
for side in [-1,1]:
 b('Truss',dark,side*1.159,0,-.102,.196,4,.32)
 for y in [-1.869,0,1.869]:
  b('Pier',cedar,1.205*side,y,.059,.228,.233,1.339)
  b('Cap',gold,1.205*side,y,.71,.283,.286,.122)
 for z in [.354,.602]: b('Rail',cedar,side*1.218,0,z,.139,4,.112)
 b('Waymark',sun,.238*side,.01,.158,.555,.124,.035,a=-side*.48)
end()
start('Opal',4.4)
for i,(x,y,h,c,e) in enumerate([(-.94,.04,2.5,blue,aqua),(.087,.21,4.58,indigo,'89DFFF'),(.958,.039,2.96,'9846B5',pink),(-.3,-.691,1.87,'1589AB',aqua),(.61,-.82,1.11,indigo,'CAA2FF')]):
 diamond(x,y,0,1.485 if i==1 else .96,h,c,e,x*.169)
end()
start('Ember',-8.5)
for j in range(3):
 x=(j-1)*.913
 h=1.956-abs(x)*.677
 b('Mesa','AD5544',x,.07,h*.5,1.69,1.89,h,n=6,tip=.787)
 b('Seam','FFAC63',x,.07,h,1.454,1.55,.26,n=6)
 b('Spur','D66739',x,.07,h+.293,1.37,1.36,.399,n=6,tip=.66)
diamond(.13,-.81,0,.64,1.729,'D2468B','FF9B7D',.22)
end()
start('Reeds',8.5)
for j in range(7):
 x=-1.1+.357*j
 z=.815+.418*math.sin(j*3.77)
 b('Stem','2F8C76',x,.23*math.cos(j),z*.5,.115,.113,z,x*.227)
 b('Rush',gold,x+x*.097,.23*math.cos(j),z,.148,.153,.383,x*.23)
for x in [-.657,.178,.72]:
 b('Lily','2CAE95',x,-.71+.373*math.sin(x*5),.044,.831,.716,.083,n=7)
diamond(.31,-.636,.081,.318,.573,indigo,pink)
end()
start('Crownwood',0)
for x,y,h in [(-.76,.33,2.54),(.216,.437,3.275),(.92,-.39,1.93)]:
 b('Bark',cedar,x,y,.45,.296,.302,.9)
 for j,c in enumerate(['135A58','1D987C','78D578']):
  b('Crown',c,x,y,h*(.398+.172*j),1.53-j*.24,1.53-j*.24,h*.54,n=5,tip=.01)
for j in range(2):
 b('Stack',cedar,-.453,-.912+j*.348,.186,1.53,.33,.349)
 b('Rings',cream,.335,-.912+j*.348,.186,.054,.267,.286)
end()
# Arrange the editable collection without moving the local delivery pivot.
for obj in collection.objects: obj.location.y+=4.09
start('SunwardGuard',-4.44)
for k in [-1,1]:
 b('Greave',navy,k*.23,0,.378,.362,.452,.707)
 b('Boot',dark,k*.23,-.087,.18,.4,.613,.347)
 b('Bracer',brass,k*.514,0,1.15,.32,.42,.675,-.173*k)
 b('Pauldron',gold,k*.524,0,1.504,.475,.62,.298,n=6,tip=.7)
b('Cloak','C34229',0,.29,1.07,1.07,.247,1.278,n=6,tip=.67)
b('Armor',blue,0,0,1.095,1.05,.8,1.06,n=8,tip=.839)
b('Belt',gold,0,0,.874,1.075,.851,.127,n=8)
b('Visor',navy,0,-.06,1.921,.967,.947,.729,n=8)
b('Helm',iron,0,-.059,2.208,1.137,1.14,.445,n=8,tip=.604)
b('Brow',gold,0,-.06,2.053,1.157,1.15,.112,n=8)
b('Plume',tile,0,.084,2.472,.204,.828,.268)
b('Eyes',aqua,0,-.534,1.943,.52,.057,.061)
for w,y,c in [(1,-.54,gold),(.796,-.595,blue),(.272,-.66,sun)]:
 b('Shield',c,-.49,y,1.041,w,.144,w,r=.785)
b('Spear',dark,.879,0,1.26,.095,.099,2.39)
b('Tip',aqua,.879,0,2.49,.273,.22,.357,n=6,tip=0)
end()
for obj in collection.objects: obj.location.y+=4.09
start('Waylight',4.4)
for z,w,h,c in [(.1,1.7,.194,navy),(.24,1.33,.155,brass),(.38,1.175,.139,sun),(.628,.649,.416,indigo)]: b('Seal',c,0,0,z,w,w,h,n=8)
diamond(0,0,.836,.955,1.63,'2AB8E7',aqua)
for side in [-1,1]:
 b('Fan',gold,side*.618,0,1.427,.256,.226,1.459,side*.418,6,.11)
end()
for obj in collection.objects: obj.location.y+=4.09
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
   v.region_3d.view_distance=23
   v.region_3d.view_location=Vector((0,2.1,1.25))
   v.region_3d.view_rotation=Euler((.98,0,.148)).to_quaternion()
bpy.ops.wm.save_as_mainfile(filepath=str(p/'Aster.blend'))
(p/'Aster.json').write_text(json.dumps(atlas,separators=(',',':')))
print({k:v[0] for k,v in atlas.items()})
