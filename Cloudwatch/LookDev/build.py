"""Run in background Blender, in a new factory scene. Reuses Cloudmarch export triangles."""
import bpy as b, math as m, json, pathlib, numpy as np
from mathutils import Vector
here=pathlib.Path(__file__).resolve().parent
root=here.parent/'E2'
data={}
for file in ['Aster.json','Ridge/Ridge.json','Crown/Crown.json','Ridge/Frontier.json']:
 data.update(json.loads((root/file).read_bytes()))
b.ops.wm.read_factory_settings(use_empty=True)
s=b.context.scene
s.render.engine='CYCLES'
s.cycles.samples=12
s.cycles.use_denoising=True
s.cycles.max_bounces=5
s.view_settings.view_transform='AgX'
s.view_settings.look='AgX - Medium High Contrast'
s.view_settings.exposure=.15
s.render.resolution_x=1360
s.render.resolution_y=864
s.render.resolution_percentage=100
s.render.image_settings.file_format='PNG'
s.render.filepath=str(here/'FirstLight.png')
s.render.use_persistent_data=False
s.world=b.data.worlds.new('Ninomaru • Cloudmarch light rig')
s.world.use_nodes=True
N=s.world.node_tree.nodes.new
L=s.world.node_tree.links.new
hd=N('ShaderNodeTexEnvironment')
hd.image=b.data.images.load(str(pathlib.Path(b.utils.system_resource('DATAFILES'))/'studiolights/world/forest.exr'))
hd.image.pack()
w,h=hd.image.size[:]
rgb=np.array(hd.image.pixels[:],dtype=float).reshape(h,w,4)
v,u=np.unravel_index(rgb[:,:,:3].sum(axis=2).argmax(),(h,w))
# Blender latitude-longitude EXR. Rotate the lookup direction around Z.
key=m.radians(217)
skyAz=(.5-(u+.5)/w)*m.tau
el=((v+.5)/h-.5)*m.pi
mapping=N('ShaderNodeMapping')
mapping.inputs['Rotation'].default_value[2]=skyAz-key
tex=N('ShaderNodeTexCoord')
L(tex.outputs['Generated'],mapping.inputs[0])
L(mapping.outputs[0],hd.inputs[0])
bg=s.world.node_tree.nodes.get('Background')
L(hd.outputs[0],bg.inputs[0])
bg.inputs[1].default_value=.46
mapping.location=(-545,0);tex.location=(-765,0);hd.location=(-290,0)
b.ops.object.light_add(type='SUN',location=(-9,-8,11))
sun=b.context.object
sun.data.energy=2.45
sun.data.angle=m.radians(4)
sun.data.color=(1,.88,.73)
sun.rotation_euler=Vector((m.cos(key)*m.cos(el),m.sin(key)*m.cos(el),m.sin(el))).to_track_quat('Z','Y').to_euler()
s['Key azimuth']=217.
s['Key elevation']=m.degrees(el)
s['HDRI credit']='Greg Zaal / Poly Haven / Ninomaru Teien, CC0, Blender bundled forest.exr'
s['Revision']='M2 · First light'
mats={}
def mat(code,kind):
 k=code+kind
 if k in mats:return mats[k]
 base=tuple((x/255)**2.2 for x in bytes.fromhex(code))+(1,)
 a=b.data.materials.new(kind+' '+code)
 a.diffuse_color=base
 a.use_nodes=True
 nt=a.node_tree
 sh=nt.nodes.get('Principled BSDF')
 sh.inputs['Base Color'].default_value=base
 sh.inputs['Metallic'].default_value={'bronze':.82,'steel':.91}.get(kind,0.)
 r={'water':.14,'wet':.28,'glass':.16,'bronze':.39,'steel':.32,'leaf':.64,'soil':.87}.get(kind,.69)
 t=nt.nodes.new('ShaderNodeTexNoise')
 t.location=(-760,50);t.inputs['Scale'].default_value=14 if kind!='water' else 4
 t.inputs['Detail'].default_value=4
 t.inputs['Roughness'].default_value=.55
 t.inputs['Distortion'].default_value=.18
 q=nt.nodes.new('ShaderNodeMapRange');q.location=(-440,205)
 q.inputs['To Min'].default_value=r-.1;q.inputs['To Max'].default_value=r+.1
 nt.links.new(t.outputs['Fac'],q.inputs[0]);nt.links.new(q.outputs[0],sh.inputs['Roughness'])
 bump=nt.nodes.new('ShaderNodeBump');bump.location=(-405,-110)
 bump.inputs['Strength'].default_value=.24;bump.inputs['Distance'].default_value=.045
 nt.links.new(t.outputs['Fac'],bump.inputs['Height']);nt.links.new(bump.outputs[0],sh.inputs['Normal'])
 if kind in ('leaf','glass','water'):
  sh.inputs['Subsurface Weight'].default_value={'water':.035,'glass':.12,'leaf':.08}[kind]
  sh.inputs['Subsurface Radius'].default_value=(.5,1,.76)
  sh.inputs['Subsurface Scale'].default_value=.024
 if kind=='glass':
  sh.inputs['Emission Color'].default_value=base
  sh.inputs['Emission Strength'].default_value=.44
 mats[k]=a
 return a
