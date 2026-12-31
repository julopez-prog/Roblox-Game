-- E3. Pure regional rules. Persistent map is a seed, permanent discoveries and last sight.
local B=require(script.Parent.VillageBook)
local T=require(script.Parent.Reach)
local M={}
local abs,min,max,floor=math.abs,math.min,math.max,math.floor
local function cell(x,y) return x..","..y end
local function hash(seed,x,y,stream)
 local z=(seed*149+x*2731+y*761+stream*49999)%1000003
 return ((z*z*17+349*z+137)%100003)/100003
end
function M.init(s)
 local r=s.route
 if not r or r.region then return end
 local seed=s.battle.seed or s.week or 9
 r.region={version=1,seed=seed,size=64,iris={gold=3,diamonds=0,mythos=0,stone=2,food=4,pop=2,work="Timber",level=1},
  bank={gold=0,diamonds=0,mythos=0},gate=true,port=true,auto=false,reserve=6,
  scout={x=2,y=0,hp=8,id="Dawn",moves=2,attack=true},seen={},consumed=0,lines={},last="No arrivals"}
 if s.auto then r.region.lines.metal=true end
 M.observe(s)
end
-- Geology, resources and visual detail use independent streams. A downhill river
-- meanders at most one column per row and drains into the southern sea.
function M.tile(g,x,y)
 local n=g.size/2
 if x<= -n or y<= -n or x>=n or y>=n then return "Edge",0 end
 local seed=g.seed
 local shore=n-4-floor(hash(seed,floor(x/3),floor(y/3),1)*3)
 if abs(x)>shore or abs(y)>shore then return "Sea",0 end
 local h=math.clamp(floor((n-y)*5/g.size),0,4)
 local function stream(j)
  return abs(j)<=4 and 0 or floor(2.5*math.sin((abs(j)-4)*.32)*(seed%2==1 and 1 or -1)+.5)
 end
 if x==stream(y) or x==stream(y-1) then return y==0 and "Span" or y==2 and "Ford" or "River",h end
 if y==0 and abs(x)<=2 then return abs(x)==2 and (x<0 and "Iris" or "Home") or "Road",2 end
 if y==1 and abs(x)==1 then return "Dock",2 end
 if y==-2 and x==2 then return "Ruin",2 end
 if y==2 and x==-2 then return "Light",2 end
 if abs(x)<=3 and abs(y)<=2 then
  local dx=abs(x)-2
  if dx==1 and y==-1 then return "Grove",2 end
  if dx==1 and y==0 then return "Stone",2 end
  if dx==1 and y==1 then return "Gold",2 end
  if dx<=0 or y==2 then return "Grass",2 end
 end
 local elevation=math.noise(x/4+seed%103,y/5,seed%67+.23)
 local wet=math.noise(x/6,y/4+seed%113,2.55)
 if elevation>.22 then return "Ridge",h+1 end
 if elevation<-.23 then return "Marsh",1 end
 if hash(seed,x,y,2)<.12 then return "Stone",h end
 return wet>.08 and "Grove" or wet<-.13 and "Dunes" or "Grass",h
end
function M.observe(s)
 local g=s.route.region
 if not g.seed then return end
 local p=g.scout
 local function sight(x,y,r)
  for u=x-r,x+r do for v=y-r,y+r do
   if M.tile(g,u,v)~="Edge" then g.seen[cell(u,v)]=s.turn end
  end end
 end
 sight(-1,0,2) sight(1,0,2)
 if not p.voyage then sight(p.x,p.y,2) end
 if g.lit then sight(-2,2,3) end
 if s.corps then for _,u in s.corps.men do if u.state=="active" then sight(u.x,u.y,3) end end end
end
local function visible(g,x,y)
 local p=g.scout
 return abs(x)<=3 and abs(y)<=2 or not p.voyage and abs(x-p.x)<=2 and abs(y-p.y)<=2 or g.lit and abs(x+2)<=3 and abs(y-2)<=3
