import bpy, math
from pathlib import Path
root=Path(__file__).resolve().parent
col=bpy.data.collections.new("Tidewatch • Cutter")
bpy.context.scene.collection.children.link(col)
parts=[]
def box(name,xyz,size,rgb,angle=0):
    import bmesh
    mesh=bpy.data.meshes.new(name)
    bm=bmesh.new()
    bmesh.ops.create_cube(bm,size=1)
    bm.to_mesh(mesh)
    bm.free()
    obj=bpy.data.objects.new(name,mesh)
    col.objects.link(obj)
    obj.location=xyz
    obj.scale=size
    obj.rotation_euler.y=math.radians(angle)
    m=bpy.data.materials.new(name)
    m.diffuse_color=tuple((c/255)**2.2 for c in rgb)+(1,)
    mesh.materials.append(m)
    parts.append(obj)
box('Keel',(0,0,.1),(1.65,.72,.2),(33,47,67))
box('Rail',(0,0,.26),(2,.88,.18),(180,83,42))
box('Deck',(0,0,.39),(1.8,.8,.09),(255,191,99))
box('Mast',(-.35,0,1.08),(.09,.09,1.55),(58,38,39))
for i in range(5):
    box('Canvas',(.22-i*.09,-.01,.58+i*.235),(1.15-i*.18,.11,.24),(255,240,197))
box('Pennant',(-.62,0,1.77),(.61,.12,.24),(12,191,185))
bpy.data.libraries.write(str(root/'Cutter.blend'),{col})
for o in parts:o.location.x+=4
print('Cutter ready',len(parts))
