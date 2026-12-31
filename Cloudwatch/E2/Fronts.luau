-- Pure match reducer. No campaign mutation and no client-supplied terrain or outcomes.
local G=require(script.Parent.SkyTerrain)
local F={}
-- name, model, output, per-turn yield
F.yards={
 Aurum={"Gold mine","Aurum","gold",2},Bore={"Rock extractor","Bore","stone",2},
 Facet={"Diamond mine","Facet","diamonds",1},Arc={"Welder","Arc","metal",1},
 Timber={"Woodcutter","Timber","wood",2},Farm={"Farm","TerraceFarm","food",2},
 Market={"District","Market","gold",1},Granary={"Storehouse","Granary","food",1},
 Study={"Study","Haven2","stars",1},Wharf={"Harbor","Wharf","gold",1},
 Outpost={"Outpost","Outpost"},Barracks={"Military base","Barracks"}
}
function F.cost(level)
 return level*4,level*2,level*2,level==2 and 1 or 0
end
function F.yield(site)
 local def=F.yards[site.kind]
 return def[3],(def[4] or 0)*site.level
end
F.options={
 {"Tribe","Random","Sunward","Iris","Briar","Lagoon"},
 {"Size",48,60,72,84},
 {"Objective","Conquer","Defend"},
 {"Opponents","AI","PvP"},
 {"Bots",1,2,3,4},
 {"Speed","Normal","Fast"},
 {"Turns",20,30,50,75,100,150},
 {"Clock",0,30,60,120,180,300},
 {"Fog","Clouds","Clear"},
 {"Ground","Mixed","Forest","Alpine","Delta"},
 {"Vision",2,3,4,6},
 {"Gold",6,12,24,60},
 {"Army",1,2,3},
 {"Income",1,2,4,8},
 {"Research","Standard","Unlocked"},
 {"Seed",0,27,114,371,890,2012},
}
function F.rules(mode,request)
 if mode~="Dominion" and mode~="Sandbox" then return end
 local r={mode=mode}
 local sandbox=mode=="Sandbox"
 for i,row in F.options do
  local value=request[row[1]]
  if i==5 and request.Opponents=="PvP" then value=1 end
  if value~=nil and (not table.find(row,value,2)) then return end
  r[row[1]]=value or row[2]
 end
 if not sandbox then
  r.Objective="Conquer" r.Ground="Mixed" r.Fog="Clouds" r.Gold=6 r.Army=1 r.Income=2 r.Vision=3 r.Research="Standard" r.Seed=0
  if r.Opponents=="PvP" then r.Size=60 r.Turns=75 r.Clock=60 r.Tribe="Sunward" end
 end
 if r.Opponents=="PvP" then r.Bots=0 r.Speed="Normal" end
 r.ranked=not sandbox and r.Opponents=="PvP"
 return r
end
function F.signature(r)
 local a={r.mode}
 for _,o in F.options do table.insert(a,tostring(r[o[1]])) end
 return table.concat(a,"/")
end
F.types={Guard={10,4,1,2,4,"SunwardGuard"},Archer={6,3,3,2,6,"Longbow"},Rider={8,4,1,4,7,"Lancer"}}
F.tech={Archery=5,Riding=6,Survey=4,Masonry=6}
local function index(m,x,y)
 if x>=0 and y>=0 and x<m.r.Size and y<m.r.Size then return 1+x+y*m.r.Size end
end
function F.xy(m,i) return (i-1)%m.r.Size,(i-1)//m.r.Size end
function F.distance(m,i,j)
 local x,y=F.xy(m,i) local a,b=F.xy(m,j)
 return math.abs(x-a)+math.abs(y-b)
end
local function near(m,i,n,fn)
 local x,y=F.xy(m,i)
 for dx=-n,n do for dy=-n+math.abs(dx),n-math.abs(dx) do
  local j=index(m,x+dx,y+dy)
  if j then fn(j) end
 end end
end
local function reveal(m,k)
 local p=m.sides[k] local radius=m.r.Vision+(p.tech.Survey and 2 or 0)
 local function mark(i) p.seen[i]=true end
 for i,v in m.cities do if v==k then near(m,i,math.max(7,radius),mark) end end
 for i,u in m.units do if u.k==k then near(m,i,radius,mark) end end
end
local function recruit(m,k,i,kind)
 m.units[i]={k=k,kind=kind,hp=F.types[kind][1],spent=false}
