-- Lantern Reach is its own small campaign. The server owns every position and action.
local G=require(script.Parent.Watershed)
local T={}
function T.home(b) return b.keep or 32 end
function T.beacon(b) return b.flag or 18 end
function T.distance(b,i,j) if b.keep then return G.distance(i,j) end return T.dist(i,j) end
T.eras={
 {"Fir Gate","Watch captain","Mark the beacon before round 6."},
 {"Ember Steps","Firebrand","The beacon takes fire from round 5."},
 {"Reed Mirror","Marsh archer","Arrows hit soldiers two tiles away."},
 {"Glacier Run","Iron ram","Keep strikes deal 6 damage."},
 {"Crownfall","Storm lord","Ranged attacks and siege damage combine."},
}
T.allies={"Archer","Pikeman","Warden","Falconer","Seraph","Guard","Rider"}
T.models={"Longbow","Pikeman","Warden","Falconer","Seraph","SunwardGuard","Lancer"}
T.bosses={"Harrier","Cinder","Reef","Rime","Tempest"}
T.ranges={Guard=1,Rider=1,Archer=3,Pikeman=2,Warden=1,Falconer=4,Seraph=3}
T.health={7,10,15,6,12,10,8}
T.baseTier={1,2,2,3,3,1,2}
function T.level(b,j)
 local levels=b and b.field and b.field.levels
 return levels and levels[tostring(j)] or 1
end
function T.improvement(b,j)
 local level=T.level(b,j)
 local need=({[4]="Trade",[6]="Granary",[9]="Hunting",[10]="Drill",[11]="Drill",[12]="Drill",[13]="Drill",[14]="Prospect"})[j]
 if not need then return end
 return level==2 and (j==10 and "Engineering" or "Masonry") or need,level,level*4
end
T.bonus={Guard=1,Rider=1,Pikeman=2,Warden=3,Falconer=1,Seraph=3}
function T.round(s) return s.turn-(s.battle.offset or 0) end
function T.setup(s,seed)
 local b=s.battle
 local m=G.get(seed)
 b.seed=seed b.attempt=m.attempt b.contract="Hold8" b.profile=G.version b.signature=m.signature
 b.keep=m.keep b.flag=m.flag b.rot=m.rot b.theme=m.theme b.bridges=m.bridges
 b.sites=m.stores[1] b.army[1].i=m.start
 for n,i in m.fronts do b.army[n+1].i=i end
 b.closed={} b.deferred={}
 b.offset=s.turn-1
 if s.era then T.init(s,false) end
 local era=s.era or 1
 b.hp=s.tech.Bulwark and 17 or 14
 b.maxHp=b.hp
 b.army[2].hp+=era-1
 b.army[2].rank=T.eras[era][2]
 for _,u in b.army do u.maxHp=u.hp end
 G.remember(b,s.turn)
end
function T.shut(b,i)
 if not table.find(b.bridges,i) then return false end
 if T.at(b,i) then b.deferred[tostring(i)]=true return false end
 b.closed[tostring(i)]=true b.deferred[tostring(i)]=nil return true
end
local function pass(b,i)
 if not b.keep then return i<=35 and not T.blocked[i] end
 if b.cells then
  local cell=b.cells[tostring(i)]
  return cell and cell[4]==0 and (cell[1]~=1 or b.cuts and b.cuts[tostring(i)]) and cell[1]~=3
 end
 return i<=4096 and (G.get(b.seed).a[i]~=1 or b.cuts and b.cuts[tostring(i)]) and not b.closed[tostring(i)]
end
function T.update(s)
 local b=s.battle
 if b and b.keep then
  for k in b.deferred do T.shut(b,tonumber(k)) end
  G.remember(b,s.turn)
 end
end
function T.public(s)
 local r=table.clone(s) r.receipts=nil r.seed=nil
 if s.battle and s.battle.keep then
  r.battle=G.public(s.battle)
  if s.battle.result=="Victory" then r.battle.victorySeed=s.battle.seed end
 end
 return r
