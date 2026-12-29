"""Vector board for Figma. Run after exporting the Blender library."""
import math,json,re
from pathlib import Path
from fontTools.ttLib import TTFont
from fontTools.pens.svgPathPen import SVGPathPen
base=Path(__file__).parent
kit={k:json.loads(v.replace('{','[').replace('}',']')) for k,v in re.findall(r'^(\w+)=(.*),$',(base/'CloudKit.luau').read_text(),re.M)}
font=TTFont('C:/Windows/Fonts/arialbd.ttf')
glyphs=font.getGlyphSet()
def group(name,x=0,y=0):
 out.append(f'<g id="{name}" transform="translate({x} {y})">')
def end():out.append('</g>')
def box(x,y,w,h,c,r=0):
 out.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="#{c}"/>')
def txt(x,y,text,size,c='FFFFFF'):
 scale=size/font['head'].unitsPerEm
 names=[font.getBestCmap()[ord(a)] for a in text]
 width=sum(glyphs[n].width for n in names)*scale
 group(text.replace(' ','_'),round(x-width/2,2),y)
 u=0
 for name in names:
  pen=SVGPathPen(glyphs)
  glyphs[name].draw(pen)
  if pen.getCommands():out.append(f'<path fill="#{c}" transform="scale({scale:.6f} {-scale:.6f}) translate({u} 0)" d="{pen.getCommands()}"/>')
  u+=glyphs[name].width
 end()
def poly(pts,c):
 out.append('<polygon points="'+' '.join('%.1f,%.1f'%p for p in pts)+f'" fill="#{c}"/>')
def model(name,X,Y,s):
 group(name,X,Y)
 faces=[]
 for x,y,z,w,d,h,c,n,tip,angle in kit[name]:
  v=[]
  for side in (0,1):
   for k in range(n):
    a=angle+math.pi/n+k*math.tau/n
    r=(tip if side else 1)*(.70710678 if n==4 else .5)
    i=x+w*r*math.cos(a);j=y+d*r*math.sin(a);q=z+h*(side-.5)
    v.append(((i+j)*s*.71,((i-j)*.42-q*.81)*s,i-j+q))
  for indices in [list(range(n,2*n))]+[[k,(k+1)%n,(k+1)%n+n,k+n] for k in range(n)]:
   f=[v[i] for i in indices]
   if sum(a[0]*b[1]-a[1]*b[0] for a,b in zip(f,f[1:]+f[:1]))>=0:continue
   power=1 if len(indices)==n and indices[0]==n else (.77 if f[0][1]<f[1][1] else .92)
   color=''.join('%02X'%round(int(c[k:k+2],16)*power) for k in (0,2,4))
   faces.append((sum(p[2] for p in f)/len(f),[p[:2] for p in f],color))
 for _,pts,c in sorted(faces):poly(pts,c)
 end()
