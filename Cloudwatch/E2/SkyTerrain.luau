-- World v2. Seed is a 16-digit hexadecimal string, never a lossy Lua double.
local G={}
-- All generators, match validation and the rules selector share these presets.
G.sizes={15,20,25,60}
G.presets={
 [15]={name="Tiny",villages=5,sight=4},
 [20]={name="Small",villages=6,sight=5},
 [25]={name="Medium",villages=12,sight=6},
 [60]={name="Large",villages=12,sight=7},
}
G.defaults={worldSeed="0000000000000001",mapSize=15,islandShapeFalloff=2.8,seaLevel=.32,
 elevationOctaves=5,domainWarpStrength=.136,erosionIterations=3,
 moistureBias=.04,tempGradient=.48,mineralRichness=1,biomeContrast=1.3}
G.biomes={"Alpine","Pine","Grassland","Highland","Dunes","Basalt","Estuary"}
-- Relative incidence per 100 cells. Remaining probability is open ground.
G.weights={{4,47,6,5,1},{67,6,3,1,4},{17,4,2,1,16},{4,52,9,2,2},{7,12,4,1,2},{2,29,13,26,0},{12,7,1,0,7}}
local nodes={"Wood","Stone","Gold","Diamond","Food"}
local clamp,abs,max,min=math.clamp,math.abs,math.max,math.min
local function clamp01(a) return clamp(a,0,1) end
function G.config(seed,options)
 local c=table.clone(G.defaults)
 for k in c do if options and options[k]~=nil then c[k]=options[k] end end
 if seed~=nil then c.worldSeed=seed end
 if type(c.worldSeed)=="number" then
  assert(c.worldSeed>=0 and c.worldSeed<2^53 and c.worldSeed%1==0)
  c.worldSeed=string.format("%016x",c.worldSeed)
 end
 assert(#c.worldSeed==16 and c.worldSeed:match("^%x+$"),"Use 16 hex digits")
 assert(G.presets[c.mapSize],"Unsupported map size")
 assert(c.seaLevel>=.22 and c.seaLevel<=.41 and c.islandShapeFalloff>=2 and c.islandShapeFalloff<=5)
 assert(c.elevationOctaves>=2 and c.elevationOctaves<=7 and c.erosionIterations>=0 and c.erosionIterations<=6)
 assert(c.domainWarpStrength>=0 and c.domainWarpStrength<=.24 and c.mineralRichness>=0 and c.mineralRichness<=2)
 assert(abs(c.moistureBias)<=.35 and c.tempGradient>=0 and c.tempGradient<=1 and c.biomeContrast>=.5 and c.biomeContrast<=2)
 return c
end
local function neighbors(i,n)
 local x=(i-1)%n
 return {i>n and i-n or 0,x<n-1 and i+1 or 0,i<=n*(n-1) and i+n or 0,x>0 and i-1 or 0}
end
local function classify(t,sea,lat,c,wet,rock)
 local h=t.elevation
 t.temperature=clamp01(.95-c.tempGradient*abs(lat)-max(0,h-.44)*1.47)
 local v=t.moisture
 if h<=sea or t.flow or t.slope<.13 and h<=sea+.052 and v>.46 then return 7 end
 if h>.78 or h>.65 and t.temperature<.34 then return 1 end
 if rock>.19 and h>sea+.07 and t.slope<.16 then return 6 end
 if h<sea+.12 and v<=.46 then return 5 end
 if h>.59 and (v<.47 or t.slope>.105) then return 4 end
 if v>.54 then return 2 end
 return 3
end
-- Priority flood on a discrete elevation queue. A parent has already drained,
-- so a flat saddle can never create a loop in the receiver graph.
local function rivers(world,adj,sea)
 local tiles,n=world.tiles,world.config.mapSize
 local buckets,level,order={},0,{}
 local function add(i,base,parent)
  local t=tiles[i]
  if t.fill then return end
  t.fill=max(base,math.floor(t.elevation*512))
  t.parent=parent t.runoff=1
  buckets[t.fill]=buckets[t.fill] or {}
  table.insert(buckets[t.fill],i)
 end
 for i,t in tiles do if t.elevation<=sea then add(i,0,nil) end end
 while level<=512 do
  local b=buckets[level]
  if not b or #b==0 then level+=1 continue end
  local i=table.remove(b)
  table.insert(order,i)
  for _,j in adj[i] do if j>0 then add(j,level,i) end end
 end
 local threshold=math.floor(n*.42)
 for k=#order,1,-1 do
  local i=order[k] local t=tiles[i]
  if t.parent then
   local p=tiles[t.parent] p.runoff+=t.runoff
   if t.runoff>=threshold then
    t.flow=true t.riverFlowDir=t.parent-i
    t.elevation=max(sea+.006,t.elevation-min(.095,t.runoff*.0017))
    for _,j in adj[i] do if tiles[j] then tiles[j].bank=true end end
   end
  end
 end
end
-- Compact towns occupy 5x5. The central nine cells stay open for troops,
-- the outer sixteen hold twelve structures and four channel tiles.
local function townCenters(n,rng)
 local locations={}
 local function place(x,y) table.insert(locations,{x,y}) end
 -- First two locations are always opposite starting capitals.
 if n==15 then
  local y=rng:NextInteger(3,4)
  place(2,y) place(12,14-y) place(2,14-y) place(12,y) place(7,7)
 elseif n==20 then
  local x,y=rng:NextInteger(3,4),rng:NextInteger(4,6)
  place(x,y) place(19-x,19-y) place(x,19-y) place(19-x,y)
  place(rng:NextInteger(9,10),y) place(rng:NextInteger(9,10),19-y)
 else
  local spots={{0,0},{3,2},{0,2},{3,0},{1,1},{2,1},{1,0},{2,2},{0,1},{3,1},{2,0},{1,2}}
  for _,xy in spots do
   if n==25 then
    place(3+xy[1]*6,5+xy[2]*7+rng:NextInteger(-1,1))
   else
    place(math.round((.2+xy[1]*.2)*(n-1))+rng:NextInteger(-1,1),
     math.round((.236+xy[2]*.264)*(n-1))+rng:NextInteger(-2,2))
   end
  end
 end
 return locations
end
local function buildSettlements(world,rng)
 local a,n,sea=world.tiles,world.config.mapSize,world.config.seaLevel
 local list=world.villages
 local function put(i,kind)
  local t=a[i]
  if t.kind=="Ocean" or t.kind=="Shallow" or t.kind=="River" then
   t.kind="Bridge" t.biomeId=7 t.resourceNode=nil t.isBuildable=false
  end
  t.road=true
 end
 local compact=n<60
 local radius=compact and 2 or 3
 for k,xy in townCenters(n,rng) do
  local x,y=xy[1],xy[2]
  local i=1+y*n+x
  list[k]=i
  if k>1 then
   local nearest,best=1,1e9
   for j=1,k-1 do
    local d=abs((list[j]-1)%n-x)+abs((list[j]-1)//n-y)
    if d<best then best=d nearest=list[j] end
   end
   local dx=(nearest-1)%n-x local dy=(nearest-1)//n-y
   local z=i
   while dx~=0 or dy~=0 do
    if abs(dx)>abs(dy) then z+=math.sign(dx) dx-=math.sign(dx)
    else z+=n*math.sign(dy) dy-=math.sign(dy) end
    put(z)
   end
  end
 end
 for k,i in list do
  local base=clamp(a[i].elevation,sea+.11,.61)
  local sign=(i-1)%n<n/2 and 1 or -1
  for dx=-radius,radius do for dy=-radius,radius do
   local t=a[i+n*dy+dx]
   assert(t and not t.village,"Settlement overlap")
   if compact and t.road then t.crossing=true end
   t.kind="Field" t.isBuildable=true t.elevation=base t.slope=0
   t.biomeId=t.moisture>.54 and 2 or 3
   t.resourceNode=nil t.riverFlowDir=0 t.flow=nil t.road=nil t.bank=nil
   t.village=k
   if abs(dx)<=1 and abs(dy)<=1 then t.clear=true t.biomeId=3 end
  end end
  -- Cross the local channel in the direction of the other villages.
  for dy=-radius,(compact and 1 or radius) do
   local q=a[i+2*sign+n*dy]
   q.kind=(dy==0 or dy==-3 or dy==3 or q.crossing) and "Bridge" or "River"
   q.flow=true q.biomeId=7 q.isBuildable=false q.riverFlowDir=n
   q.elevation=base-.035 q.bank=true
  end
  for _,d in {{-sign*2,"Wood","Forest"},{-2*n,"Stone","Ridge"},{2*n,"Gold","Vein"},{-sign*2-2*n,"Diamond","Crystal"}} do
   local t=a[i+d[1]] t.resourceNode=d[2] t.kind=d[3] t.isBuildable=false
  end
  if not compact then
  -- Dress the upper shoulder without blocking the flat arrival zone.
  for _,dx in {-3,-2,-1,0,1,3} do
   local peak=a[i+dx*sign-3*n]
   peak.kind=(dx==-2 or dx==1) and "Forest" or "Ridge"
   peak.biomeId=peak.kind=="Ridge" and 1 or 2
   peak.isBuildable=false peak.elevation+=.11
  end
  for _,d in {{-3,-1},{-3,-2},{-2,1},{3,-1},{3,2}} do
   local t=a[i+d[1]*sign+d[2]*n]
   t.kind="Forest" t.resourceNode="Wood" t.isBuildable=false
  end
  end
  a[i].isBuildable=false a[i].capital=true
  local function yard(dx,dy,key)
   local j=i+dx*sign+dy*n
   assert(not world.sites[j] and G.walkable(a[j].kind),"Invalid structure site")
   a[j].isBuildable=false
   world.sites[j]={town=i,kind=key,level=1}
  end
  yard(-2,0,"Timber") yard(0,-2,"Bore") yard(0,2,"Aurum") yard(-2,-2,"Facet") yard(-2,2,"Arc")
  yard(-1,2,"Market") yard(1,2,"Farm") yard(-1,-2,"Granary") yard(1,-2,"Barracks")
  if compact then
   yard(-2,1,"Outpost") yard(-2,-1,"Study") yard(2,2,"Wharf")
  else
   yard(3,1,"Outpost") yard(-3,1,"Study") yard(1,3,"Wharf")
  end
 end
end
function G.validate(w)
 local a,n=w.tiles,w.config.mapSize
 local queue,visited={w.villages[1]},{[w.villages[1]]=true}
 local head=1
 while queue[head] do
  local i=queue[head] head+=1
  for _,j in neighbors(i,n) do
   if j~=0 and not visited[j] and G.walkable(a[j].kind) then visited[j]=true table.insert(queue,j) end
  end
 end
 assert(#w.villages==G.presets[n].villages)
 local yards={}
 for id,site in w.sites do
  assert(visited[id] and w.villages[a[id].village]==site.town,"Unreachable structure")
  yards[site.town]=(yards[site.town] or 0)+1
 end
 for k,i in w.villages do
  assert(visited[i] and yards[i]==12,"Incomplete village "..k)
  local found={}
  for dx=-2,2 do for dy=-2,2 do
   local j=i+dx+n*dy local t=a[j]
   if abs(dx)<=1 and abs(dy)<=1 then
    assert(t.clear and t.elevation==a[i].elevation and t.kind=="Field" and not w.sites[j],"Blocked 3x3")
   end
   if abs(dx)+abs(dy)<=2 and visited[j] then found[t.resourceNode or t.kind]=true end
  end end
  assert(found.Wood and found.Stone and found.Gold and found.Bridge,"Starter supply")
 end
 return #queue,visited
end
function G.walkable(kind)
 return kind~="Ocean" and kind~="Shallow" and kind~="River"
end
function G.generateWorld(seed,options)
 local c=G.config(seed,options)
 local n,sea=c.mapSize,c.seaLevel
 local hi,lo=tonumber(c.worldSeed:sub(1,8),16),tonumber(c.worldSeed:sub(9),16)
 local rng=Random.new(bit32.bxor(lo,bit32.lrotate(hi,13)))
 local ox,oy=hi%65536*.017+rng:NextNumber(),lo%65536*.019+rng:NextNumber()
 local z=math.floor(hi/65536)*.013+math.floor(lo/65536)*.009
 local a,adj={},{}
 local w={tiles=a,villages={},sites={},config=c}
 for y=0,n-1 do for x=0,n-1 do
  local i=1+x+y*n local u=2*x/(n-1)-1 local v=2*y/(n-1)-1
  local wx=u+c.domainWarpStrength*math.noise(ox+u*2.3,oy+v*2.3,z)
  local wy=v+c.domainWarpStrength*math.noise(ox+u*2.3,oy+v*2.3,z+8)
  local relief,amp,freq=0,.28,1.84
  for j=1,c.elevationOctaves do
   local b=math.noise(ox+wx*freq,oy+wy*freq,z+13*j)
   relief+=amp*(b+.32*(1-abs(b))^2)
   amp*=.51 freq*=2.07
  end
  local coast=(wx*wx+wy*wy)^(c.islandShapeFalloff*.5)
  local h=clamp01(.589+relief-.44*coast)
  if x==0 or y==0 or x==n-1 or y==n-1 then h=min(h,sea-.11) end
  a[i]={elevation=h,riverFlowDir=0,slope=0,variant=rng:NextInteger(0,255)}
  adj[i]=neighbors(i,n)
 end end
 for pass=1,c.erosionIterations do
  local delta=table.create(#a,0)
  for i,t in a do
   if t.elevation<=sea then continue end
   local j=i
   for _,e in adj[i] do if e~=0 and a[e].elevation<a[j].elevation then j=e end end
   local loss=max(0,t.elevation-a[j].elevation-.073)*.22
   delta[i]-=loss delta[j]+=loss*.82
  end
  for i,t in a do t.elevation+=delta[i] end
 end
 rivers(w,adj,sea)
 for i,t in a do
  local x,y=(i-1)%n,(i-1)//n
  local h=t.elevation
  for _,j in adj[i] do if j~=0 then t.slope=max(t.slope,abs(h-a[j].elevation)) end end
  local west=a[i-min(x,4)].elevation
  local wet=math.noise(ox+x*5/n,oy+y*5/n,z+27)
  local rock=math.noise(ox+x*7/n,oy+y*7/n,z+45)
  t.moisture=clamp01(.46+c.moistureBias+c.biomeContrast*wet*.65-max(0,west-h)*.74+(t.bank and .24 or 0))
  t.biomeId=classify(t,sea,y*2/n-1,c,wet,rock)
  t.kind=h<sea-.085 and "Ocean" or h<=sea and "Shallow" or t.flow and (i%7==0 and "Bridge" or "River") or "Field"
  if t.kind=="Field" then
   local roll=rng:NextNumber()*100
   for j,weight in G.weights[t.biomeId] do
    roll-=weight*((j>=2 and j<=4) and c.mineralRichness or 1)
    if roll<0 then t.resourceNode=nodes[j] break end
   end
   t.kind=({Wood="Forest",Stone="Rock",Gold="Vein",Diamond="Crystal",Food="Wildlife"})[t.resourceNode] or "Field"
   if t.biomeId==1 and t.kind~="Vein" and t.kind~="Crystal" then t.kind="Ridge" end
  end
  t.isBuildable=t.kind=="Field" and t.slope<.15
 end
 buildSettlements(w,rng)
 local count,reach=G.validate(w)
 w.reachable=count
 for i,t in a do
  if not reach[i] and G.walkable(t.kind) then
   t.kind="Shallow" t.resourceNode=nil t.biomeId=7 t.isBuildable=false t.elevation=sea-.01
  end
  local blend=0
  for _,j in adj[i] do if j>0 and a[j].biomeId~=t.biomeId then blend+=1 end end
  t.blend=min(1,blend*.25)
  t.parent=nil t.fill=nil
 end
 return w
end
return G