end
T.blocked={[10]=true,[12]=true,[24]=true,[26]=true}
T.keep=32
T.colors={"FF813A","B87BF7","328BF9","EF4162"}
T.names={"Sunward","Rainvale","Nightfin","Rosethorn"}
function T.xy(i) return (i-1)%7+1,math.ceil(i/7) end
function T.dist(i,j)
 local x,y=T.xy(i) local u,v=T.xy(j)
 return math.abs(x-u)+math.abs(y-v)
end
function T.start()
 return {hp=14,result="",kills=0,shield=false,relief=false,standard=false,army={
  {i=25,hp=12,k=1,unit="Warrior",used=false},
  {i=1,hp=5,k=2,unit="Rider"},
  {i=7,hp=6,k=4,unit="Warrior"}}}
end
function T.at(b,i)
 for n,u in b.army do if u.hp>0 and u.i==i then return u,n end end
end
-- State is sparse so an older campaign has intact, friendly sites on load.
T.lots=G.district
T.facilities={"Gold mine","Diamond mine","Woodcutters","Market","Quarry","Farm","West wall","East wall","Hunting lodge","Military base","Army outpost I","Army outpost II","Army outpost III","Gold works"}
function T.site(b,j)
 if not b.sites then return end
 if j==0 then return b.keep end
 if b.field and j~=1 and j~=4 and j~=6 then return b.field.sites[tostring(j)] end
 if j>8 then return end
 if j==7 or j==8 then
  return b.keep+(j==7 and -1 or 1)*(b.sites[2]-b.keep)/2
 end
 return b.sites[({4,3,2,6,5,7})[j]]
end
function T.address(b,id)
 for j=0,#T.facilities do if T.site(b,j)==id then return j end end
end
-- Resolve resources from authoritative geometry. A spent deposit survives
-- save/load. Developed land follows the player, wild outcrops belong to one map.
local crops={[6]="Herd",[7]="Timber",[8]="Crystal",[9]="Rock",[10]="Herd",[12]="Timber",[15]="Rock",[17]="Crystal"}
function T.land(s,id)
 local b=s.battle
 if not b or not b.sites or not id or id<1 or id>4096 or id%1~=0 or T.address(b,id) or id==b.flag then return end
 local slot=table.find(G.district(b),id)
 if slot then
  for _,p in s.plots do if p.slot==slot then return "Building",slot,p end end
  for _,q in s.queues do if q.slot==slot then return "Work",slot,q end end
  if s.harvests and s.harvests[tostring(slot)] then return "Land",slot end
  if slot==11 and b.field then return "Vein",slot end
  return crops[slot] or "Land",slot
 end
 if T.distance(b,id,b.keep)>4 then return end
 local terrain,wet
 if b.cells then
  local c=b.cells[tostring(id)]
  if not c or c[4]>0 then return end
  terrain,wet=c[1],c[5]==1
 else
  local m=G.get(b.seed)
  terrain,wet=m.a[id],m.water[id]
 end
 if wet then return "River" end
 if b.cuts and b.cuts[tostring(id)] then return "Cleared" end
 if terrain==1 then return "Rock" end
 local key=(id*73+math.floor(id/64)*5)%17
 if key%3==1 or key%4==0 then return "Timber" end
 return "Field"
end
function T.status(b,j)
 if j==0 then
  local hp=b and b.hp or 14
  return hp,b and b.maxHp or 14,hp<=0 and "Destroyed" or "Owned"
 end
 local hp=b and b.posts and b.posts[tostring(j)] or 6
 return hp,6,hp==0 and "Destroyed" or hp<6 and "Captured" or "Owned"
end
function T.available(b,j)
 if b and b.field and not T.site(b,j) then return false end
 local _,_,state=T.status(b,j)
 return state=="Owned"
end
-- Field orders share one ruleset for server execution and fog-filtered previews.
T.jobs={
 [2]={"Geology","Crystal","Diamond miner",8,"Diamonds",5},
 [3]={"Forestry","Timber","Lumberjack",7,"Wood",3},
 [5]={"Mining","Rock","Stonecutter",9,"Stone",4},
 [9]={"Hunting","Herd","Hunter",6,"Food",7},
 [14]={"Prospect","Vein","Prospector",11,"Gold",2},
}
T.tools={[1]="Aurum1",[2]="Lode",[3]="Timber1",[4]="Market",[5]="Alpine",[6]="Croft",[9]="Lodge",[10]="Barracks",[11]="Outpost",[12]="Outpost",[13]="Outpost",[14]="Aurum1"}
function T.job(kind)
 for j,d in T.jobs do if kind==d[2] then return j end end
