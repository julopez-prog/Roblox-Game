-- Pure match reducer. No campaign mutation and no client-supplied terrain or outcomes.
local G=require(script.Parent.SkyTerrain)
local B=require(script.Parent.VillageBook)
local F={studies=B.studies,tech=B.tech}
-- name, model, output, per-turn yield
F.yards={
 Aurum={"Gold mine","Aurum","gold",2},Bore={"Rock extractor","Bore","stone",2},
 Facet={"Diamond mine","Facet","diamonds",1},Arc={"Mint","Arc","gold",1},Palace={"Palace","Aureole"},
 Timber={"Woodcutter","Timber","wood",2},Farm={"Farm","TerraceFarm","food",2},
 Market={"District","Market","gold",1},Granary={"Storehouse","Granary","food",1},
 Study={"Study","Haven2"},Wharf={"Harbor","Wharf","gold",1},
 Outpost={"Outpost","Outpost"},Barracks={"Military base","Barracks"}
}
function F.cost(level)
 return level*4,level*2,level*2,level==2 and 1 or 0
end
function F.maxHP(s)
 return (s.kind=="Palace" and 10 or 6)+4*(s.level-1)
end
function F.upgradeNeed(s)
 if s.level>=3 then return end
 if s.level==2 then return s.kind=="Barracks" and "Engineering" or "Masonry" end
 return ({Barracks="Drill",Granary="Tools",Outpost="Drill",Study="Lore",Palace="Tools",Farm="Granary",Wharf="Trade",Market="Trade",Arc="Metallurgy"})[s.kind]
end
local yields={Farm={"Granary","Hunting"},Aurum={"Vault","Prospect","Dispatch"},Arc={"Metallurgy","Power","Kiln"},Wharf={"Trade"},Market={"Banking"},Bore={"Mining","Masonry"},Timber={"Forestry","Coppice","Automatic"},Facet={"Geology","Bond","Resonance"}}
function F.yield(site,tech)
 local def=F.yards[site.kind]
 local amount=(def[4] or 0)*site.level
 if tech and yields[site.kind] then
  for _,key in yields[site.kind] do if tech[key] then amount+=1 end end
 end
 return def[3],site.hp==0 and 0 or amount
