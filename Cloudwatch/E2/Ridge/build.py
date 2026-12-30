"""Cloudmarch Ridgeline | run in Blender 5.x background mode, in its own process."""
from pathlib import Path
import bpy, random, math, json
from math import pi,sin,cos,exp
from mathutils import Vector,Euler,noise
P=Path(__file__).resolve().parent
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene
sc.render.fps=60
r=random.Random(714); U=r.uniform
atlas={}; materials={}
slate='596069'; basalt='343D48'; gray='858880'; cream='E7D1A3'; oak='82543D'; cut='B68853'; steel='414F5B'; copper='BB7847'; brass='E3AF55'; light='FFCF61'; blue='76E4ED';leaf='456648'
def init():
 global vv,tt,cols,parts
 vv=[];tt=[];cols=[];parts=[]
def face(a,b,c,color):
 if color not in cols:cols.append(color)
 tt.extend([a,b,c,cols.index(color)])
def shell(rings,col,cap=None):
 n=len(rings[0]);offset=len(vv)
 for ring in rings: vv.extend(ring)
 for j in range(len(rings)-1):
  for i in range(n):
   a=offset+j*n+i;b=offset+j*n+(i+1)%n
   c=col if isinstance(col,str) else col[(i+j)%len(col)]
   face(a,b,b+n,c);face(a,b+n,a+n,c)
 end=len(vv)-n
 for i in range(1,n-1):face(end,end+i,end+i+1,cap or (col if isinstance(col,str) else col[0]))
def solid(x,y,z,w,d,h,c,n=4,tip=1,rx=0,ry=0,rz=0):
 rot=Euler((rx,ry,rz)).to_matrix()
 pts=[(-1,-1),(1,-1),(1,1),(-1,1)] if n==4 else [(cos(2*pi*j/n),sin(2*pi*j/n)) for j in range(n)]
 shell([[tuple(Vector((x,y,z))+rot@Vector((u*w*scale/2,v*d*scale/2,a*h/2))) for u,v in pts] for a,scale in [(-1,1),(1,tip)]],c)
 if len(parts)<28:parts.append([x,y,z,w,d,h,rx,ry,rz,c,n,tip])