end
function T.worker(b,id)
 if b.field then for k,w in b.field.crew do if id==w.i then return tonumber(k),w end end end
end
function T.border(i,j)
 return math.min(i,j)..":"..math.max(i,j)
end
function T.wall(b,i,j)
 if b.field then return b.field.walls[T.border(i,j)] end
end
local function inside(b,i)
 return i>=1 and i<=4096 and i%1==0 and (T.distance(b,b.keep,i)<=4 or table.find(G.district(b),i)~=nil)
end
function T.pads(s,j,focus)
 local b=s.battle
 local list={}
 local lots=G.district(b)
 local target=focus or T.jobs[j] and lots[T.jobs[j][4]] or b.keep
 for _,id in lots do
  if T.land(s,id)=="Land" and not T.at(b,id) and not T.worker(b,id) then table.insert(list,id) end
 end
 local side=(b.sites[2]-b.keep)/2
 local back=(b.keep-b.flag)/2
 for _,id in {b.sites[2],b.sites[3],b.sites[5],b.keep-side,b.keep+side,b.keep+back,b.keep+back-side} do
  if id~=focus and not T.address(b,id) and not T.at(b,id) and not T.worker(b,id) and pass(b,id) and not table.find(list,id) then table.insert(list,id) end
 end
 table.sort(list,function(i,k)
  local function rank(id)
   local d=T.distance(b,target,id)
   if not T.jobs[j] then return d end
   local best=99
   for _,v in {id-64,id+64,id-1,id+1} do
    if inside(b,v) and not T.address(b,v) and not T.at(b,v) and not T.worker(b,v) and not T.wall(b,id,v) and (pass(b,v) or j==5 and T.land(s,v)=="Rock") then
     best=math.min(best,T.distance(b,target,v))
    end
   end
   return best*10+d
  end
  local x,y=rank(i),rank(k)
  if x==y then return i<k end
  return x<y
 end)
 return list
end
local function neighbors(b,i)
 local list={}
 for _,v in {i-64,i+1,i+64,i-1} do
  if v>0 and v<=4096 and T.distance(b,i,v)==1 then table.insert(list,v) end
 end
 return list
end
function T.steps(s,j,spawn)
 local b=s.battle
 local w=b.field.crew[tostring(j)]
 local start=spawn and T.site(b,j) or w and w.i
 local list={}
 if not start or not T.available(b,j) or not spawn and w.used then return list end
 local seen={[start]=true}
 local function visit(id)
  for _,v in neighbors(b,id) do
   if not seen[v] and inside(b,v) and not T.wall(b,id,v) and not T.at(b,v) and not T.worker(b,v) and v~=b.keep and v~=b.flag then
    local kind=T.land(s,v)
    if (pass(b,v) and (not T.address(b,v) or not spawn)) or (j==5 and kind=="Rock") then
     seen[v]=true
     if not spawn or not T.address(b,v) and kind~="Building" then table.insert(list,v) end
    end
   end
  end
 end
 visit(start)
 if not spawn then
  for i=1,#list do if pass(b,list[i]) then visit(list[i]) end end
 else
  -- Prefer spawning directly on the selected deposit when it touches the site.
  local target=b.field.targets[tostring(j)] or G.district(b)[T.jobs[j][4]]
  table.sort(list,function(a,c)
   local function weight(id)
    return T.distance(b,id,target)*2+(T.land(s,id)==T.jobs[j][2] and 0 or 1)
   end
   return weight(a)<weight(c)
  end)
 end
 return list