end
function F.new(r,seed)
 local n=r.Size
 local rng=Random.new(r.Seed==0 and seed or r.Seed)
 local opts={mapSize=n}
 if r.Ground=="Alpine" then opts.islandShapeFalloff=4 opts.tempGradient=.85
 elseif r.Ground=="Delta" then opts.seaLevel=.41 opts.moistureBias=.21
 elseif r.Ground=="Forest" then opts.moistureBias=.29 end
 local world=G.generateWorld(r.Seed==0 and seed or r.Seed,opts)
 local m={r=r,sides={},units={},tiles={},cities={},turn=1,k=1,rev=1,log="Occupy a palace to take its village.",world=world}
 local chart={}
 for j,t in world.tiles do
  m.tiles[j]=t.kind
  local x,y=F.xy(m,j)
  if x%2==0 and y%2==0 then
   table.insert(chart,t.kind=="Ocean" and "0" or tostring(t.biomeId))
  end
 end
 m.chart=table.concat(chart)
 for _,site in world.sites do site.stock=0 end
 for _,i in world.villages do m.cities[i]=0 end
 local count=r.Opponents=="PvP" and 2 or r.Bots+1
 for k=1,count do
  local i=world.villages[k]
  local x,y=F.xy(m,i)
  local tribe=r.Tribe=="Random" and F.options[1][rng:NextInteger(3,6)] or r.Tribe
  local p={home=i,gold=r.Gold,stone=2,diamonds=0,metal=0,food=0,wood=2,stars=0,tech={},seen={},tribe=tribe}
  m.sides[k]=p
  if tribe=="Sunward" then p.gold+=2 elseif tribe=="Iris" then p.tech.Survey=true elseif tribe=="Briar" then p.wood+=3 else p.stars+=3 end
  if r.Research=="Unlocked" then for t in F.tech do p.tech[t]=true end end
  m.cities[i]=k
  local d=x>n/2 and -1 or 1
  recruit(m,k,i+d,"Guard")
  if r.Army>1 then recruit(m,k,i+d*n,"Archer") end
  if r.Army>2 then recruit(m,k,i-d,"Rider") end
 end
 for _,site in world.sites do
  if m.cities[site.town]>0 then site.stock=select(2,F.yield(site)) end
 end
 for k in m.sides do reveal(m,k) end
 return m
end
local function visible(m,k,i) return m.r.Fog=="Clear" or m.sides[k].seen[i] end
local function destinations(m,i)
 local u=m.units[i] local opts={} local a=F.types[u.kind]
 local cost={[i]=0} local q={i}
 for step=1,a[4] do
  local nextQ={}
  for _,from in q do near(m,from,1,function(j)
   if cost[j] or m.units[j] or not visible(m,u.k,j) then return end
   local tile=m.tiles[j]
   if not G.walkable(tile) then return end
   cost[j]=step opts[j]="Move"
   if tile~="Ridge" and (not m.cities[j] or m.cities[j]==u.k) then table.insert(nextQ,j) end
  end) end
  q=nextQ
 end
 near(m,i,a[3],function(j)
  if m.units[j] and m.units[j].k~=u.k and visible(m,u.k,j) then opts[j]="Attack" end
 end)
 return opts
end
local function total(m,k)
 local n=0 for _,owner in m.cities do if owner==k then n+=1 end end return n
end
local function check(m)
 if m.r.Objective=="Defend" then
  local who=m.cities[m.sides[1].home]
  if who~=1 then m.winner=who return end
 end
 local last,count=0,0
 for k,p in m.sides do
  if total(m,k)>0 then count+=1 last=k
  else
   p.lost=true
   for i,u in m.units do if u.k==k then m.units[i]=nil end end
   if k==1 and m.r.Opponents=="AI" then m.winner=m.cities[p.home] end
  end
 end
 if count==1 then m.winner=last end
end
function F.finishTurn(m)
 if m.winner then return end
 repeat
  m.k+=1
  if m.k>#m.sides then m.k=1 m.turn+=1 end
 until not m.sides[m.k].lost
 if m.turn>m.r.Turns then
  m.turn=m.r.Turns
  if m.r.Objective=="Defend" then m.winner=1 return end
  local best=-1
  for k in m.sides do
   local v=total(m,k)
   if v>best then m.winner=k best=v elseif v==best then m.winner=0 end
  end
  return
 end
 local p=m.sides[m.k] local n=total(m,m.k)
 if m.turn>1 then
  p.gold+=n*m.r.Income p.stars+=n
  for _,site in m.world.sites do
   if m.cities[site.town]==m.k then
    local resource,amount=F.yield(site)
    if resource then
     if m.k>1 and m.r.Bots>0 then p[resource]+=amount
     else site.stock=math.min(site.stock+amount,amount*4) end
    end
   end
  end
 end
 for i,u in m.units do if u.k==m.k then
  u.spent=false
  local healed=m.cities[i]==m.k and 2 or 0
  near(m,i,1,function(j)
   local s=m.world.sites[j]
   if s and s.kind=="Outpost" and m.cities[s.town]==m.k then healed=4 end
  end)
  u.hp=math.min(F.types[u.kind][1],u.hp+healed)
 end end
 m.log="Round "..m.turn.." · "..n.." keeps"
