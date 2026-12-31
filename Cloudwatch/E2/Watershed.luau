-- Frozen profile 2. Zero-based generation lattice, one-based public tile IDs.
local G={version=2}
local cache,keys={},{}
local abs,floor,min,max=math.abs,math.floor,math.min,math.max
local function stream(s)
 local function r() s=s*16807%2147483647 return (s-1)/2147483646 end
 for i=1,4 do r() end
 return r
end
local function field(r,step)
 local m=2+floor(64/step) local g={}
 for i=0,m*m-1 do g[i]=r() end
 return function(x,y)
  local u,v=x/step,y/step local i,j=floor(u),floor(v)
  local k=j*m+i
  local a=g[k]+(g[k+1]-g[k])*(u-i)
  local b=g[k+m]+(g[k+m+1]-g[k+m])*(u-i)
  return a+(b-a)*(v-j)
 end
end
function G.distance(i,j)
 return abs((i-1)%64-(j-1)%64)+abs(math.ceil(i/64)-math.ceil(j/64))
end
local function bfs(a,start,ban,cap)
 local q={start} local d={[start]=0}
 for _,i in ipairs(q) do
  if cap and d[i]>=cap then break end
  for _,off in {64,-1,1,-64} do
   local j=i+off
   if a[j] and not d[j] and j~=ban and a[j]~=1 and (ban~=0 or a[j]~=2) and G.distance(i,j)==1 then
    d[j]=d[i]+1 q[#q+1]=j
   end
  end
 end
 return d
end
function G.validate(m)
 local a=m.a
 for _,s in m.stores do
  local d=bfs(a,s[1],0,4)
  for k=2,7 do if not d[s[k]] or (k<=4 and d[s[k]]~=2) or a[s[k]]~=0 or m.h[s[k]]~=1 then return false,"site" end end
 end
 local opening=0
 for _,o in {1,-1,64,-64} do if m.start+o~=m.keep and a[m.start+o]~=1 then opening+=1 end end
 if opening<2 or G.distance(m.start,m.flag)~=1 or a[m.flag]~=0 then return false,"opening" end
 for _,ban in {-1,table.unpack(m.bridges)} do
  local d=bfs(a,m.keep,ban,10)
  local l,r=d[m.fronts[1]],d[m.fronts[2]]
  if not l or not r or min(l,r)<6 or max(l,r)>(ban==-1 and 7 or 9) or abs(l-r)>2 or d[m.flag]~=2 or d[m.start]~=1 then return false,"raid" end
  if ban==-1 then m.paths={l,r} end
 end
 return true
end
-- Keep all twenty persistent building slots in the invasion grid. The
-- coordinates rotate with the map, including the mirrored resource pair.
function G.district(b)
 local lots={[13]=b.keep}
 local side,back=(b.sites[2]-b.keep)/2,(b.keep-b.flag)/2
 local n=1
 for z=2,4 do
  for x=-3,3 do
   local id=b.keep+side*x+back*z
   if id~=b.sites[4] and id~=b.sites[7] then
    if n==13 then n+=1 end
    lots[n]=id n+=1
   end
  end
 end
 return lots
end
local function build(seed,attempt,legacy)
 local base=1300002+seed+attempt*100003
 local geo,wet,layout,sites=stream(base+151),stream(base+809),stream(base+1201),stream(base+3701)
 local a,h,biome,water={},{},{},{}
 local theme,rot=seed%3,floor(layout()*4)
 local function cell(x,y)
  for i=1,rot do x,y=63-y,x end
  return 1+x+64*y
 end
 local x0,y0=30+floor(layout()*5),30+floor(layout()*5)
 local function P(x,y) return cell(x+x0,y+y0) end
 local low,crag,humid=field(geo,12),field(geo,4),field(wet,9)
 local river,bank=y0-3,{}
 local density=({.038,.082,.056})[theme+1]
 for x=0,63 do
  river=abs(x-x0)<=5 and y0-3 or math.clamp(river+floor(wet()*3)-1,y0-7,y0+2)
  if x<x0-5 then river=math.clamp(river,y0-3-(x0-5-x),y0-3+x0-5-x) end
  bank[x]=river
  for y=0,63 do
   local i=cell(x,y) local f=.68*low(x,y)+.32*crag(x,y) local w=humid(x,y)
   biome[i]=w<.3 and (theme+1)%3 or w>.7 and (theme+2)%3 or theme
   h[i]=min(3,floor(f*4))
   a[i]=(f<.24 or f>.75 or abs(f-.61)<.031 or geo()<density) and 1 or 0
   if y==river then a[i]=1 h[i]=0 water[i]=true end
  end
 end
 for x=1,63 do if bank[x]~=bank[x-1] then local j=cell(x,bank[x-1]) a[j]=1 water[j]=true end end
 local stores={}
 for n,pos in {{0,0},{-19,-17},{19,-17}} do
  local sign=sites()<.5 and 1 or -1
  local row={}
  for k,t in {{0,0},{sign,0},{2*sign,0},{-sign,0},{-2*sign,0},{0,1},{0,2},{1,1},{-1,1},{1,2}} do
   local j=P(pos[1]+t[1],pos[2]+t[2])
   a[j]=0 h[j]=1
   if k~=2 and k~=4 and k~=6 then table.insert(row,j) end
  end
  stores[n]=row
 end
 local repairs=0
 for _,side in {-1,1} do
  local function at(i,j) return P(side*(19-i),j-17) end
  local cost,prior={},{}
  for i=0,16 do
   cost[i]={}
   for j=0,13 do
    local k=at(i,j)
    local u,v=i>0 and cost[i-1][j] or math.huge,j>0 and cost[i][j-1] or math.huge
    cost[i][j]=(i+j>0 and min(u,v) or 0)+a[k]*16+abs(h[k]-1)
    prior[k]=u<v
   end
  end
  local i,j=16,13
  while i+j>0 do local k=at(i,j) a[k]=0 if prior[k] then i-=1 else j-=1 end end
 end
 local fronts={P(layout()<.5 and -2 or -3,-4),P(layout()<.5 and 2 or 3,-4)}
 local bridges={P(-1-floor(layout()*2),-3),P(0,-3),P(1+floor(layout()*2),-3)}
 for _,y in {-4,-2} do for x=-3,3 do a[P(x,y)]=0 end end
 for x=-1,1 do a[P(x,-1)]=0 end
 for _,j in bridges do a[j]=2 end
 if theme~=2 then a[P(theme==0 and -3 or 3,-1)]=1 end
 for n,side in {-1,1} do
  local home=stores[n+1][1]
  if not bfs(a,P(side*3,-4),0,43)[home] then
   repairs+=1
   for y=-17,-4 do a[P(side*3,y)]=0 end
   for x=3,19 do a[P(side*x,-17)]=0 end
  end
 end
 if not legacy then
  for _,row in stores do
   for _,id in G.district({keep=row[1],sites=row,flag=row[1]+P(0,-2)-P(0,0)}) do
    a[id]=0 h[id]=1 water[id]=nil
   end
  end
 end
 local signature=1
 local function mark(j) signature=(signature*131+j)%2147483647 end
 for i=1,4096 do mark(a[i]+4*h[i]+16*biome[i]) end
 for _,s in stores do for _,j in s do mark(j-1) end end
 for _,j in fronts do mark(j-1) end mark(P(0,-2)-1)
 for _,j in bridges do mark(j-1) end
 return {a=a,h=h,biome=biome,water=water,keep=P(0,0),start=P(0,-1),flag=P(0,-2),stores=stores,fronts=fronts,
  bridges=bridges,signature=signature,rot=rot,theme=theme,attempt=attempt,repairs=repairs,seed=seed}
end
function G.make(seed)
 for i=0,3 do
  local m=build(seed,i)
  if G.validate(m) then return m end
 end
 local m=build(9,0) assert(G.validate(m)) m.fallback=true return m
end
function G.get(seed)
 if cache[seed] then return cache[seed] end
 local m=G.make(seed)
 if #keys>=12 then cache[table.remove(keys,1)]=nil end
 cache[seed]=m table.insert(keys,seed)
 return m
end
-- Earlier profile 2 saves predate levelling the twenty building plots.
-- Accept only that generator's exact signature and identical tactical anchors.
function G.upgrade(b)
 local m=G.get(b.seed)
 if b.signature==m.signature then return b end
 if type(b.sites)~="table" or type(b.bridges)~="table" then return end
 if b.profile~=G.version or b.attempt~=m.attempt or b.keep~=m.keep or b.flag~=m.flag
  or b.rot~=m.rot or b.theme~=m.theme then return end
 for j,id in m.stores[1] do if b.sites[j]~=id then return end end
 for j,id in m.bridges do if b.bridges[j]~=id then return end end
 if build(b.seed,b.attempt,true).signature~=b.signature then return end
 local nextBoard=table.clone(b)
 nextBoard.signature=m.signature
 return nextBoard
end
function G.visible(b)
 local cells={}
 local function visit(id,r)
  local x,y=(id-1)%64,math.ceil(id/64)
  for j=max(y-r,1),min(y+r,64) do
   local d=r-abs(y-j)
   for i=max(0,x-d),min(63,x+d) do cells[tostring((j-1)*64+i+1)]=true end
  end
 end
 visit(b.keep,4)
 if b.field then for _,worker in b.field.crew do visit(worker.i,2) end end
 for _,id in G.district(b) do cells[tostring(id)]=true end
 for _,u in b.army do if u.k==1 and u.hp>0 then visit(u.i,(u.unit=="Falconer" and 4 or 3)+(u.wind and 1 or 0)) end end
 return cells
end
function G.remember(b,turn)
 b.memory=b.memory or {}
 for k in G.visible(b) do b.memory[k]=turn end
end
function G.public(b)
 local a=table.clone(b) local m=G.get(b.seed)
 local seen=G.visible(b)
 a.memory=nil a.seed=nil a.signature=nil a.closed=nil a.deferred=nil
 a.cells={} a.army={}
 local memory=table.clone(b.memory)
 for k in seen do memory[k]=0 end
 for k,t in memory do
  local i=tonumber(k) local terrain=m.a[i]
  if b.closed and b.closed[k] and seen[k] then terrain=3 end
  a.cells[k]={terrain,m.h[i],m.biome[i],seen[k] and 0 or t,m.water[i] and 1 or 0}
 end
 for n,u in b.army do a.army[n]=(u.k==1 or seen[tostring(u.i)]) and u or {hp=0,hidden=true} end
 return a
end
return G