end
function T.init(s,old)
 local b=s.battle
 b.field={sites={},crew={},walls={},uses={},reserved={},targets={},crop=0}
 if old then
  for j,active in {[3]=s.worker~="",[5]=s.stonekeeper,[2]=s.seam>0} do
   if active then
    local k=tostring(j)
    s.tech[T.jobs[j][1]]=true
    b.field.sites[k]=b.sites[({[3]=2,[5]=5,[2]=3})[j]]
    local spawn=T.steps(s,j,true)[1]
    if spawn then b.field.crew[k]={i=spawn,used=false,worked=false} end
   end
  end
 end
 s.worker=b.field.crew["3"] and "Lumberjack" or ""
 s.stonekeeper=b.field.crew["5"]~=nil
end
function T.capacity(b)
 local n,max=0,T.available(b,10) and 3 or 1
 for _,u in b.army do if u.k==1 and u.hp>0 then n+=1 end end
 for j=11,13 do if T.available(b,j) then max+=1+T.level(b,j) end end
 return n,max
end
function T.support(b,u)
 if not b or not b.field or not u or u.k~=1 or u.hp<=0 then return false end
 for j=11,13 do
  local id=T.site(b,j)
  if id and T.available(b,j) and math.abs((id-1)%64-(u.i-1)%64)<=1 and math.abs(math.ceil(id/64)-math.ceil(u.i/64))<=1 then return true end
 end
 return false
end
-- Walk a ray between tile centers. Corner crossings check both boundary edges.
function T.sight(b,i,j)
 if not b.field then return true end
 local dx=(j-1)%64-(i-1)%64
 local dy=math.ceil(j/64)-math.ceil(i/64)
 local x,y=math.sign(dx),math.sign(dy)*64
 local nx,ny=math.abs(dx),math.abs(dy)
 local a,c=0,0
 while a<nx or c<ny do
  local q=(1+2*a)*ny-(1+2*c)*nx
  local h,v=q<=0 and x or 0,q>=0 and y or 0
  if T.wall(b,i,i+h) or T.wall(b,i,i+v) or h*v~=0 and (T.wall(b,i+h,i+h+v) or T.wall(b,i+v,i+h+v)) then return false end
  i+=h+v
  if h~=0 then a+=1 end
  if v~=0 then c+=1 end
  if i~=j and not pass(b,i) then return false end
 end
 return true
end
function T.canHit(b,u,id)
 return not u.attacked and T.distance(b,u.i,id)<=T.range(u) and T.sight(b,u.i,id)
end
function T.price(j) return j==10 and 3 or 2 end
-- A free bed and a walkable deployment square are different requirements.
function T.training(s,j)
 local b=s.battle
 if not T.available(b,10) then return "Build or restore your military base.","Base" end
 if not T.allies[j] then return "Choose a troop.","Train" end
 if T.level(b,10)<T.baseTier[j] then return "Upgrade military base to level "..T.baseTier[j]..".","Upgrade" end
 local n,cap=T.capacity(b)
 if n>=cap then
  for p=11,13 do
   if not T.available(b,p) then
    return T.site(b,p) and "Restore an outpost to regain 2 slots." or "An outpost adds 2 slots for 2 gold.","Post",p
   end
  end
  return "All three posts active. Army at full capacity.","Roster"
 end
 for _,id in T.moves(b,T.site(b,10),false,true) do
  if not T.address(b,id) then
   if s.gold<4 and s.diamonds<1 then return "Need "..(4-s.gold).." more gold or 1 diamond.","Funds" end
   return nil,nil,id
  end
 end
 return "No exit. Move a unit off an unwalled tile beside the base.","Exit"