end
function M.public(s,state)
 if not s.route then return state end
 local r=table.clone(s.route)
 local g=table.clone(r.region)
 r.region=g state.route=r
 local map={}
 for id,turn in g.seen do
  local a,b=id:match("^([%-0-9]+),([%-0-9]+)$")
  local x,y=tonumber(a),tonumber(b)
  local k,h=M.tile(g,x,y)
  local live=visible(g,x,y)
  if s.corps then for _,u in s.corps.men do if u.state=="active" and abs(x-u.x)<=3 and abs(y-u.y)<=3 then live=true break end end end
  map[id]={k,h,live and 0 or turn,floor(hash(g.seed,x,y,4)*4)}
 end
 g.seed=nil g.seen=nil g.map=map
 -- A moving rival can disappear into memory. Never send a hidden position.
 g.patrol=nil
 local q=s.route.region.patrol
 if q and visible(g,q.x,q.y) then g.patrol={x=q.x,y=q.y} end
 return state
end
local function kind(g,x,y)
 if g.map then local t=g.map[cell(x,y)] return t and t[1] or "Edge" end
 return M.tile(g,x,y)
end
function M.valid(r,whole)
 local g=r.region
 if not g then return true end -- migration from Passage
 if type(g)~="table" or g.version~=1 or not whole(g.seed) or (g.size~=64 and g.size~=128) then return false end
 for _,k in {"iris","bank","scout","seen","lines"} do if type(g[k])~="table" then return false end end
 for _,k in {"gate","port","auto"} do if type(g[k])~="boolean" then return false end end
 for _,k in {"gold","diamonds","mythos"} do if not whole(g.bank[k]) or not whole(g.iris[k]) then return false end end
 for _,k in {"food","pop","stone","level"} do if not whole(g.iris[k]) then return false end end
 local p=g.scout
 if not table.find({"Timber","Gold","Farm","Stone"},g.iris.work) or g.iris.level<1 or g.iris.level>3 or g.iris.pop>5 then return false end
 if p.voyage and (type(p.voyage)~="table" or not whole(p.voyage.due) or not table.find({-2,2},p.voyage.target) or not table.find({-2,2},p.voyage.origin) or r.cart and r.cart.port) then return false end
 return whole(g.reserve) and g.reserve>=6 and g.reserve<=12 and whole(g.consumed) and whole(p.moves) and p.moves<=2 and whole(p.hp) and type(p.attack)=="boolean" and type(p.x)=="number" and type(p.y)=="number" and abs(p.x)<g.size/2 and abs(p.y)<g.size/2
end
function M.room(s,k)
 local n=B.limit(s,k)-s[k]
 for _,job in s.queues do n-=(job.cost[k] or 0) end
 return max(0,n)
end
function M.load(s)
 local r=s.route
 if not r or r.cart then return 0 end
 local keep=r.region and r.region.reserve or 6
 return max(0,min(6,8,r.stock-keep,M.room(s,"wood")))
end
function M.blocked(r)
 if not r.cart then return end
 if r.cart.port then
  if not r.region.port then return "Port closed" end
 elseif not r.open then return "Bridge down"
 elseif not r.region.gate then return "Gate shut" end
end
function M.arrive(s,turn)
 turn=turn or s.turn
 local r=s.route local c=r.cart
 if not c or c.due>turn or M.blocked(r) then return end
 local k=c.material or "wood"
 if M.room(s,k)<c.qty then return end
 s[k]+=c.qty r.cart=nil
 local g=r.region
 g.last="Iris #"..c.id.." · +"..c.qty.." "..k.." · turn "..turn
 g.arrived=c.id
 return g.last
end
local function launch(s,k,n,sea)
 local r=s.route local v=r.region.iris
 if r.cart then return nil,"Cart #"..r.cart.id.." is still out" end
 if sea then
  if not r.region.port or r.region.scout.voyage then return nil,"Open the port and free the berth" end
 elseif not r.open or not r.region.gate then return nil,"Open the gate and repair the bridge first" end
 if n<=0 then return nil,M.room(s,k)==0 and "Free "..k.." storage at home" or "Nothing above the Iris reserve. Assign a crew." end
 if k=="wood" then r.stock-=n else v[k]-=n end
 r.id+=1
 r.cart={id=r.id,from="Iris",to="Home",material=k,qty=n,due=s.turn+(sea and 3 or 1),port=sea}
 return "Cart #"..r.id.." · "..n.." "..k.." · due T"..r.cart.due
