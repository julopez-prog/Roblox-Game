"""Render the eight playable assets with Blender from the saved Aster scene."""
from pathlib import Path
import bpy
from mathutils import Vector
p=Path(__file__).resolve().parent
scene=bpy.context.scene
scene.render.engine='CYCLES'
scene.cycles.samples=16
scene.cycles.use_denoising=True
scene.render.resolution_x=1400
scene.render.resolution_y=640
scene.render.resolution_percentage=100
scene.render.filepath=str(p/'Aster.png')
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
for x in [-8.5,-4.44,0,4.4,8.5]:
 radius=1.84 if x else 2.02
 base("Band",(x,0,-.163),radius,.139,bronze)
 base("Stone",(x,0,-.056),radius+.02,.11,slate)
bpy.ops.mesh.primitive_plane_add(size=200,location=(0,0,-.245))
bpy.context.object.data.materials.append(material("Mist",(.015,.039,.073)))
def aim(obj,at):
 obj.rotation_euler=(Vector(at)-obj.location).to_track_quat('-Z','Y').to_euler()
for pt,col,w,z in [((-3,-5,7),(1,.85,.67),870,5),((4,1,6),(.56,.72,1),945,3),((0,-6,3),(.6,.78,1),250,4)]:
 bpy.ops.object.light_add(type='AREA',location=pt)
 l=bpy.context.object
 l.data.energy=w
 l.data.color=col
 l.data.size=z
 aim(l,(0,0,1))
bpy.ops.object.camera_add(location=(3.4,-24,16))
cam=bpy.context.object
cam.data.type='ORTHO'
cam.data.ortho_scale=21.6
aim(cam,(0,1.74,1.19))
scene.camera=cam
bpy.ops.render.render(write_still=True)