end
function T.fieldOrder(s,op,a,x,y)
 local b=s.battle local f=b.field
 local j,id=tonumber(a),tonumber(x)
 if op=="Reap" then
  if f.crop<=0 or not T.available(b,6) then return nil,"No free harvest at the farm" end
  local n=f.crop s.food+=n f.crop=0 return "Farm · +"..n.." food"
 end
 if not j or tostring(j)~=a or j%1~=0 then return nil,"Choose a valid target" end
 if op=="Improve" then
  local tech,level,price=T.improvement(b,j)
  if not tech or not T.available(b,j) then return nil,"Select a working structure" end
  if level>=3 then return nil,"Maximum level reached" end
  if not s.tech[tech] then return nil,"Research "..tech.." first" end
  if s.gold<price then return nil,"Short "..(price-s.gold).." gold" end
  s.gold-=price f.levels=f.levels or {} f.levels[a]=level+1
  return T.facilities[j].." · Level "..(level+1)
 elseif op=="Place" then
  local job=T.jobs[j]
  if not (job or j>=10 and j<=13) or T.site(b,j) then return nil,"Choose an unbuilt site" end
  if job and not s.tech[job[1]] then return nil,"Research "..job[1].." first" end
  if not id or not table.find(T.pads(s,j),id) then return nil,"Choose a free foundation" end
  local cost=T.price(j)
  if s.gold<cost then return nil,"Need "..(cost-s.gold).." more gold ("..s.gold.."/"..cost..")." end
  if y and tonumber(y)~=0 then
   local target=tonumber(y)
   if not target or not job or T.land(s,target)~=job[2] then return nil,"Choose a matching deposit" end
   f.targets[a]=target
  end
  if f.targets[a]==id then return nil,"Leave the deposit open" end
  s.gold-=cost f.sites[a]=id
  local slot=table.find(G.district(b),id)
  if slot then f.reserved[tostring(slot)]=true end
  return T.facilities[j].." built · −"..cost.." gold"
 elseif op=="Wall" then
  if not id or not inside(b,j) or not inside(b,id) or T.distance(b,j,id)~=1 or T.land(s,j)=="River" or T.land(s,id)=="River" then return nil,"Select a land edge inside your borders" end
  local key=T.border(j,id) local wall=f.walls[key]
  local level=wall and wall.level+1 or 1
  if level>3 then return nil,"Level 3 · maximum" end
  if s.gold<level+1 then return nil,"Need "..(level+1).." gold" end
  s.gold-=level+1
  f.walls[key]={a=j,b=id,level=level,hp=4*level}
  return "Wall · level "..level.." · "..4*level.." HP"
 elseif op=="Train" then
  local problem,_,spawn=T.training(s,j)
  if problem then return nil,problem end
  local n,cap=T.capacity(b)
  if x=="Gold" and s.gold>=4 then s.gold-=4
  elseif x=="Diamonds" and s.gold<4 and s.diamonds>=1 then s.diamonds-=1
  else return nil,"Train for 4 gold or use 1 diamond if short" end
  local hp=T.health[j]+(s.tech.Mail and 3 or 0)
  table.insert(b.army,{i=spawn,hp=hp,maxHp=hp,k=1,unit=T.allies[j],fresh=true,wind=s.tech.Wind and (j==1 or j==4),used=false})
  return T.allies[j].." · Move + attack · "..(n+1).."/"..cap
 end
 local job=T.jobs[j]
 if not job or not s.tech[job[1]] or not T.available(b,j) then return nil,"Research and build a working site" end
 local w=f.crew[a]
 if op=="HireJob" then
  if w then return nil,"Already staffed" end
  if s.gold<2 then return nil,"Need "..(2-s.gold).." more gold to hire ("..s.gold.."/2)." end
  local i=T.steps(s,j,true)[1]
  if not i then return nil,"Clear a tile next to the site" end
  f.crew[a]={i=i,used=false,worked=false} s.gold-=2
  if j==3 then s.worker="Lumberjack" elseif j==5 then s.stonekeeper=true end
  return job[3].." hired · move and work now"
 elseif op=="Walk" and w and id and table.find(T.steps(s,j),id) then
  w.used=true w.i=id return job[3].." moved · "..(T.land(s,id)==job[2] and not w.worked and "work here" or "rest until next turn")
 end
 return nil,"Choose a reachable tile with a ready worker"
end
local function besieged(b,j)
 local id=T.site(b,j)
 if not id then return false end
 local occupant=T.at(b,id)
 if occupant then return occupant.k~=1 end
 for _,u in b.army do
  if u.k~=1 and u.hp>0 and T.distance(b,u.i,id)==1 and not T.wall(b,u.i,id) then return true end
 end
 return false