end
F.options={
 {"Tribe","Random","Sunward","Iris","Briar","Lagoon"},
 {"Size",table.unpack(G.sizes)},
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
F.presets=G.presets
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
  if r.Opponents=="PvP" then r.Turns=75 r.Clock=60 r.Tribe="Sunward" end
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
-- Health, damage, reach, move, gold, model, minimum base level.
F.roster={"Guard","Archer","Pikeman","Rider","Warden","Falconer","Seraph"}
F.types={
 Guard={10,4,1,2,4,"SunwardGuard",1},Archer={7,3,3,2,4,"Longbow",1},
 Pikeman={10,5,2,2,5,"Pikeman",2},Rider={8,4,1,4,6,"Lancer",2},Warden={15,6,1,2,7,"Warden",2},
 Falconer={6,4,4,3,8,"Falconer",3},Seraph={12,6,3,3,10,"Seraph",3},
}
F.effects={Lore="+2 vision",Tools="Upgrade storage and palace",Masonry="Build farms, posts and tier 3",Drill="Base level 2, +1 attack",Engineering="Base level 3, +1 siege damage",Mail="+3 HP for new recruits",Wind="+1 ranged reach",Air="+1 Falconer and Seraph damage",Riding="+1 Rider move",Charters="+3 capture gold",Ballista="+1 strike damage",Bulwark="Palaces absorb 1 damage",Mechanization="+1 gold per village"}
for kind,list in yields do
 for _,id in list do
  local d=F.yards[kind]
  F.effects[id]="+1 "..d[3].." at each "..d[1]
 end
end
function F.price(p,key)
 local d=B.tech[key][3]
 return {gold=math.max(0,(d.gold or 0)-(p.discount or 0)),diamonds=(d.diamonds or 0)+(d.mythos or 0)}
end
function F.research(p,key)
 local def=B.tech[key]
 if not def or p.tech[key] then return nil,"Already learned" end
 local prev=def[4]
 if prev~="" and not p.tech[prev] then return nil,"Learn "..B.tech[prev][2].." first",prev end
 local cost=F.price(p,key)
 if p.gold<cost.gold or p.diamonds<cost.diamonds then return nil,B.short(p,cost) end
 return cost,B.words(cost)
end
function F.stats(u,tech)
 local t=F.types[u.kind]
 local flying=u.kind=="Falconer" or u.kind=="Seraph"
 return t[2]+(tech.Drill and 1 or 0)+(tech.Ballista and 1 or 0)+(flying and tech.Air and 1 or 0),
  t[3]+(t[3]>=3 and tech.Wind and 1 or 0),t[4]+(u.kind=="Rider" and tech.Riding and 1 or 0)
end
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
 local p=m.sides[k] local radius=m.r.Vision+(p.tech.Lore and 2 or 0)
 local function mark(i) p.seen[i]=true end
 for i,v in m.cities do if v==k then near(m,i,math.max(G.presets[m.r.Size].sight,radius),mark) end end
 for i,u in m.units do if u.k==k then near(m,i,radius,mark) end end
end
local function recruit(m,k,i,kind,fresh)
 local hp=F.types[kind][1]+(m.sides[k].tech.Mail and 3 or 0)
 m.units[i]={k=k,kind=kind,hp=hp,maxHp=hp,spent=false,fresh=fresh}
end
F.storage={gold=60,wood=12,stone=12,diamonds=8,food=18}
function F.capacity(item,villages,bonus)
 return F.storage[item]*(math.max(1,villages)+(bonus or 0))
end
local function siteAt(m,i) return m.world.sites[i] or m.forts[i] end
local function event(m,k,txt)
 local p=m.sides[k]
 if not p then return end
 p.serial+=1
 table.insert(p.events,{p.serial,m.turn,txt})
 if #p.events>24 then table.remove(p.events,1) end
end
local function refresh(m)
 for _,p in m.sides do p.extra=0 p.discount=0 end
 for _,s in m.world.sites do
  local p=m.sides[m.cities[s.town]]
  if not p or s.hp==0 then continue end
  if s.kind=="Granary" then p.extra+=s.level-1 end
  if s.kind=="Study" then p.discount=math.max(p.discount,s.level-1) end
 end
end
local function study(m,k,id,automatic)
 local p=m.sides[k]
 local cost,why=F.research(p,id)
 if not cost then return false,why end
 p.gold-=cost.gold p.diamonds-=cost.diamonds p.tech[id]=true
 m.log=(automatic and "Auto · " or "")..B.tech[id][2].." learned"
 event(m,k,m.log) reveal(m,k)
 return true
end
local function deploy(m,i,k)
 local spot
 near(m,i,1,function(j)
  if j~=i and not spot and G.walkable(m.tiles[j]) and not m.units[j] and not siteAt(m,j) and m.sides[k].seen[j] then spot=j end
 end)
 return spot
end
local function total(m,k)
 local n=0 for _,owner in m.cities do if owner==k then n+=1 end end return n
end
local function transfer(p,site,resource,n)
 local free=math.max(0,F.capacity(resource,n,p.extra)-p[resource])
 local take=math.min(free,site.stock)
 p[resource]+=take site.stock-=take
 return take
end
local function collect(m,k)
 local p=m.sides[k]
 if p.lesson or p.lost or not p.autoCollect then return 0 end
 local count=0 local n=total(m,k)
 for _,site in m.world.sites do
  if site.hp>0 and site.stock>0 and m.cities[site.town]==k then
   count+=transfer(p,site,F.yield(site),n)
  end
 end
 return count
end
-- Each village can add one farm and one outpost on free fields.
F.build={Farm={3,2,0},Outpost={4,0,2}}
local function pads(m,k)
 local available={}
 if not m.sides[k].tech.Masonry then return available end
 local used={}
 for _,s in m.world.sites do
  if s.added then used[s.town]=used[s.town] or {} used[s.town][s.kind]=true end
 end
 for _,town in m.world.villages do
  if m.cities[town]~=k then continue end
  local busy=used[town] or {}
  near(m,town,3,function(j)
   local zone=m.world.tiles[j].village
   if (not zone or m.world.villages[zone]==town) and m.tiles[j]=="Field" and not m.cities[j] and not m.units[j] and not m.world.sites[j] and m.sides[k].seen[j] then
    available[tostring(j)]={town=town,Farm=not busy.Farm,Outpost=not busy.Outpost}
   end
  end)
 end
 return available
end
function F.new(r,seed,lesson)
 local n=r.Size
 local rng=Random.new(r.Seed==0 and seed or r.Seed)
 local opts={mapSize=n}
 if r.Ground=="Alpine" then opts.islandShapeFalloff=4 opts.tempGradient=.85
 elseif r.Ground=="Delta" then opts.seaLevel=.41 opts.moistureBias=.21
 elseif r.Ground=="Forest" then opts.moistureBias=.29 end
 local world=G.generateWorld(r.Seed==0 and seed or r.Seed,opts)
 local m={r=r,sides={},units={},tiles={},cities={},turn=1,k=1,rev=1,forts={},log="Destroy a palace, then move onto its ruins.",world=world}
 local chart={}
 for j,t in world.tiles do
  m.tiles[j]=t.kind
  local x,y=F.xy(m,j)
  if x%2==0 and y%2==0 then
   table.insert(chart,t.kind=="Ocean" and "0" or tostring(t.biomeId))
  end
 end
 m.chart=table.concat(chart)
 for _,site in world.sites do site.stock=0 site.hp=F.maxHP(site) end
 for _,i in world.villages do
  m.cities[i]=0
  m.forts[i]={town=i,kind="Palace",stock=0,level=1,hp=10}
 end
 local count=r.Opponents=="PvP" and 2 or r.Bots+1
 for k=1,count do
  local i=world.villages[k]
  local x,y=F.xy(m,i)
  local tribe=r.Tribe=="Random" and F.options[1][rng:NextInteger(3,6)] or r.Tribe
  local p={home=i,gold=r.Gold,stone=2,diamonds=0,extra=0,discount=0,autoCollect=true,autoResearch=true,events={},serial=0,food=0,wood=2,tech={},seen={},tribe=tribe}
  p.lesson=lesson==true and k==1 and r.mode=="Dominion" and r.Opponents=="AI" and r.Clock==0
  m.sides[k]=p
  if tribe=="Sunward" then p.gold=math.min(F.capacity("gold",1),p.gold+2) elseif tribe=="Iris" then p.tech.Lore=true elseif tribe=="Briar" then p.wood+=3 else p.stone+=3 end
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
 for k in m.sides do reveal(m,k) collect(m,k) end
 return m
end
local function visible(m,k,i) return m.r.Fog=="Clear" or m.sides[k].seen[i] end
local function destinations(m,i)
 local u=m.units[i] local opts={}
 if u.spent then return opts end
 local _,reach,steps=F.stats(u,m.sides[u.k].tech)
 local cost={[i]=0} local q={i}
 for step=1,u.moved and 0 or steps do
  local nextQ={}
  for _,from in q do near(m,from,1,function(j)
   if cost[j] or m.units[j] or not visible(m,u.k,j) then return end
   local structure=siteAt(m,j)
   if structure and structure.hp>0 and m.cities[structure.town]~=u.k then return end
   local tile=m.tiles[j]
   if not G.walkable(tile) then return end
   cost[j]=step opts[j]="Move"
   if tile~="Ridge" and (not m.cities[j] or m.cities[j]==u.k) then table.insert(nextQ,j) end
  end) end
  q=nextQ
 end
 if not u.attacked then
  near(m,i,reach,function(j)
   if not visible(m,u.k,j) then return end
   local s=siteAt(m,j)
   if m.units[j] then
    if m.units[j].k~=u.k then opts[j]="Attack" end
   elseif s and s.hp>0 and m.cities[s.town]~=u.k and F.distance(m,i,j)==1 then opts[j]="Siege" end
  end)
 end
 return opts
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
  p.gold+=math.clamp(F.capacity("gold",n,p.extra)-p.gold,0,n*(m.r.Income+(p.tech.Mechanization and 1 or 0)))
  for _,site in m.world.sites do
   if site.hp>0 and m.cities[site.town]==m.k then
    local resource,amount=F.yield(site,p.tech)
    if resource then
     site.stock=math.min(site.stock+amount,amount*4)
    end
   end
  end
 end
 for i,u in m.units do if u.k==m.k then
  u.spent=false u.moved=nil u.attacked=nil u.fresh=nil
  local healed=m.cities[i]==m.k and 2 or 0
  near(m,i,1,function(j)
   local s=m.world.sites[j]
   if s and s.kind=="Outpost" and s.hp>0 and m.cities[s.town]==m.k then healed=3+s.level end
  end)
  u.hp=math.min(u.maxHp or F.types[u.kind][1],u.hp+healed)
 end end
 local received=collect(m,m.k)
 if p.autoResearch and m.turn>1 then
  for _,def in B.studies do
   local cost=F.research(p,def[1])
   if cost and p.gold-cost.gold>=4 and cost.diamonds==0 then study(m,m.k,def[1],true) break end
  end
  received+=collect(m,m.k)
 end
 m.log="Round "..m.turn.."  ·  "..n..(n==1 and " village" or " villages")..(received>0 and "  ·  "..received..(received==1 and " item collected" or " items collected") or "")
end
local function tile(m,i) return type(i)=="number" and i>=1 and i<=#m.tiles and i%1==0 end
function F.order(m,k,op,i,j)
 if m.winner or m.k~=k then return false,"Wait for your turn." end
 local p=m.sides[k]
 if op=="End" then
  p.lesson=false collect(m,k) F.finishTurn(m)
 elseif op=="Auto" and p.lesson then
  p.lesson=false m.log="Auto-collect enabled"
 elseif op=="Assist" and (j=="autoResearch" or j=="autoCollect") then
  p[j]=not p[j] m.log=(j=="autoResearch" and "Auto-research" or "Auto-collect")..(p[j] and " on" or " off")
 elseif op=="Place" then
  if not p.tech.Masonry then return false,"Research Masonry first." end
  local cost=F.build[j]
  local lot=tile(m,i) and pads(m,k)[tostring(i)]
  if not cost or not lot or not lot[j] then return false,"Choose a marked field in your village." end
  if p.gold<cost[1] or p.wood<cost[2] or p.stone<cost[3] then return false,"Check building costs in Tasks." end
  p.gold-=cost[1] p.wood-=cost[2] p.stone-=cost[3]
  m.world.sites[i]={kind=j,level=1,hp=6,stock=0,town=lot.town,added=true}
  m.log=F.yards[j][1].." built"
 elseif op=="Study" then
  local ok,why=study(m,k,j,false)
  if not ok then return false,why end
 elseif not tile(m,i) then return false,"Select a square."
 elseif op=="Collect" or op=="Upgrade" or op=="Repair" then
  local site=siteAt(m,i)
  if not site or m.cities[site.town]~=k then return false,"Capture the village palace first." end
  local resource=F.yield(site)
  if op=="Repair" then
   if site.hp>0 or site.kind=="Palace" then return false,"Only ruined support buildings can be rebuilt." end
   if p.gold<3 then return false,"Rebuilding costs 3 gold." end
   p.gold-=3 site.hp=F.maxHP(site) refresh(m) m.log=F.yards[site.kind][1].." rebuilt"
  elseif site.hp==0 then return false,"Rebuild this structure first."
  elseif op=="Collect" then
   if not resource then return false,"Select a producer." end
   if site.stock<=0 then return false,"Empty. More arrives next turn." end
   local taken=transfer(p,site,resource,total(m,k))
   if taken==0 then return false,"Storage full. Spend "..resource.." to free space." end
   m.log="+"..taken.." "..resource
  else
   if site.level>=3 then return false,"Maximum level reached." end
   local need=F.upgradeNeed(site)
   if need and not p.tech[need] then return false,"Research "..B.tech[need][2].." first." end
   local g,w,s,d=F.cost(site.level)
   if p.gold<g or p.wood<w or p.stone<s or p.diamonds<d then
    return false,B.short(p,{gold=g,wood=w,stone=s,diamonds=d})
   end
   p.gold-=g p.wood-=w p.stone-=s p.diamonds-=d
   site.level+=1 site.hp+=4 refresh(m)
   m.log=F.yards[site.kind][1].." · level "..site.level
  end
 elseif op=="Recruit" then
  local site=m.world.sites[i]
  local def=F.types[j]
  if not site or site.kind~="Barracks" or site.hp==0 or m.cities[site.town]~=k or not def then return false,"Choose your military base." end
  if site.level<def[7] then return false,"Upgrade the military base to level "..def[7].."." end
  local spawn=deploy(m,i,k)
  if not spawn then return false,"Clear one square beside the base." end
  if p.gold>=def[5] then p.gold-=def[5] elseif p.diamonds>=1 then p.diamonds-=1 else return false,"Short "..(def[5]-p.gold).." gold or 1 diamond." end
  recruit(m,k,spawn,j,true) p.spawn=spawn m.log=j.." trained · move AND attack"
 elseif op=="March" then
  local u=m.units[i]
  if not u or u.k~=k or u.spent or not tile(m,j) then return false,"Select a ready troop." end
  local move=destinations(m,i)[j]
  if not move then return false,"Choose a blue square. Strike an adjacent structure before entering." end
  if move=="Move" then u.moved=true else u.attacked=true end
  u.spent=not u.fresh or (u.moved and u.attacked) or false
  if move~="Move" then
   local e=m.units[j] or siteAt(m,j)
   local victim=e.k or m.cities[e.town]
   local name=e.k and e.kind or F.yards[e.kind][1]
   local dmg=F.stats(u,p.tech)
   near(m,i,1,function(t)
    local s=m.world.sites[t]
    if s and s.kind=="Outpost" and s.hp>0 and m.cities[s.town]==k then dmg+=s.level end
   end)
   if not e.k and p.tech.Engineering then dmg+=1 end
   if e.kind=="Palace" and victim>0 and m.sides[victim].tech.Bulwark then dmg-=1 end
   dmg=math.min(dmg,e.hp) e.hp-=dmg
   local suffix=" (−"..dmg.." HP)"..(e.hp==0 and (e.k and " · defeated" or " · destroyed") or "")
   m.log="Your "..u.kind.." hit "..name..suffix
   event(m,k,m.log) event(m,victim,"Enemy "..u.kind.." hit your "..name..suffix)
   if e.hp==0 then
    if e.k then m.units[j]=nil else e.stock=0 refresh(m) end
   end
  else
   m.units[i]=nil m.units[j]=u m.log=u.kind.." advanced"
   if m.cities[j] and m.cities[j]~=k then
    event(m,m.cities[j],"Your village was captured")
    m.cities[j]=k m.forts[j].hp=F.maxHP(m.forts[j]) refresh(m)
    local bonus=math.clamp(F.capacity("gold",total(m,k),p.extra)-p.gold,0,p.tech.Charters and 6 or 3)
    p.gold+=bonus m.log="Palace claimed · +"..bonus.." gold"
    event(m,k,m.log)
   end
   local gain=({Forest={"wood",1},Vein={"gold",3},Crystal={"diamonds",1},Wildlife={"food",2},Rock={"stone",2}})[m.tiles[j]]
   if gain then
    local item,n=gain[1],gain[2]
    if p[item]+n<=F.capacity(item,total(m,k),p.extra) then
     p[item]+=n m.tiles[j]="Field" m.log="+"..n.." "..item
    else m.log="No room for "..n.." "..item.." · Deposit saved" end
   end
   check(m)
  end
 elseif op=="Fortify" and m.units[i] and m.units[i].k==k and not m.units[i].spent then
  if m.units[i].hp>=(m.units[i].maxHp or F.types[m.units[i].kind][1]) then return false,"Already at full health." end
  if p.food<1 and p.wood<1 then return false,"Collect food or wood first." end
  local u=m.units[i] u.hp=math.min(u.hp+4,u.maxHp or F.types[u.kind][1]) u.spent=true if p.food>0 then p.food-=1 else p.wood-=1 end m.log="Field shelter · recovered"
 else return false,"No such order." end
 if op~="End" then collect(m,k) end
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
   local score=action=="Siege" and (m.cities[j] and -250 or -25+(dist[j] or 0)) or action=="Attack" and -200+m.units[j].hp or m.cities[j] and m.cities[j]~=k and -100 or dist[j] or 10000
   if score<value or score==value and j<best then value=score best=j end
  end
  if best then F.order(m,k,"March",i,best) end
  if m.winner then return end
 end
 if #army<math.min(8,1+m.turn//3) then
  for i,site in m.world.sites do if site.kind=="Barracks" and m.cities[site.town]==k and F.order(m,k,"Recruit",i,"Guard") then break end end
 end
 F.order(m,k,"End")
end
function F.view(m,k)
 local p=m.sides[k]
 local t={r=m.r,k=k,active=m.k,rev=m.rev,turn=m.turn,log=m.k==k and m.log or "Rival turn",winner=m.winner,
  stone=p.stone,diamonds=p.diamonds,extra=p.extra,discount=p.discount,events=p.events,spawn=p.spawn,autoCollect=p.autoCollect,autoResearch=p.autoResearch,food=p.food,
  gold=p.gold,wood=p.wood,tech=p.tech,home=p.home,tribe=p.tribe,count=total(m,k),
  lesson=p.lesson,pads=pads(m,k),due=m.due,units={},cities={},options={},sites={},villages=m.world.villages,chart=m.chart}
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
   local site=siteAt(m,i)
   if site then
    local owner=m.cities[site.town]
    t.sites[key]={kind=site.kind,level=site.level,hp=site.hp,owner=owner,stock=owner==k and site.stock or 0,
     exit=site.kind=="Barracks" and owner==k and deploy(m,i,k) or nil}
   end
   local u=m.units[i]
   if u and u.k==k and not u.spent and k==m.k and not m.winner then
    local opts={}
    for j,action in destinations(m,i) do opts[tostring(j)]=action end
    if next(opts) then t.options[key]=opts end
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