end
local function tile(m,i) return type(i)=="number" and i>=1 and i<=#m.tiles and i%1==0 end
function F.order(m,k,op,i,j)
 if m.winner or m.k~=k then return false,"Wait for your turn." end
 local p=m.sides[k]
 if op=="End" then F.finishTurn(m)
 elseif op=="Study" then
  if not F.tech[j] or p.tech[j] then return false,"Choose an unlearned technique." end
  if p.stars<F.tech[j] then return false,"Need "..(F.tech[j]-p.stars).." more stars from keeps." end
  p.stars-=F.tech[j] p.tech[j]=true m.log=j.." unlocked"
 elseif not tile(m,i) then return false,"Select a square."
 elseif op=="Collect" or op=="Upgrade" then
  local site=m.world.sites[i]
  if not site or m.cities[site.town]~=k then return false,"Capture the village palace first." end
  local resource=F.yield(site)
  if not resource then return false,"This structure provides military support." end
  if op=="Collect" then
   if site.stock<=0 then return false,"Empty. More arrives next turn." end
   p[resource]+=site.stock m.log="+"..site.stock.." "..resource site.stock=0
  else
   if site.level>=3 or not table.find({"Aurum","Bore","Arc","Timber","Facet"},site.kind) then return false,"No further upgrade." end
   local g,w,s,d=F.cost(site.level)
   if p.gold<g or p.wood<w or p.stone<s or p.metal<d or p.diamonds<d then
    return false,"Need "..g.." gold, "..w.." wood, "..s.." stone"..(d>0 and ", 1 metal + 1 diamond" or "")
   end
   p.gold-=g p.wood-=w p.stone-=s p.metal-=d p.diamonds-=d
   site.level+=1 m.log=F.yards[site.kind][1].." · level "..site.level
  end
 elseif op=="Recruit" then
  local site=m.world.sites[i]
  local owner=site and site.kind=="Barracks" and m.cities[site.town] or m.cities[i]
  if owner~=k or not F.types[j] then return false,"Select your keep." end
  if m.units[i] then return false,"Move the garrison off the keep first." end
  if (j=="Archer" and not p.tech.Archery) or (j=="Rider" and not p.tech.Riding) then return false,"Research the troop first." end
  local price=F.types[j][5]
  if p.gold<price then return false,"Need "..(price-p.gold).." more gold." end
  p.gold-=price recruit(m,k,i,j) m.units[i].spent=true m.log=j.." ready next turn"
 elseif op=="March" then
  local u=m.units[i]
  if not u or u.k~=k or u.spent or not tile(m,j) then return false,"Select a ready troop." end
  local move=destinations(m,i)[j]
  if not move then return false,"Choose a highlighted tile or enemy." end
  u.spent=true
  if move=="Attack" then
   local e=m.units[j] local dmg=F.types[u.kind][2]
   if m.sides[e.k].tech.Masonry and m.cities[j]==e.k then dmg-=1 end
   e.hp-=dmg m.log=u.kind.." struck "..e.kind.." for "..dmg
   if e.hp<=0 then m.units[j]=nil m.log=e.kind.." defeated" end
  else
   m.units[i]=nil m.units[j]=u m.log=u.kind.." advanced"
   if m.cities[j] and m.cities[j]~=k then m.cities[j]=k p.stars+=3 m.log="Keep claimed · +3 stars" end
   if m.tiles[j]=="Forest" then p.wood+=1 m.tiles[j]="Field" m.log="Timber · +1 wood"
   elseif m.tiles[j]=="Vein" then p.gold+=3 m.tiles[j]="Field" m.log="Gold vein · +3 gold"
   elseif m.tiles[j]=="Crystal" then p.diamonds+=1 m.tiles[j]="Field" m.log="Crystal · +1 diamond"
   elseif m.tiles[j]=="Wildlife" then p.food+=2 m.tiles[j]="Field" m.log="Hunt · +2 food"
   elseif m.tiles[j]=="Rock" then p.stone+=2 m.tiles[j]="Field" m.log="Stone · +2" end
   check(m)
  end
 elseif op=="Fortify" and m.units[i] and m.units[i].k==k and not m.units[i].spent then
  if m.units[i].hp>=F.types[m.units[i].kind][1] then return false,"Already at full health." end
  if p.food<1 and p.wood<1 then return false,"Collect food or wood first." end
  local u=m.units[i] u.hp=math.min(u.hp+4,F.types[u.kind][1]) u.spent=true if p.food>0 then p.food-=1 else p.wood-=1 end m.log="Field shelter · recovered"
 else return false,"No such order." end
 reveal(m,k) m.rev+=1 return true