end
local function siege(b,log)
 if not b.sites or b.shield then return end
 for j,name in T.facilities do
  local hp=T.status(b,j)
  if hp>0 and besieged(b,j) then
   b.posts=b.posts or {}
   b.posts[tostring(j)]=hp-3
   log("Enemy hit your "..name.." (−3 HP)"..(hp==6 and " captured · 3/6 HP" or " destroyed · 0/6 HP"),"Battle")
  end
 end
end
function T.moves(b,i,enemy,deploy)
 local list={}
 local occupant=T.at(b,i)
 if not deploy and not enemy and occupant and occupant.k==1 and occupant.moved then return list end
 local w=b.keep and 64 or 7
 for _,j in {i+w,i-1,i+1,i-w} do
  if j>0 and j~=T.home(b) and T.distance(b,i,j)==1 and pass(b,j) and not T.at(b,j) and (enemy or not T.worker(b,j) and not T.wall(b,i,j)) then table.insert(list,j) end
 end
 return list
end
function T.hit(s,u)
 return (s.tech.Drill and 5 or 3)+(s.tech.Ballista and 1 or 0)+(u and T.bonus[u.unit] or 0)+(T.support(s.battle,u) and 3 or 0)
end
function T.range(u) return (T.ranges[u.unit] or 2)+(u.wind and 1 or 0) end
function T.action(s,op,a,c)
 local b=s.battle
 if not b then return nil,"Join Lantern Reach to train" end
 if op=="Reclaim" then
  local j=tonumber(a)
  if not j or tostring(j)~=a or not T.facilities[j] or not b.sites or not T.site(b,j) or T.available(b,j) then return nil,"Choose a lost structure" end
  if besieged(b,j) then return nil,"Clear nearby rivals or occupy the site" end
  b.posts[a]=nil
  if not next(b.posts) then b.posts=nil end
  return T.facilities[j].." restored · 6/6 HP"
 end
 if op=="Recruit" or op=="Levy" then
  if b.field then return nil,"Train at your military base" end
  local tier=op=="Recruit" and 1 or tonumber(a)
  if not tier or tier%1~=0 or tier<1 or tier>(s.era or 1) then return nil,"Reach this island first" end
  local kind=T.allies[tier]
  if b.relief then return nil,"Relief already called" end
  if s.gold<4 then return nil,"Collect 4 gold for reinforcements" end
  local cell=T.moves(b,T.home(b))[1]
  if not cell then return nil,"Free an adjacent tile" end
  s.gold-=4 b.relief=true
  local hp=T.health[tier]+(s.tech.Mail and 3 or 0)
  table.insert(b.army,{i=cell,hp=hp,maxHp=hp,k=1,unit=kind,wind=s.tech.Wind and (tier==1 or tier==4),used=false})
  return kind.." arrived"
 elseif op=="Shield" then
  if b.shield or s.wood<2 then return nil,"Needs 2 wood and no active shield" end
  if s.era==5 then b.hp=math.min(b.maxHp,b.hp+1) end
  b.shield=true s.wood-=2 return "Keep protected for this turn"
 end
 local u=b.army[tonumber(a)]
 local to=tonumber(c)
 if not u or u.hp<=0 or u.k~=1 or u.used or not to or to%1~=0 or to<1 or to>(b.keep and 4096 or 35) then return nil,"Select a ready Sunward unit" end
 if b.keep then
  local cell=b.cells and b.cells[tostring(to)]
  if b.cells and (not cell or cell[4]~=0) or not b.cells and not G.visible(b)[tostring(to)] then
   return nil,"Scout that tile before issuing orders"
  end
 end
 local enemy=T.at(b,to)
 local msg
 if enemy and enemy.k~=1 and T.canHit(b,u,to) then
  local damage=math.min(enemy.hp,T.hit(s,u))
  enemy.hp-=damage u.attacked=true
  if enemy.hp==0 then b.kills+=1 s.gold+=2 msg="Rival defeated  /  +2 gold" end
  msg="Your "..u.unit.." hit "..T.names[enemy.k].." (−"..damage.." HP)"..(msg and " · "..msg or "")
 elseif table.find(T.moves(b,u.i),to) then
  u.moved=true u.i=to msg="Advanced one tile"
  if b.posts then
   for j,name in T.facilities do
    if T.site(b,j)==to and not T.available(b,j) then
     b.posts[tostring(j)]=nil
     if not next(b.posts) then b.posts=nil end
     msg=name.." restored · 6/6 HP"
    end
   end
  end
  if to==T.beacon(b) and not b.standard then b.standard=true local prize=not s.beaconPaid and 4 or 0
   s.gold+=prize s.beaconPaid=true msg="Beacon captured  /  +"..prize.." gold" end
 else return nil,"Move one tile or attack in range" end
 u.used=not u.fresh or (u.moved and u.attacked) or false
 return msg
