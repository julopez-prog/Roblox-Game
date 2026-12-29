-- Version 2 runs on a private copy of Voyage.new(). No M1 state mutation.
local R=require(script.Parent.TideRules)
local G=require(script.Parent.Voyage)
local C=require(script.Parent.Charts)
local M={catalog=C}
local function dist(s,i,j)
 local a,b=s.tiles[i],s.tiles[j]
 return math.abs(a.x-b.x)+math.abs(a.y-b.y)
end
local function port(id,team,home)
 return {id=id,owner=team,home=home,level=home and 2 or 1,progress=0,
  drydock=home,parks=0,rewards={}}
end
local function navy(chart,bonus)
 return {stars=5+bonus,charts={[chart]=true},sunk=0,supply=0,promotions=0}
end
local function bonus(f,class)
 return (f.charts["Iron Hulls"] and 2 or 0)+
  ((class=="Sloop" or class=="Cutter") and f.charts["Reinforced Hull"] and 2 or 0)
end
function M.new(difficulty,chart)
 difficulty=difficulty or "Normal"
 chart=chart or "Salvage Rights"
 assert(C.difficulty[difficulty] and C.nodes[chart] and C.nodes[chart].tier==1)
 local s=G.new()
 s.voyageVersion=2 s.difficulty=difficulty
 s.navies={navy(chart,0),navy("Salvage Rights",C.difficulty[difficulty][2])}
 s.ports={[237]=port(237,1,true),[4]=port(4,2,true),[116]=port(116,0,false),[120]=port(120,0,false)}
 for _,u in ipairs(s.fleet) do
  u.class="Sloop" u.move=3 u.kills=0 u.port=u.team==1 and 237 or 4
 end
 local pool={}
 for i,t in ipairs(s.tiles) do
  if t.rock or t.reef or t.owner or s.ports[i] or G.at(s,i) then continue end
  for _,site in {237,4,116,120,68,136,189} do
   if dist(s,i,site)<=2 then table.insert(pool,i) break end
  end
 end
 local seed=782
 assert(#pool>=18)
 for j=1,18 do
  seed=seed*48271%2147483647
  local i=table.remove(pool,1+seed%#pool)
  s.tiles[i].resource=j<=12 and "Flotsam" or "Pearl Beds"
 end
 return s
end
function M.capacity(s,p)
 return p.level+1+(p.owner>0 and s.navies[p.owner].charts["Muster Rolls"] and 1 or 0)
end
local function free(s,p)
 local n=0
 for _,u in ipairs(s.fleet) do if u.hp>0 and u.port==p.id then n+=1 end end
 return n<M.capacity(s,p)
end
function M.income(s,team)
 local n=s.navies[team].charts["Great Survey"] and G.count(s,team) or 0
 for _,p in s.ports do
  if p.owner==team then
   local extra=(p.home and team==1 and 1 or 0)+(p.drydock and 1 or 0)+p.parks
   n+=R.grow(p.level,p.progress,0,extra).income
  end
 end
 return n
end
function M.cost(s,team,name)
 local f,node=s.navies[team],C.nodes[name]
 if not node or f.charts[name] or (node.requires and not f.charts[node.requires]) then return nil end
 local n=0
 for _,p in s.ports do if p.owner==team then n+=1 end end
 return R.research(node.tier,n,f.charts.Logbooks)
end
local function grow(p,amount)
 local g=R.grow(p.level,p.progress,amount)
 for level=p.level+1,g.level do table.insert(p.rewards,level) end
 p.level,p.progress=g.level,g.progress
end
local function spawn(s,p,class)
 local t=C.ships[class]
 if not free(s,p) then return false end
 for _,i in {p.id,p.id-16,p.id-1,p.id+1,p.id+16} do
  local a=s.tiles[i]
  if not a or dist(s,p.id,i)>1 or a.rock or G.at(s,i) then continue end
  if a.reef and s.turn%2==0 and not s.navies[p.owner].charts["Reef Pilots"] then continue end
  local hp=t.hp+bonus(s.navies[p.owner],class)
  table.insert(s.fleet,{tile=i,start=i,port=p.id,team=p.owner,class=class,hp=hp,max=hp,
   guard=t.guard,power=t.power,range=t.range,move=t.move,kills=0,spent=true})
  return true
 end
 return false
end
local function cover(s,u)
 local battery=s.navies[u.team].charts["Coastal Battery"]
 if battery and s.tiles[u.tile].reef then return 1.5 end
 for _,p in s.ports do
  if p.owner==u.team then
   local d=dist(s,p.id,u.tile)
   if (p.wall and d<=1) or (battery and d==1) then return 1.5 end
  end
 end
 return 1
end
function M.preview(s,k,id)
 local a,d=s.fleet[k],s.fleet[G.at(s,id)]
 if not a or a.hp<=0 or not d or d.team==a.team or dist(s,a.tile,id)>a.range then return nil end
 local v=R.exchange(a,d,cover(s,d),dist(s,a.tile,id))
 local tech=s.navies[a.team].charts
 v.splash={}
 if a.class=="Bombard" and tech["Chain Shot"] then
  for j,u in ipairs(s.fleet) do
   if u.hp>0 and u.team~=a.team and dist(s,u.tile,id)==1 then
    v.splash[j]=math.floor(v.hit*(tech.Salvo and .75 or .5)+.5)
   end
  end
 end
 return v
end
local function credit(s,u)
 local f=s.navies[u.team]
 f.sunk+=1 u.kills+=1
 if u.kills==3 and u.class~="Flagship" and u.hp>0 then
  u.max+=5 u.hp=u.max u.veteran=true f.promotions+=1
 end
end
function M.options(s,k)
 local u=s.fleet[k]
 local opts={}
 if not u or u.hp<=0 or u.spent or s.result then return opts end
 if not u.fired then
  for _,e in ipairs(s.fleet) do
   if e.hp>0 and e.team~=u.team and dist(s,u.tile,e.tile)<=u.range then opts[e.tile]="Fire" end
  end
  if R.capture(u,s.tiles[u.tile]) and s.tiles[u.tile].owner then opts[u.tile]="Light" end
 end
 if u.moved then return opts end
 local board={}
 for i,t in ipairs(s.tiles) do
  local b=table.clone(t)
  b.occupied=G.at(s,i)
  if s.navies[u.team].charts["Reef Pilots"] then b.buoy=u.team end
  for _,e in ipairs(s.fleet) do
   if e.hp>0 and e.team~=u.team and dist(s,i,e.tile)==1 then b.control=e.team break end
  end
  board[i]=b
 end
 local queue={{u.tile,u.move}}
 local seen={[u.tile]=true}
 for _,pair in ipairs(queue) do
  local i,left=pair[1],pair[2]
  for _,j in {i-16,i-1,i+1,i+16} do
   if seen[j] then continue end
   local pos,budget=R.route(board,i,{j},left,s.turn,u.team)
   if pos then
    seen[j]=true opts[j]="Sail"
    if budget>0 then table.insert(queue,{j,budget}) end
   end
  end
 end
 return opts
end
local function execute(s,team,op,k,id)
 local f=s.navies[team]
 if op=="Chart" then
  local cost=M.cost(s,team,k)
  if not cost or f.stars<cost then return false end
  for _,u in ipairs(s.fleet) do
   if u.team==team and u.hp>0 and (k=="Iron Hulls" or (k=="Reinforced Hull" and (u.class=="Cutter" or u.class=="Sloop"))) then
    u.max+=2 u.hp+=2
   end
  end
  f.charts[k]=true f.stars-=cost
  return true
 end
 if type(k)~="number" or k%1~=0 then return false end
 if op=="Train" or op=="Reward" then
  local p=s.ports[k]
  if not p or p.owner~=team then return false end
  if op=="Train" then
   local ship=C.ships[id]
   if not ship or not ship.cost or f.stars<ship.cost or (ship.requires and not f.charts[ship.requires]) then return false end
   if not spawn(s,p,id) then return false end
   f.stars-=ship.cost
  else
   local level=p.rewards[1]
   if not level or not table.find(C.rewards[math.min(level,5)],id) then return false end
   if id=="Flagship" then
    if not spawn(s,p,id) then return false end
   elseif id=="Admiralty Park" then p.parks+=1
   elseif id=="Drydock" then p.drydock=true
   elseif id=="Sea Wall" then p.wall=true
   elseif id=="Supply Growth" then grow(p,3)
   else f.stars+=id=="Prize Court" and 5 or 10 end
   table.remove(p.rewards,1)
  end
  return true
 end
 local u=s.fleet[k]
 if not u or u.hp<=0 or u.spent or u.team~=team then return false end
 if op=="Order" then
  if type(id)~="number" or id%1~=0 or not s.tiles[id] then return false end
  local kind=M.options(s,k)[id]
  if kind=="Sail" then
   u.tile=id u.moved=true u.spent=u.fired or false
  elseif kind=="Fire" then
   local defender=s.fleet[G.at(s,id)]
   local v=M.preview(s,k,id)
   u.hp=v.attacker defender.hp=v.defender
   if defender.hp==0 then credit(s,u) end
   if u.hp==0 then credit(s,defender) end
   for j,damage in v.splash do
    local target=s.fleet[j]
    target.hp=math.max(0,target.hp-damage)
    if target.hp==0 then credit(s,u) end
   end
   u.fired=true u.spent=u.class~="Cutter" or u.moved or u.hp==0
  elseif kind=="Light" then s.tiles[id],s.fleet[k]=R.capture(u,s.tiles[id])
  else return false end
  return true
 end
 if u.fired then return false end
 if op=="Repair" then
  if u.moved or (not u.poison and u.hp==u.max) then return false end
  s.fleet[k]=R.recover(u)
  return true
 end
 if id~=u.tile then return false end
 if op=="Claim" then
  local p=s.ports[id]
  if not p or p.owner~=0 or p.home or u.start~=id then return false end
  p.owner=team u.port=id
 elseif op=="Harvest" then
  local node=s.tiles[id]
  local pearl=node.resource=="Pearl Beds"
  local cost=pearl and 5 or 2
  if not node.resource or not f.charts[pearl and "Pearl Diving" or "Salvage Rights"] or f.stars<cost then return false end
  local supply=(pearl and 2 or 1)+(f.charts["Deep Salvage"] and 1 or 0)
  grow(s.ports[u.port],supply)
  f.supply+=supply f.stars-=cost node.resource=nil
 else return false end
 u.spent=true
 return true
end
function M.act(s,rev,team,op,k,id)
 if rev~=s.rev or s.result or (team~=1 and team~=2) then return false end
 if not execute(s,team,op,k,id) then return false end
 s.rev+=1
 return true
end
function M.ledger(s,team)
 local f=s.navies[team]
 local entries={}
 local function add(name,n,value)
  table.insert(entries,{name=name,count=n,value=value})
 end
 local hp,levels,tiers,parks,flags=0,0,0,0,0
 for _,p in s.ports do
  if p.owner==team then levels+=p.level-1 parks+=p.parks end
 end
 for _,u in ipairs(s.fleet) do
  if u.team==team and u.hp>0 then
   hp+=u.hp
   if u.class=="Flagship" then flags+=1 end
  end
 end
 for name in f.charts do tiers+=C.nodes[name].tier end
 add("Beacons",G.count(s,team),100)
 add("Fleet HP",hp,1)
 add("Port upgrades",levels,50)
 add("Chart tiers",tiers,100)
 add("Sunk",f.sunk,25)
 add("Supply",f.supply,5)
 add("Promotions",f.promotions,50)
 add("Parks",parks,250)
 add("Flagships",flags,50)
 local percent=C.difficulty[s.difficulty][1]
 local raw,score=R.score(entries,percent)
 return {entries=entries,raw=raw,percent=percent,score=score}
end
-- Call after both teams have completed their orders.
function M.settle(s,rev)
 if rev~=s.rev or s.result then return false end
 for team=1,2 do
  s.streak[team]=R.signal(s.streak[team],G.count(s,team),s.turn)
  if not s.practice and s.streak[team]>=3 then s.result=team==1 and "Victory" or "Defeat" end
 end
 if s.turn==30 or s.result then
  s.ledgers={M.ledger(s,1),M.ledger(s,2)}
  local a,b=s.ledgers[1].raw,s.ledgers[2].raw
  s.result=s.result or (a==b and "Draw" or a>b and "Victory" or "Defeat")
 else
  s.turn+=1
  for team=1,2 do s.navies[team].stars+=M.income(s,team) end
  for _,u in ipairs(s.fleet) do u.start=u.tile u.moved=false u.spent=false u.fired=false end
 end
 s.rev+=1
 return true
end
return table.freeze(M)