out=['<svg width="2160" height="1410" xmlns="http://www.w3.org/2000/svg">']
ink='141C34';card='242C4C';mint='ACE45C';gold='FCD444';blue='3C94E4';orange='FF813A';muted='ADBFDC'
box(0,0,2160,1410,'080D20')
txt(311,80,'C L O U D M A R C H',49)
txt(1700,71,'DESIGN SYSTEM     /     WORLD   +   INTERFACE     /     01',22,muted)
def panel(j,name):
 group(name,45+j%3*698,138+j//3*610)
 box(0,0,672,570,ink,24)
 txt(336,51,'0%d    /    '%(j+1)+name.upper(),23,muted)
panel(0,'Launch')
box(20,86,632,295,'F46CAC',13);box(20,346,632,201,'2CC4FC',12)
for x in (110,562):
 model('Peak',x,358,46)
 poly([(x-80,385),(x,350),(x+80,385),(x,420)],mint)
 model('City',x,389,24)
txt(336,159,'CLOUDMARCH',46)
for i,t in enumerate(['NEW GAME','RESUME GAME','MULTIPLAYER','HOW TO PLAY']):
 box(219,199+i*57,234,48,blue,12);txt(336,229+i*57,t,18)
for i,t in enumerate(['Settings','High score','About']):
 box(155+i*128,457,108,36,ink,18);txt(209+i*128,480,t,15)
end()
panel(1,'Frontier')
for a in range(5):
 for b in range(5):
  x=336+(a-b)*58;y=180+(a+b)*36
  poly([(x-58,y),(x,y-36),(x+58,y),(x,y+36)],['B2E343','C4EC44','F4E9B0','2DC0FE'][(a+2*b)%4])
  name={(2,2):'City',(3,2):'Warrior',(2,3):'Warrior',(3,3):'Fruit',(1,1):'Peak',(1,2):'Forest',(2,1):'Forest',(1,3):'Yak'}.get((a,b))
  if name:model(name,x,y,19)
  elif a==4 or b==4:model('Cloud',x,y,19)
box(30,82,612,56,card,14)
for j,t in enumerate(['Score 545','Stars 7','Food 3','Turn 1/30','0:01']):txt(95+122*j,117,t,17,[muted,gold,mint,muted,muted][j])
for j,t in enumerate(['Menu','Game Stats','Tech Tree','Next Turn']):
 box(42+j*148,500,140,46,card,22);txt(112+j*148,530,t,16,blue if j==2 else 'FFFFFF')
end()
panel(2,'Research')
nodes=['Hunting','Archery','Mathematics','Riding','Strategy','Chivalry','Organization','Farming','Construction','Fishing','Sailing','Navigation','Climbing','Mining','Smithery']
for i in range(5):
 a=math.tau*i/5-math.pi/2
 x,y=336,299
 for j in range(3):
  X=x+92*math.cos(a);Y=y+69*math.sin(a)
  out.append(f'<path stroke="#53618A" stroke-width="6" d="M{x} {y}L{X} {Y}"/>')
  x,y=X,Y
box(312,275,48,48,'34C454',24);txt(336,307,'+',22)
for i,t in enumerate(nodes):
 a=math.tau*(i//3)/5-math.pi/2
 x,y=336+92*(i%3+1)*math.cos(a),299+69*(i%3+1)*math.sin(a)
 box(x-20,y-20,40,40,'34C454' if i in (0,12) else blue if i%3==0 else '495985',20)
 txt(x,y+6,str(i%3+5),17);txt(x,y+36,t,13)
txt(336,538,'STARS    /    5 branches    /    3 tiers',16,gold)
end()
panel(3,'City growth')
txt(336,131,'Saffron reached level 2!',34)
txt(336,171,'Choose a reward for your city',21,muted)
for j,(c,t,detail) in enumerate([(gold,'+3 Stars','Fund your next discovery'),(mint,'+5 Food','Grow the city faster')]):
 x=50+300*j;box(x,214,272,280,c,22);box(x+4,218,264,272,card,19)
 box(x+87,247,98,98,c,49);txt(x+136,311,'+3' if not j else '+5',41,ink)
 txt(x+136,402,t,33,c);txt(x+136,449,detail,17)
end()
panel(4,'First contact')
for j,(t,c,score) in enumerate([('Sunward',orange,670),('Nightfin',blue,640),('Unknown tribe',muted,590),('Unknown tribe',muted,545)]):
 y=93+j*111
 box(45,y,582,96,c if j==0 else card,16);box(48,y+3,576,90,card,14)
 box(65,y+19,58,58,c,29);txt(94,y+56,str(j+1),24,ink)
 txt(275,y+42,t,23,c);txt(275,y+71,'1 city' if j<2 else 'First contact gives +15 stars',15,muted)
 txt(547,y+59,str(score),30)
end()
panel(5,'Blender library')
for j,name in enumerate(kit):
 x,y=101+j%4*156,152+j//4*117
 model(name,x,y,16 if name in ('Cloud','City','Peak') else 21)
 txt(x,y+40,name,15,muted)
end()
out.append('</svg>')
(base/'Cloudmarch.svg').write_text(''.join(out),encoding='utf8')
