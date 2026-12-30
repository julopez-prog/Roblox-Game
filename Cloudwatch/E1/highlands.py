"""Sunward escarpment. Local metric coordinates, Z up. Bake in Blender with Saffron.blend open."""
import bpy, json, math, random
from pathlib import Path
from mathutils import Vector, Euler
from mathutils.noise import noise
from math import sin,cos,pi,hypot
p=Path(__file__).resolve().parent
seed=1755
rng=random.Random(seed)
v=[];tris=[];cols=[];pal=[]
def vertex(x,z,h):
 v.append((x,-z,h))
 return len(v)-1
def tint(base,f):
 return ''.join('%02X'%max(0,min(255,round(int(base[i:i+2],16)*f))) for i in [0,2,4])
def tri(a,b,c,color):
 if color not in pal:pal.append(color)
 tris.append((a,b,c));cols.append(pal.index(color))
def quad(a,b,c,d,color,second=None):
 tri(a,b,c,color);tri(a,c,d,second or color)
def fbm(x,z):
 return sum(noise(Vector((x*.31*2**i,z*.31*2**i,seed*.0123)),noise_basis='PERLIN_NEW')*.51**i for i in range(4))
def river(z):return -6.32+.42*cos(z*1.22)+.93*sin(z*.63)+max(0,z-2)*.51
def channel(x,z):return abs(x-river(z))-(.93+max(0,z)*.117)
def hill(x,z):
 n=fbm(x,z)
 ridge=max(0,min(1,(-z-4.25)/3.35))**1.4
 rim=max(0,(abs(x)-8)*.45)
 return max(.0,ridge*(2.8+2.1*n+.94*cos(1.51*x)) +rim*(.55+n)+.075*n)
def cast(x,z):
 return min([1]+[.67+max(0,hypot((x-a-.31)*.83,z-b-.45)-r*.73)*.44 for a,b,r in [(-2,0,1.86),(-5,-4,1.56),(7,-2.1,1.48),(6,3.2,1.37),(3,0,1.44)]])
N=42;M=34;grid={};heights={};channels={}
for j in range(M+1):
 for i in range(N+1):
  a,b=i/N*2-1,j/M*2-1
  x=a*10.96*(1-.239*abs(b)**3)+rng.uniform(-.15,.15)
  z=b*8.55*(1-.155*abs(a)**3)+rng.uniform(-.125,.125)
  x+=.25*sin(z*1.4)*a**6
  c=channel(x,z)
  heights[i,j]=hill(x,z)
  grid[i,j]=vertex(x,z,0)
  channels[i,j]=c
# Two thermal creep passes above the habitable terrace
for step in range(2):
 dh=dict.fromkeys(grid,0.)
 for (i,j),y in heights.items():
  for d in [(i-1,j),(i+1,j),(i,j-1),(i,j+1)]:
   excess=max(0,y-heights.get(d,y)-.59)*.11
   dh[i,j]-=excess;dh[d]=dh.get(d,0)+excess
 for k in heights:heights[k]+=dh[k]
for k,idx in grid.items():
 x,y,_=v[idx];c=channels[k]
 h=heights[k]*min(1,max(0,c*1.15))-.24*min(1,max(0,(.36-c)*2.1))
 if c<0:h=-.235+rng.uniform(-.018,.018)
 v[idx]=(x,y,h)
for j in range(M):
 for i in range(N):
  a,b,c,d=[grid[k] for k in [(i,j),(i,j+1),(i+1,j+1),(i+1,j)]]
  x,y,h=v[a];z=-y
  bank=sum(channels[k] for k in [(i,j),(i+1,j),(i+1,j+1),(i,j+1)])*.25
  slope=max(v[l][2] for l in (a,b,c,d))-min(v[l][2] for l in (a,b,c,d))
  moisture=fbm(x*.47,z*.47)+max(0,1.2-bank)*.46
  t='9CA95C' if x>2.9 else '799B53' if moisture<.22 else '658851'
  if x>4 and z<2.56:t='BB975F'
  if h>.41:t='697B61'
  if slope>.37 or h>1.08:t='777576' if moisture<.2 else '646575'
  if h>2.84:t='D7E3E1'
  if bank<.5:t='C5B58A'
  if bank<0:t='55B7AF' if bank>-.35 else '258A9D' if bank>-.87 else '216E89'
  shade=cast(x,z)*(.98+min(.07,fbm(x,z)*.1))
  quad(a,b,c,d,tint(t,shade),tint(t,shade*rng.uniform(.96,1.04)))