end
M.lines={wood={"Mill",3,3},stone={"Lift",2,5},metal={"Forge",2}}
function M.reason(s,k)
 local d=M.lines[k]
 if not s.tech.Mechanization then return "Research Mechanization" end
 if not s.tech.Power then return "Research Power" end
 if k=="wood" and not s.tech.Automatic then return "Research Automatic" end
 if B.count(s,"Workshop")==0 then return "Build a workshop" end
 if k=="wood" and B.count(s,"Mill")==0 then return "Build a Mill" end
 if k=="metal" and B.count(s,"Forge")==0 then return "Build a Forge" end
 if d[3] and not T.available(s.battle,d[3]) then return k=="wood" and "Build or reclaim woodcutters" or "Build or reclaim the quarry" end
 if not s.auto then return "Power off" end
 if s.tasks[k] then return "Crew busy" end
 local f=s.battle.field
 local w=d[3] and f and f.crew[tostring(d[3])]
 if w and w.worked then return "Crew worked this turn" end
 if M.room(s,k)<d[2] or (s.cargo[k] or 0)>0 then return "Free "..d[2].." "..k.." slots" end
 if k=="metal" and s.ore<2 then return "Supply 2 ore" end
end
-- The field has a single market. Each cardinal neighbor pays once.
function M.market(s)
 local b=s.battle
 if not s.route or not b or not b.keep or not T.available(b,4) then return 0 end
 local plaza=T.site(b,4)
 local lots=T.lots(b)
 local seen,total={},0
 for _,lot in s.plots do
  local i=lots[lot.slot]
  if not i or lot.frame or seen[i] or T.distance(b,i,plaza)~=1 then continue end
  local n=0
  if lot.kind=="Mill" and T.available(b,3) then n=B.tier(s,3)
  elseif lot.kind=="Windmill" and T.available(b,6) then n=1
  elseif lot.kind=="Forge" and s.auto then n=B.tier(s,4) end
  total+=n seen[i]=true
 end
 return total
end
function M.produce(s,log)
 local bonus=M.market(s)
 if bonus>0 then s.gold+=bonus log("Market links · +"..bonus.." gold","District") end
 local g=s.route.region
 local stopped={}
 for _,k in {"wood","stone","metal"} do
  if g.lines[k] then
   local why=M.reason(s,k)
   if why then table.insert(stopped,M.lines[k][1].." · "..why)
   else
    if k=="metal" then s.ore-=2 end
    s[k]+=M.lines[k][2]
    log(M.lines[k][1].." +"..M.lines[k][2].." "..k,"District")
   end
  end
 end
 g.halt=table.concat(stopped," / ")
 if g.halt~="" then log(g.halt,"District") end
end
local dirs={North={0,-1},South={0,1},East={1,0},West={-1,0}}
-- Check the destination again on arrival. A free dock can fill after departure.
local function fieldOccupant(s,x,y)
 if not s.corps then return end
 for _,u in s.corps.men do
  if u.state=="active" and u.x==x and u.y==y then return u.role.." #"..u.id end
 end
 local f=s.corps.foe
 if f and f.x==x and f.y==y then return "rival patrol" end
end
local function step(s,d)
 local r=s.route local g=r.region local p=g.scout
 if p.voyage then return nil,"Scout aboard. Wait for landing." end
 local x,y=p.x+dirs[d][1],p.y+dirs[d][2]
 local k=kind(g,x,y)
 local occupant=fieldOccupant(s,x,y)
 if occupant then return nil,"Occupied by "..occupant end
 if k=="Sea" or k=="River" or k=="Edge" then return nil,"Use the bridge, ford or port" end
 if k=="Span" and not r.open then return nil,"Bridge down. Use the ford or repair." end
 if k=="Home" and not g.gate then return nil,"Open the east gate" end
 if k=="Ford" and s.turn%4==0 then return nil,"Ford flooded. Wait one turn." end
 local cost=if y==0 and p.y==0 and abs(x)<=2 and abs(p.x)<=2 then 1 else 2
 if cost>p.moves then return nil,"Need "..cost.." movement. End turn to refill." end
 p.moves-=cost p.x=x p.y=y
 M.observe(s)
 if k=="Ruin" and not g.find then g.find=true s.gold+=3 return "Watch ruins · +3 gold once" end
 if k=="Light" then g.lit=true M.observe(s) return "Lighthouse lit · coast charted" end
 return "Dawn · "..k.." · "..p.moves.." movement left"
