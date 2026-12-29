import bpy, math
from pathlib import Path
root=Path(__file__).parent
bpy.ops.wm.read_factory_settings(use_empty=True)
def mat(name,rgb):
    m=bpy.data.materials.new(name)
    m.diffuse_color=(*rgb,1)
    m.use_nodes=True
    bs=m.node_tree.nodes.get('Principled BSDF')
    bs.inputs['Base Color'].default_value=m.diffuse_color
    return m
blue=mat('Deep tide',(.018,.095,.14))
foam=mat('Salt stone',(.82,.74,.55))
brass=mat('Copper',(.85,.31,.065))
light=mat('Signal', (1,.65,.08))
bs=light.node_tree.nodes.get('Principled BSDF')
bs.inputs['Emission Color'].default_value=(1,.38,.025,1)
bs.inputs['Emission Strength'].default_value=2
def tier(name,z,h,r,t,m,x=0,y=0):
    bpy.ops.mesh.primitive_cone_add(vertices=8,radius1=r,radius2=t,depth=h,location=(x,y,z+h/2))
    o=bpy.context.object
    o.name=name
    o.data.materials.append(m)
tier('Foot',0,.13,.62,.56,blue)
tier('Tide line',.13,.05,.56,.55,brass)
tier('Tower',.18,.58,.47,.32,foam)
tier('Belt',.76,.16,.33,.30,blue)
tier('Crown',.92,.12,.31,.49,brass)
tier('Gallery',1.04,.08,.49,.49,blue)
tier('Lantern',1.12,.42,.24,.24,light)
for i in range(4):
    a=i*math.pi/2
    tier('Post',1.12,.42,.035,.035,blue,.34*math.cos(a),.34*math.sin(a))
tier('Canopy',1.54,.25,.51,.09,blue)
tier('Finial',1.79,.15,.09,.01,brass)
for area in bpy.context.screen.areas:
    if area.type=='VIEW_3D':
        area.spaces.active.shading.color_type='MATERIAL'
        area.spaces.active.region_3d.view_distance=4
        area.spaces.active.region_3d.view_location=(0,0,1)
bpy.ops.object.select_all(action='DESELECT')
bpy.ops.wm.save_as_mainfile(filepath=str(root/'Beacon.blend'))
bpy.ops.export_scene.gltf(filepath=str(root/'Beacon.glb'),export_format='GLB')