edge=[(0,j) for j in range(M)]+[(i,M) for i in range(N)]+[(N,j) for j in range(M,0,-1)]+[(i,0) for i in range(N,0,-1)]
prev=[grid[k] for k in edge]
for depth,factor,color in [(.38,1.009,'876044'),(.78,.98,'9F7452'),(1.89,.95,'635458'),(2.36,.83,'414357'),(3.83,.7,'384558')]:
 ring=[]
 for k in edge:
  x,y,h=v[grid[k]];s=factor+rng.uniform(-.016,.016)
  ring.append(vertex(x*s,-y*s,-depth*rng.uniform(.9,1.12)))
 for i,k in enumerate(edge):
  t=('75D0D1' if i%4==1 else '3BA1AE') if channels[k]<0 and k[1]==M else color
  quad(prev[i-1],ring[i-1],ring[i],prev[i],tint(t,rng.uniform(.88,1.08)))
 prev=ring
def rock(x,z,y,r,h,col):
 n=6;ring=[]
 for i in range(n):
  a=i*2*pi/n
  ring.append(vertex(x+r*cos(a),z-r*sin(a),y))
 top=vertex(x+.14*r,z-.18*r,y+h)
 for j in range(n):tri(ring[j-1],ring[j],top,col)
for _ in range(350):
 x=rng.uniform(-9.1,9.1);z=rng.uniform(-6.75,7.5);c=channel(x,z)
 if c<0 or abs(z)<.8 or -3<x<4.2 and -4.85<z<5.74:continue
 if c<.72:
  rock(x,z,-.19,rng.uniform(.12,.37),rng.uniform(.24,.55),rng.choice(['94836A','B2A086','686971']))
 elif z<-4.9 or x>7.8:
  rock(x,z,hill(x,z)-.24,rng.uniform(.24,.65),rng.uniform(.53,1.56),rng.choice(['575967','7F7970','566B60']))
 else:
  for j in range(3):rock(x+j*.072,z+.04*j,0,.052,rng.uniform(.11,.27),rng.choice(['B8BF62','A6BC5A','557549']))
mesh=bpy.data.meshes.new('Windward basin')
mesh.from_pydata(v,[],tris)
obj=bpy.data.objects.new('Saffron | watershed 1755',mesh)
bpy.context.scene.collection.objects.link(obj)
# Baked face colours also survive the Studio mesh path.
att=mesh.color_attributes.new(name='Exposure',type='BYTE_COLOR',domain='CORNER')
for poly,i in zip(mesh.polygons,cols):
 val=[(int(pal[i][j:j+2],16)/255)**2.2 for j in (0,2,4)]+[1]
 for l in poly.loop_indices:att.data[l].color=val
for collection,target in [('Eastgate',(3,0,.04)),('Storehouse',(1,-4,.1)),('Forester',(-3.02,-2.99,.02))]:
 c=bpy.data.collections[collection]
 shift=Vector(target)-Vector(({'Forester':-3,'Storehouse':0,'Eastgate':3.8}[collection],0,0))
 for ob in c.objects:
  ob.location+=shift
  attr=ob.data.color_attributes.new(name='Exposure',type='BYTE_COLOR',domain='CORNER')
  for d in attr.data:d.color=ob.data.materials[0].diffuse_color
for area in bpy.context.screen.areas:
 if area.type=='VIEW_3D':
  view=area.spaces.active
  view.region_3d.view_distance=27
  view.region_3d.view_rotation=Euler((.86,0,.27)).to_quaternion()
  view.shading.color_type='VERTEX'
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(p/'Saffron-Highlands.blend'))
pack=[list(round(c*1000) for xyz in v for c in xyz),[c for tr,i in zip(tris,cols) for c in (*tr,i)],pal,[]]
(p/'Relief.json').write_text(json.dumps({'Relief_Focus':[len(tris),{'Body':pack}]},separators=(',',':')))
print('Relief',len(tris),'triangles',len(pal),'colours')