def emit(key,x,y):
 key+='_Focus'
 verts=[round(k*1000) for row in vv for k in row]
 assert len(tt)%4==0 and max(tt)<65536
 atlas[key]=[len(tt)//4,{'Body':[verts,tt,cols,parts]}]
 data=bpy.data.meshes.new(key);data.from_pydata(vv,[],[tt[i:i+3] for i in range(0,len(tt),4)]);data.update()
 for c in cols:
  if c not in materials:
   m=bpy.data.materials.new(c);m.use_nodes=True
   mat=m.node_tree.nodes.get('Principled BSDF')
   m.diffuse_color=tuple((v/255)**2.2 for v in bytes.fromhex(c))+(1,)
   mat.inputs['Base Color'].default_value=m.diffuse_color
   metal=c in (brass,steel,copper)
   mat.inputs['Roughness'].default_value=.29 if metal else .15 if c in (blue,'72BCBC') else .79
   mat.inputs['Metallic'].default_value=.76 if metal else 0
   if c in (light,blue):
    mat.inputs['Emission Color'].default_value=m.diffuse_color;mat.inputs['Emission Strength'].default_value=.32
   pattern=m.node_tree.nodes.new('ShaderNodeTexNoise');pattern.inputs['Scale'].default_value=12 if metal else 28
   bump=m.node_tree.nodes.new('ShaderNodeBump');bump.inputs['Strength'].default_value=.19;bump.inputs['Distance'].default_value=.025
   m.node_tree.links.new(pattern.outputs['Fac'],bump.inputs['Height']);m.node_tree.links.new(bump.outputs[0],mat.inputs['Normal'])
   materials[c]=m
  data.materials.append(materials[c])
 for i,f in enumerate(data.polygons):f.material_index=tt[i*4+3]
 obj=bpy.data.objects.new(key,data);sc.collection.objects.link(obj);obj.location=(x,y,0)
 return obj
def stone(x,y,z,w,h,c=gray):
 solid(x,y,z+h*.41,w,w*.81,h,c,6,.62,U(-.3,.3),U(-.4,.4),U(0,pi))
def pine(x,y,h):
 solid(x,y,h*.28,.11,.1,h*.56,oak,5)
 for j,c in enumerate(('1C4540','265749','487252','6F864F')):
  solid(x,y,h*(.37+.16*j),h*(.54-.082*j),h*(.50-.078*j),h*.44,c,9,.025,rz=j*.51)
def ridge(x,y,h,w):
 rings=[];n=13
 for j,(z,f) in enumerate([(0,1),(.24,.89),(.51,.61),(.56,.65),(.78,.36),(.86,.3),(1,.025)]):
  pts=[]
  for i in range(n):
   a=2*pi*i/n; d=w*f*U(.71,1.18)
   pts.append((x+d*cos(a)-z*.31,y+d*.87*sin(a)+z*.23,h*(z+(U(-.09,.09) if j>0 and j<6 else 0))))
  rings.append(pts)
 for j in range(6):
  for i in range(n):
   u,v=rings[j],rings[j+1];k=(i+1)%n
   for tri in [(u[i],u[k],v[i]),(v[i],u[k],v[k])]:
    a,b,c=map(Vector,tri);normal=(b-a).cross(c-a).normalized()
    high=(a.z+b.z+c.z)/3/h
    color=r.choice(['D9EBED','F5F0E5','AABCC8']) if high>.85-.16*normal.z else r.choice(([basalt,'474A51','555457'] if j<2 else [slate,'707579','84766D','938579']) if i%3 else ['4B545D','71716D'])
    o=len(vv);vv.extend(tri);face(o,o+1,o+2,color)
def cuttile(biome):
 init()
 land=[['7E9C50','99AB56','8A9C51','788F44','889E56'],['C18C55','C49961','BC8D58','D6A369','B5885E'],['54916D','5D9564','70A46A','548C62','689A6C'],['155568','1A7083','228296','24788C','237687']][biome]
 wet=biome==3
 n=10
 def ring(w,z):return [(a*w,b*w,z) for a,b in ((-.91,-1),(.91,-1),(1,-.91),(1,.91),(.91,1),(-.91,1),(-1,.91),(-1,-.91))]
 rim=[ring(w,z) for w,z in [(1.69,-2.94),(1.96,-1.87),(1.93,-1.65),(1.99,-.87),(1.98,-.37),(1.996,-.16),(1.96,-.02)]]
 for j in range(6):
  col=[[basalt,'3B424D'],[slate,'696259'],['47454B','534D49'],['815E42','79553E'],['986C42',cut],[land[0],land[2]]][j]
  shell(rim[j:j+2],col if not wet else ['12465E','1A6376'],land[3] if j==5 else basalt)
 parts.append([0,0,-1.2,3.96,3.96,2.32,0,0,0,land[0],4,1])
 def fb(x,y):
  return sum(noise.noise(Vector((x*2**k,y*2**k,biome+.8)),noise_basis='PERLIN_ORIGINAL')/2**k for k in range(4))
 h=[]
 for j in range(n+1):
  for i in range(n+1):
   x,y=i/n*3.82-1.91,j/n*3.82-1.91
   w=fb(x*.42,y*.39)
   h.append(.064+.145*fb(.8*x+w,y+.42*w)-.044*exp(-16*(x-.31*sin(2*y))**2))
 for _ in range(3):
  for j in range(1,n):
   for i in range(1,n):
    k=i+(n+1)*j;low=min([k-1,k+1,k-n-1,k+n+1],key=h.__getitem__)
    amount=max(0,h[k]-h[low]-.071)*.33;h[k]-=amount;h[low]+=amount
 for j in range(n+1):
  for i in range(n+1):
   x,y=(i/n-.5)*3.84,(j/n-.5)*3.84
   vv.append((x,y,max(-.009,h[i+(n+1)*j])*(.47 if wet else 1)))
   if i*j:
    t=len(vv)-1; c=land[r.randrange(5)]
    if wet and (i in (1,n) or j==n):c=r.choice(['4CABB5','72BCBC','419999'])
    face(t-n-2,t-n-1,t,c);face(t-n-2,t,t-1,c)
 if not wet:
  for i in range(24):
   x,y=U(-1.77,1.77),U(-1.77,1.77)
   if math.hypot(x,y)<.74:continue
   if i%3==0:stone(x,y,.068,U(.09,.29),U(.07,.23),r.choice([slate,gray,cream]))
   else:
    for j in range(4):
     a=j*1.48;l=U(.13,.28);t=len(vv)
     vv.extend([(x-.038,y,.054),(x+.038,y+.036,.06),(x+.115*cos(a),y+.125*sin(a),l)])
     face(t,t+1,t+2,r.choice(['EACB7D','DABA69',leaf] if biome==1 else ['577540','B4BC60','6D913E']))
     face(t+2,t+1,t,land[0])
    if i%4==0:solid(x,y,.208,.066,.066,.09,cream,5,.8)
 else:
  for i in range(22):
   x=U(-1.74,1.74);y=U(-1.88,1.88)
   solid(x,y,.07,U(.08,.38),.036,.012,'D8F5E1' if abs(x)>1.2 else '54AFBB',rz=U(-.35,.35))
 emit(['Meadow','Mesa','Fen','Torrent'][biome],biome*4.3,11)
for j in range(4):cuttile(j)
for i in range(3):
 init()
 if i==0:
  for a,b,h,w in [(-.76,.45,2.63,1.16),(.51,.56,3.75,1.21),(1.1,-.24,1.68,.73)]:ridge(a,b,h,w)
 elif i==1:
  for a in range(7):stone(U(-1,1),U(-.8,.8),0,U(.44,1.15),U(.55,1.4),basalt)
  for a in range(8):solid(U(-.67,.67),U(-.5,.5),.77,.33,.37,U(.65,1.43),[blue,'4D9389','ACD9CE'][a%3],6,.3,ry=U(-.46,.43))
 for j in range(17):stone(U(-1.62,1.62),U(-1.3,1.22),.04,U(.13,.49),U(.11,.48))
 for j in range(5 if i!=2 else 10):
  a=(j+.5)*2*pi/(5 if i!=2 else 10);pine(cos(a)*1.17,sin(a)*1.09-.27,U(.65,1.31) if i!=2 else U(1.14,2.55))
 emit(['Alpine','Lode','Forestbank'][i],i*4.5,16)
def workshop(i,l):
 init()
 metal=steel if l>1 else oak; accent=[light,blue,'C9AB69','FFA456',cream][i]
 solid(0,0,.09,2.85,2.5,.18,'61574C' if l==1 else slate)
 for k in range(9):stone(U(-1.36,1.36),U(-.9,1),.19,U(.16,.54),U(.14,.35))
 for x in (-1,1):
  solid(x,.21,.76,.16,.16,1.32,metal)
  solid(x,.21,1.43,.26,.24,.14,brass)
 solid(0,.21,1.45,2.36,.24,.18,cut if l==1 else steel)
 if i in (0,1,4):
  for j in range(6):
   a=pi*j/5;stone(1.14*cos(a),.63,.12,.96,1.04+.8*sin(a)+.17*l,slate if i!=1 else basalt)
  for x in (-.64,.64):solid(x,-.17,.83,.25,.36,1.37,oak if l==1 else gray)
  solid(0,-.16,1.55,1.76,.42,.27,cut if l==1 else cream)
  solid(0,-.11,.76,1.09,.11,1.22,'222027')
  solid(.45,-.33,1.24,.16,.15,.23,accent,6)
  for j in range(8):stone(U(-1.27,-.76),U(-1.15,-.44),.24,.23,.26,accent)
  if i==1:
   for x in (-1,-.61,.89):solid(x,-.79,.67,.35,.27,.93,blue,6,.19,ry=x*.36)
   for z in range(7):solid(1.18,-.06,.32+.18*z,.48,.06,.07,cut)
  for side in range(1 if l<3 else 2):
   x=(-.41+.82*side) if l==3 else 0
   for t in (-1,1):
    solid(x+t*.235,-.82,.24,.062,1.55,.09,steel)
    for y in (-.81,-1.08):solid(x+t*.266,y,.41,.29,.29,.11,basalt,10,1,ry=pi/2)
   solid(x,-.95,.61,.69,.56,.46,oak if l==1 else metal,4,1.17)
   for t in range(4):solid(x+(t%2-.5)*.28,-1.11+.21*(t//2),.87,.26,.19,.11,accent)
 elif i==2:
  for t in range(8):solid(-.95+t%3*.27,-.65,.34+t//3*.26,.29,.29,1.08,cut,9,rx=pi/2)
  solid(.73,-.77,.36,.66,.66,.53,oak,9)
  solid(.73,-.77,.72,.13,.13,.9,cut,ry=-.67)
  solid(.59,-.77,.89,.35,.13,.28,steel)
  for t in (-1,1):solid(t*.57,.41,1.61,1.48,1.21,.125,cream if l==1 else '985331',ry=t*.37)
  if l>=2:
   for j in range(12):
    a=j*pi/6
    solid(1.29,-.36+cos(a)*.59,.92+sin(a)*.59,.25,.18,.34,cut,rx=a)
    solid(1.29,-.36,.92,.083,1.1,.065,oak,rx=a)
 else:
  solid(-.63,-.49,.67,.96,.86,.97,'AA4925',8,.74)
  solid(-.63,-.49,1.17,.65,.57,.1,light,8)
  solid(.54,-.62,.39,.54,.52,.57,steel)
  solid(.54,-.62,.76,.89,.49,.21,'89999C')
  solid(0,.21,1.64,2.59,1.28,.14,'A35835' if l==1 else steel,rx=.15)
 if l>=2:
  solid(-1.1,.24,1.48,.28,.29,2.59,metal)
  solid(-.48,.22,2.5,1.87,.22,.2,brass)
  solid(-.63,.215,2.05,1.23,.15,.18,metal,ry=-.72)
  solid(.23,.18,2.44,.41,.41,.21,copper,12,rx=pi/2)
  solid(.23,.17,1.94,.038,.042,.9,brass)
  for x in (.78,1.16):
   solid(x,.68,1.19,.31,.31,1.99,steel,9)
   solid(x,.68,2.21,.34,.34,.17,accent,9)
 if l==3:
  for x in [-1.13,1.13]:
   solid(x,.83,1.82,.53,.54,3.31,basalt,8,.77)
   for z in [2.52,3.15,3.48]:solid(x,.83,z,.51,.51,.15,copper,8)
   solid(x,.83,3.58,.31,.31,.05,accent,8)
  if i==1:
   solid(0,.25,2.14,1.63,1.52,.86,'467B91',12,.52)
   solid(0,.25,2.78,.55,.55,1.14,blue,6,.1)
  if i in (2,3,4):
   for side in (-1,1):
    solid(side*.87,-.37,1.54,.24,.27,1.32,brass,ry=-side*.53)
    solid(side*.58,-.37,1.69,.25,.22,.92,steel,ry=.48*side)
    solid(side*.38,-.37,1.23,.24,.24,.54,blue if i==3 else gray,7,.1)
   solid(0,-.83,.44,1.43,.7,.27,basalt)
   for j in range(6):solid(-.61+.24*j,-.83,.63,.18,.69,.11,accent if j%3==0 else gray)
 return emit(['Aurum','Facet','Timber','Arc','Bore'][i]+str(l),i*4.21,(l-1)*3.6-2)
for i in range(5):
 for l in (1,2,3):workshop(i,l)
(P/'Ridge.json').write_text(json.dumps(atlas,separators=(',',':')))
# Bake a named root and child with deliberate anticipation and recovery into an FBX.
bpy.ops.object.armature_add(location=(18,10,0),enter_editmode=True)
rig=bpy.context.object;rig.name='ReachActor'
root=rig.data.edit_bones[0];root.name='HumanoidRootPart'
chest=rig.data.edit_bones.new('UpperTorso');chest.head=(0,0,1);chest.tail=(0,0,1.8);chest.parent=root
bpy.ops.object.mode_set(mode='POSE')
joint=rig.pose.bones['UpperTorso'];joint.rotation_mode='XYZ'
sc.frame_start=1;sc.frame_end=37
for f,angle,z in [(1,0,0),(5,-.18,.07),(13,.34,-.13),(23,1.47,-.65),(28,1.31,-.57),(37,1.48,-.66)]:
 joint.rotation_euler.x=angle;joint.location.y=z
 joint.keyframe_insert('rotation_euler',frame=f);joint.keyframe_insert('location',frame=f)
rig.animation_data.action.name='GuardFall'
frames=[]
for f in range(1,38):
 sc.frame_set(f);frames.append([round(joint.rotation_euler.x,4),round(joint.location.y,4)])
(P/'Motion.json').write_text(json.dumps(frames))
bpy.ops.object.mode_set(mode='OBJECT')
bpy.ops.export_scene.fbx(filepath=str(P/'GuardFall.fbx'),use_selection=True,add_leaf_bones=False,bake_anim=True,bake_anim_step=1,bake_anim_simplify_factor=0,object_types={'ARMATURE'})
sc.frame_set(1)
sc.render.engine='CYCLES';sc.cycles.samples=4;sc.cycles.use_denoising=True
sc.render.resolution_x=1350;sc.render.resolution_y=1080;sc.render.resolution_percentage=100
sc.world=bpy.data.worlds.new('Cloud deck');sc.world.color=(.24,.31,.44)
bpy.ops.object.light_add(type='SUN',location=(3,-2,20));sun=bpy.context.object;sun.rotation_euler=(.54,-.44,-.55);sun.data.energy=3.1;sun.data.angle=.19
bpy.ops.object.light_add(type='AREA',location=(12,-1,17));bpy.context.object.data.energy=1800;bpy.context.object.data.size=12
bpy.ops.object.camera_add(location=(16,-27,26));cam=bpy.context.object;cam.rotation_euler=(Vector((8,6.8,.67))-cam.location).to_track_quat('-Z','Y').to_euler()
cam.data.type='ORTHO';cam.data.ortho_scale=26;sc.camera=cam
sc.render.filepath=str(P/'Ridge.png')
bpy.ops.wm.save_as_mainfile(filepath=str(P/'Ridge.blend'))
bpy.ops.render.render(write_still=True)