end

-- One reverse flood per faction keeps the AI from stalling at rivers.
function F.bot(m)
 local k=m.k local q,dist,army={},{},{}
 for j,owner in m.cities do
  if owner~=k and (m.r.Objective~="Defend" or j==m.sides[1].home) then dist[j]=0 table.insert(q,j) end
 end
 local head=1
 while q[head] do
  local i=q[head] head+=1
  near(m,i,1,function(j)
   if not dist[j] and G.walkable(m.tiles[j]) then dist[j]=dist[i]+1 table.insert(q,j) end
  end)
 end
 for i,u in m.units do if u.k==k then table.insert(army,i) end end
 table.sort(army)
 for _,i in army do
  local u=m.units[i] local best,value=nil,math.huge
  for j,action in destinations(m,i) do
   local score=action=="Attack" and -200+m.units[j].hp or m.cities[j] and m.cities[j]~=k and -100 or dist[j] or 10000
   if score<value or score==value and j<best then value=score best=j end
  end
  if best then F.order(m,k,"March",i,best) end
  if m.winner then return end
 end
 if #army<math.min(8,1+m.turn//3) then
  for i,owner in m.cities do if owner==k and F.order(m,k,"Recruit",i,"Guard") then break end end
 end
 F.order(m,k,"End")
end
function F.view(m,k)
 local p=m.sides[k]
 local t={r=m.r,k=k,active=m.k,rev=m.rev,turn=m.turn,log=m.k==k and m.log or "Rival turn",winner=m.winner,
  stone=p.stone,diamonds=p.diamonds,metal=p.metal,food=p.food,
  gold=p.gold,stars=p.stars,wood=p.wood,tech=p.tech,home=p.home,tribe=p.tribe,count=total(m,k),
  due=m.due,units={},cities={},options={},sites={},villages=m.world.villages,chart=m.chart}
 -- Explicit string indices survive RemoteFunction sparse-table serialization.
 local encoded=table.create(#m.tiles,"    ")
 for i,v in m.tiles do
  if visible(m,k,i) then
   local key=tostring(i)
   local info=m.world.tiles[i]
   local flags=info.biomeId+8*(info.bank and 1 or 0)+16*math.round(info.blend*3)
   local dx=info.riverFlowDir
   local dir=dx==1 and 1 or dx==-1 and 2 or dx==m.r.Size and 3 or dx==-m.r.Size and 4 or 0
   encoded[i]=string.char(32+table.find(F.legend,v),32+math.round(80*info.elevation),32+flags,32+dir*18+info.variant%18)
   t.cities[key]=m.cities[i] t.units[key]=m.units[i]
   local site=m.world.sites[i]
   if site then
    local owner=m.cities[site.town]
    t.sites[key]={kind=site.kind,level=site.level,owner=owner,stock=owner==k and site.stock or 0}
   end
   local u=m.units[i]
   if u and u.k==k and not u.spent and k==m.k and not m.winner then
    local opts={}
    for j,action in destinations(m,i) do opts[tostring(j)]=action end
    t.options[key]=opts
   end
  end
 end
 t.cells=table.concat(encoded)
 return t
end
F.legend={"Field","Ridge","Forest","Vein","Rock","Crystal","Wildlife","River","Bridge","Shallow","Ocean"}
function F.cell(t,i)
 local offset=(i-1)*4+1
 local c,h,b,variant=string.byte(t.cells,offset,offset+3)
 if not c or c==32 then return nil end
 return F.legend[c-32],(h-32)/80,(b-32)%8,(b-32)%16>=8,(variant-32)%18,((b-32)//16)/3,(variant-32)//18
end
return F