def mesh(key,x,y,z=0,scale=1,angle=0):
 for category,(coords,idx,palette,_) in data[key+'_Focus'][1].items():
  pts=np.asarray(coords).reshape(-1,3)/1000
  faces=np.asarray(idx).reshape(-1,4)
  geom=b.data.meshes.new(key)
  geom.from_pydata(pts.tolist(),[],faces[:,:3].tolist());geom.update()
  obj=b.data.objects.new(key,geom);s.collection.objects.link(obj)
  obj.location=(4*x,4*y,z);obj.scale=(scale,)*3;obj.rotation_euler[2]=m.radians(angle)
  for code in palette:
   kind='water' if key=='Torrent' else 'soil' if key=='Meadow' else 'leaf' if code in ['265749','1C4540','487252','6F864F'] else 'glass' if code in ['76E4ED','60F4F2','1CAFD0'] else 'bronze' if code in ['FFB535','FFE579','E3AF55','FFCF61','BB7847'] else 'steel' if code in ['414F5B','89999C'] else 'stone'
   geom.materials.append(mat(code,kind))
  for f,row in zip(geom.polygons,faces):f.material_index=int(row[3])
for x in range(-2,3):
 for y in range(-1,3):
  wet=x==-1
  mesh('Torrent' if wet else 'Meadow',x,y,-.25 if wet else 0,1,(x+2*y)%4*90)
  if y==2 and not wet:mesh('Alpine',x,y,0,.94+.1*m.sin(x),x*49)
  if y==1 and x in (-2,0,2): mesh('Forestbank',x,y,0,1.03)
  if y==-1 and x in (-2,0,1,2):mesh('Rushes',x-.15,y,0,.9)
mesh('Aureole',0,0,0,1.13)
mesh('Starbridge',-1,0,.05,1,90)
mesh('Timber2',-2,0)
mesh('Arc3',1,1)
mesh('Bore2',2,0)
mesh('Lode',2,-1,0,.89)
mesh('SunwardGuard',.1,-1,0,.96)
mesh('Market',1,0)
mesh('Croft',1,-1)
mesh('Forestbank',-2,-1,0,.9)
b.ops.mesh.primitive_plane_add(size=1000,location=(0,0,-3.1))
b.context.object.data.materials.append(mat('16465E','wet'))
b.ops.object.camera_add(location=(15,-26,23))
cam=b.context.object
cam.rotation_euler=(Vector((0,2,.2))-cam.location).to_track_quat('-Z','Y').to_euler()
cam.data.type='ORTHO';cam.data.ortho_scale=31
s.camera=cam
for area in b.context.screen.areas:
 if area.type=='VIEW_3D':
  area.spaces.active.region_3d.view_perspective='CAMERA'
  area.spaces.active.shading.color_type='MATERIAL'
b.context.preferences.filepaths.save_version=0
b.ops.wm.save_as_mainfile(filepath=str(here/'FirstLight.blend'),compress=True)
print('Rig',m.degrees(el),len(mats),len(s.objects))
b.ops.render.render(write_still=True)