end
M.dir=dirs
function M.price(g)
 local v=g.iris
 local cost=10*v.level
 return min(v.gold,cost),max(0,cost-v.gold)
end
M.money={gold=true,diamonds=true,mythos=true}
M.views={Crossing=true,Iris=true,Boundary=true,Port=true,Vaults=true,Schedule=true,Lines=true,Patrol=true,Region=true,Ship=true,Survey=true}
M.pages={SendTimber="Crossing",CloseRoad="Crossing",MendRoad="Crossing",UsePort="Crossing",UnloadCart="Crossing",ToggleGate="Boundary",RestoreGate="Boundary",TogglePort="Port",SendStone="Port",SendFood="Port",Sail="Patrol",ReturnShip="Patrol",MoveScout="Patrol",Volley="Patrol",Deposit="Vaults",Withdraw="Vaults",CrewIris="Iris",ImproveIris="Iris",FeedIris="Iris",Reserve="Schedule",Standing="Schedule",Machine="Lines",SwitchGrid="Lines",Light="Patrol"}
function M.apply(s,k,a,b)
 local r=s.route
 if not r then return nil,"Connect Iris first" end
 local g=r.region local v=g.iris local c=r.cart local p=g.scout
 if k=="SendTimber" then return launch(s,"wood",M.load(s),false)
 elseif k=="CloseRoad" then
  if not r.open or not c or c.port or c.due<=s.turn then return nil,"Send a road cart first" end
  r.open=false return "Bridge down · cargo held at Iris crossing"
 elseif k=="MendRoad" then
  if r.open then return nil,"Bridge already open" end
  if s.stone<2 then return nil,"Need "..(2-s.stone).." more stone at home" end
  s.stone-=2 r.open=true
  return M.arrive(s) or "Bridge repaired · check cart arrival"
 elseif k=="ToggleGate" then
  g.gate=not g.gate
  return M.arrive(s) or (g.gate and "Gate opened" or "Gate closed · road traffic paused")
 elseif k=="RestoreGate" then
  if g.consumed>0 then return nil,"East gate already reinforced" end
  if s.wood<10 then return nil,s.wood.." of 10 wood here. Deliver "..(10-s.wood).." more." end
  s.wood-=10 g.consumed=10 g.gate=true
  s.battle.hp=min(s.battle.maxHp or 14,s.battle.hp+4)
  return M.arrive(s) or "East gate reinforced · 10 wood spent"
 elseif k=="TogglePort" then
  g.port=not g.port
  return M.arrive(s) or (g.port and "Port accessible" or "Port closed · sea arrivals held")
 elseif k=="UsePort" then
  if not c or c.port or not M.blocked(r) then return nil,"Only stranded carts can use the port" end
  if not g.port or p.voyage then return nil,"Open the port and free the berth" end
  c.port=true c.due=max(s.turn,c.due)+2
  return "Port booked · arrival on turn "..c.due
 elseif k=="SendStone" or k=="SendFood" then
  local key=k=="SendFood" and "food" or "stone"
  return launch(s,key,min(4,v[key],M.room(s,key)),true)
 elseif k=="UnloadCart" then
  local msg=M.arrive(s)
  if msg then return msg end
  return nil,M.blocked(r) or "Wait for arrival and clear space for the whole load"
 elseif k=="CrewIris" then
  if not table.find({"Timber","Stone","Farm","Gold"},a) then return nil,"Choose an Iris trade" end
  v.work=a return "Iris · crew assigned to "..a
 elseif k=="FeedIris" then
  if v.pop>=5 then return nil,"Iris has reached 5 people" end
  if v.food<4 then return nil,"Assign Farm until Iris has 4 food" end
  v.food-=4 v.pop+=1 return "Iris grew · +1 yield"
 elseif k=="ImproveIris" then
  if v.level>=3 then return nil,"Yard at maximum level" end
  local localCost,remote=M.price(g)
  if remote>0 and not s.tech.Banking then return nil,"Research Banking or earn "..remote.." more local gold" end
  if remote>g.bank.gold then return nil,"Deposit "..(remote-g.bank.gold).." more gold at the bank" end
  v.gold-=localCost g.bank.gold-=remote v.level+=1
  return "Iris level "..v.level.." · "..localCost.." local + "..remote.." bank gold"
 elseif k=="Deposit" or k=="Withdraw" then
  if not s.tech.Banking then return nil,"Research Banking first" end
  if not M.money[a] or not table.find({"Home","Iris","Eight"},b) or b=="Eight" and a~="gold" then return nil,"Choose a bankable currency" end
  local from,to=b=="Iris" and v or s,g.bank
  if k=="Withdraw" then from,to=to,from end
  local n=b=="Eight" and 8 or 1
  if from[a]<n then return nil,"Need "..(n-from[a]).." more "..a.." at the source" end
  from[a]-=n to[a]+=n
  return k.." · "..n.." "..a.." · bank holds "..g.bank[a]
 elseif k=="Standing" or k=="Reserve" then
  if not s.tech.Dispatch or not s.tech.Mechanization or not s.tech.Banking then return nil,"Research Dispatch after Banking and Mechanization" end
  if k=="Standing" then g.auto=not g.auto return g.auto and "Automatic dispatch on" or "Manual dispatch" end
  g.reserve=g.reserve==6 and 10 or 6 return "Iris keeps "..g.reserve.." wood"
 elseif k=="Machine" or k=="SwitchGrid" then
  if not s.tech.Mechanization then return nil,"Research Mechanization" end
  if k=="SwitchGrid" then
   if not s.tech.Power then return nil,"Research Power" end
   if B.count(s,"Workshop")==0 then return nil,"Build a workshop" end
   s.auto=not s.auto return s.auto and "Power on" or "Power off · crews available"
  end
  if not M.lines[a] then return nil,"Choose a production site" end
  if not g.lines[a] then
   local why=M.reason(s,a)
   if why and why~="Power off" then return nil,why end
  end
  g.lines[a]=not g.lines[a]
  return M.lines[a][1]..(g.lines[a] and " connected" or " manual")
 elseif k=="MoveScout" and dirs[a] then return step(s,a)
 elseif k=="Volley" then
  if not p.attack or p.voyage then return nil,"No attack available" end
  local q=g.patrol
  if not q or abs(q.x-p.x)+abs(q.y-p.y)>2 then return nil,"No rival within two steps" end
  p.attack=false g.patrol=nil g.cleared=true return "Pass cleared"
 elseif k=="Sail" then
  if not g.port or p.voyage or c and c.port then return nil,"Port closed or berth occupied" end
  if p.moves<2 or abs(p.x)~=2 or p.y~=0 then return nil,"Start at either village with 2 movement" end
  local occupant=fieldOccupant(s,-p.x,0)
  if occupant then return nil,"Clear the landing first · "..occupant end
  p.voyage={origin=p.x,target=-p.x,due=s.turn+1} p.moves=0
  return "Dawn embarked · moves spent"
 elseif k=="ReturnShip" and p.voyage then
  p.voyage.target=p.voyage.origin p.voyage.due=s.turn+1 p.voyage.waiting=nil
  return "Returning to origin next turn"
 elseif k=="Light" and g.lit~=nil then g.lit=not g.lit M.observe(s) return g.lit and "Light restored" or "Chart retained" end
 return nil,"Choose an available regional action"