end
-- Shortest unoccupied path. Seek an adjacent soldier before damaging the keep.
local function nextStep(b,u)
 local q={u.i} local from={[u.i]=u.i}
 for _,i in ipairs(q) do
  if T.distance(b,i,T.home(b))==1 then
   while from[i]~=u.i and i~=u.i do i=from[i] end
   return i
  end
  for _,j in T.moves(b,i,true) do
   if not from[j] then from[j]=i table.insert(q,j) end
  end
 end
end
function T.advance(s,log)
 local b=s.battle
 local function breach(i,j)
  local wall=T.wall(b,i,j)
  if not wall then return false end
  wall.hp-=2
  if wall.hp<=0 then b.field.walls[T.border(i,j)]=nil end
  log(wall.hp>0 and "Wall held · "..wall.hp.." HP" or "Wall breached","Battle")
  return true
 end
 local function attack(u)
  for _,a in b.army do
   if a.k==1 and a.hp>0 and T.distance(b,a.i,u.i)<=((u.rank and (s.era==3 or s.era==5)) and 2 or 1) then
    if breach(u.i,a.i) then return true end
    if not T.sight(b,u.i,a.i) then continue end
    a.hp=math.max(0,a.hp-2)
    log((u.rank or T.names[u.k]).." hit your "..a.unit.." for 2","Battle")
    return true
   end
  end
  if T.distance(b,u.i,T.home(b))==1 then
   if breach(u.i,T.home(b)) then return true end
   for j=7,8 do
    if T.site(b,j)==u.i and T.available(b,j) then log(T.facilities[j].." blocked the assault","Battle") return true end
   end
   local damage=b.shield and 0 or ((s.era or 1)>=4 and 6 or 4)
   b.hp=math.max(0,b.hp-damage)
   log(T.names[u.k]..(damage>0 and " struck the keep for "..damage or " stopped by the shield"),"Battle")
   return true
  end
 end
 local era=s.era or 1
 if b.keep and not b.standard and b.kills<2 and T.round(s)>=(era==2 and 5 or 6) then
  b.hp=math.max(0,b.hp-5)
  log("Unclaimed beacon · siege fire −5 HP","Battle")
 end
 for _,u in b.army do
  if u.k==1 then u.used=false u.fresh=nil u.attacked=nil u.moved=nil
  elseif u.hp>0 and not attack(u) then
   local step=nextStep(b,u)
   if step and breach(u.i,step) then continue end
   u.i=step or u.i
   if not attack(u) and (not b.keep or G.visible(b)[tostring(u.i)]) then log(T.names[u.k].." advanced","Battle") end
  end
 end
 siege(b,log)
 if b.field then
  for _,w in b.field.crew do w.used=false w.worked=false end
  for _,a in b.army do
   if T.support(b,a) and a.hp<a.maxHp then
    a.hp=math.min(a.maxHp,a.hp+4) log(a.unit.." recovered at the outpost","Battle")
   end
  end
 end
 b.shield=false
 if b.hp<=0 then b.result="Defeat"
 elseif b.kills>=2 or T.round(s)>=8 then b.result="Victory" end
 if b.result~="" then log(b.result.." at "..T.eras[s.era or 1][1],"Battle") end
end
function T.danger(s)
 if not s.battle or s.battle.result~="" then return false end
 for _,u in s.battle.army do
  if u.hp>0 and u.k~=1 and T.distance(s.battle,u.i,T.home(s.battle))<=4 then return true end
 end
 return false
end
return T
