"""Bake ruined variants from the exact intact building meshes. Run with Blender -b --factory-startup."""
from pathlib import Path
P=Path(__file__).resolve().parent
# Share the authoring primitives, palette and Roblox export format with Ridge.
exec((P/'build.py').read_text(encoding='utf8').split('def pine(')[0])
assets={}
for p in [P.parent/'Aster.json',P.parent/'Crown'/'Crown.json',P/'Ridge.json']:
 assets.update(json.loads(p.read_bytes()))
def ash(c):
 rgb=bytes.fromhex(c)
 return bytes(min(255,int(a*m)+k) for a,m,k in zip(rgb,(.44,.34,.31),(14,10,14))).hex().upper()
def cave(x,y,z):
 # Preserve the foundations, shear upper floors and cave in the eastern wall.
 level=max(0,z-.16)
 dx=min(1,max(0,.52+x*.8+y*.12))
 return (x+.115*level,y-.07*level,min(.16,z)+level*(.7-.51*dx+.07*sin(y*6+x*3)))
for i,name in enumerate(['Aureole']+['Haven'+str(n) for n in range(1,6)]+[k+str(n) for k in ['Aurum','Facet','Timber'] for n in [1,2,3]]):
 init()
 verts,tris,colors,proxy=assets[name+'_Focus'][1]['Body']
 vv=[cave(*(k/1000 for k in verts[j:j+3])) for j in range(0,len(verts),3)]
 tt=tris[:];cols=[ash(c) for c in colors]
 for x,y,z,w,d,h,rx,ry,rz,c,n,t in proxy[:12]:
  parts.append([*cave(x,y,z),w,d,h*.53,rx,ry+.16,rz,ash(c),n,t])
 radius=1.22 if i<6 else 1.03
 for j in range(10):
  a=j*.63+U(-.13,.13)
  solid(radius*cos(a),radius*sin(a),.134,U(.28,.55),U(.19,.46),U(.15,.35),r.choice(['443E41','856857','5D5554','7D6E63']),5,.69,U(-.3,.3),U(-.3,.3),a)
 for j in range(4):
  solid(.24+j*.189,-.66+j*.29,.43,.165,1.54,.16,['3C2825','694335'][j%2],4,1,.42,-.06,1.14+j*1.32)
 for j in range(6):
  solid(U(-.4,.75),-.84+U(-.22,.36),.35,U(.13,.29),.21,U(.17,.38),['FF7930','E44114'][j%2],5,.23,0,.51,j)
 emit("Wreck"+name,(i%5-2)*4,(1-i//5)*4)
(P/'Wrecks.json').write_text(json.dumps(atlas,separators=(',',':')))
sc.world=bpy.data.worlds.new('Twilight')
sc.world.color=(.14,.17,.22)
bpy.ops.object.light_add(type='SUN',location=(1,-4,8))
bpy.context.object.data.energy=3.4
bpy.context.object.rotation_euler=(.48,-.52,-.6)
bpy.ops.object.camera_add(location=(3,-21,18))
cam=bpy.context.object;sc.camera=cam
cam.rotation_euler=(Vector((0,0,.46))-cam.location).to_track_quat('-Z','Y').to_euler()
cam.data.type='ORTHO';cam.data.ortho_scale=21
sc.render.engine='CYCLES';sc.cycles.samples=5;sc.cycles.use_denoising=True
sc.render.resolution_x=1280;sc.render.resolution_y=660;sc.render.resolution_percentage=100
sc.render.filepath=str(P/'Wrecks.png')
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(P/'Wrecks.blend'))
bpy.ops.render.render(write_still=True)