end
function M.next(s,log)
 local r=s.route local g=r.region local v=g.iris local p=g.scout
 local n=v.level+v.pop-2
 if v.work=="Timber" then r.stock=min(12,r.stock+n)
 elseif v.work=="Stone" then v.stone=min(20,v.stone+n)
 elseif v.work=="Gold" then v.gold+=n
 else v.food=min(24,v.food+2*n) end
 if g.auto and s.tech.Dispatch and not r.cart and r.open and g.gate and M.load(s)>0 then
  log(launch(s,"wood",M.load(s),false),"Palace")
 end
 local trip=p.voyage
 if trip then
  if trip.due<=s.turn then
   local occupant=fieldOccupant(s,trip.target,0)
   if occupant or trip.target~=trip.origin and (not g.port or trip.target>0 and not g.gate) then
    trip.waiting=occupant and ("Clear landing · "..occupant) or "Open the port and east gate"
    trip.due=s.turn+1
    log("Dawn aboard · "..trip.waiting,"Gate")
   else
    p.x=trip.target p.y=0 p.voyage=nil log("Dawn landed · moves next turn","Gate")
   end
  end
 else p.moves=2 p.attack=true end
 if not g.cleared then g.patrol={x=-2+s.turn%3,y=-3} end
 M.observe(s)
end
return M
