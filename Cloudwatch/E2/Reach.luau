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
T.allies={"Archer","Pikeman","Warden","Falconer","Seraph"}
T.models={"Longbow","Pikeman","Warden","Falconer","Seraph"}
T.bosses={"Harrier","Cinder","Reef","Rime","Tempest"}
T.ranges={Archer=3,Pikeman=2,Warden=1,Falconer=4,Seraph=3}
T.health={7,10,15,6,12}
T.bonus={Pikeman=1,Warden=2,Seraph=2}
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
T.facilities={"Gold mine","Gem mine","Woodcutters","Market","Quarry","Farm","West wall","East wall"}
function T.site(b,j)
 if not b.sites then return end
 if j==0 then return b.keep end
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
 local _,_,state=T.status(b,j)
 return state=="Owned"
end
local function besieged(b,j)
 local id=T.site(b,j)
 if not id then return false end
 local occupant=T.at(b,id)
 if occupant then return occupant.k~=1 end
 for _,u in b.army do
  if u.k~=1 and u.hp>0 and T.distance(b,u.i,id)==1 then return true end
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
   log(name..(hp==6 and " captured · 3/6 HP" or " destroyed · 0/6 HP"),"Battle")
  end
 end
end
function T.moves(b,i)
 local list={}
 local w=b.keep and 64 or 7
 for _,j in {i+w,i-1,i+1,i-w} do
  if j>0 and j~=T.home(b) and T.distance(b,i,j)==1 and pass(b,j) and not T.at(b,j) then table.insert(list,j) end
 end
 return list
end
function T.hit(s,u)
 return (s.tech.Drill and 5 or 3)+(s.tech.Ballista and 1 or 0)+(u and T.bonus[u.unit] or 0)
end
function T.range(u) return (T.ranges[u.unit] or 2)+(u.wind and 1 or 0) end
function T.action(s,op,a,c)
 local b=s.battle
 if not b then return nil,"Join Lantern Reach to train" end
 if op=="Reclaim" then
  local j=tonumber(a)
  if not j or tostring(j)~=a or not T.facilities[j] or not b.sites or T.available(b,j) then return nil,"Choose a lost structure" end
  if besieged(b,j) then return nil,"Clear nearby rivals or occupy the site" end
  b.posts[a]=nil
  if not next(b.posts) then b.posts=nil end
  return T.facilities[j].." restored · 6/6 HP"
 end
 if op=="Recruit" or op=="Levy" then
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
 if enemy and enemy.k~=1 and T.distance(b,u.i,to)<=T.range(u) then
  enemy.hp=math.max(0,enemy.hp-T.hit(s,u))
  if enemy.hp==0 then b.kills+=1 s.gold+=2 msg="Rival defeated  /  +2 gold"
  else msg=T.names[enemy.k].." hit for "..T.hit(s,u) end
 elseif table.find(T.moves(b,u.i),to) then
  u.i=to msg="Advanced one tile"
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
 u.used=true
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
  for _,j in T.moves(b,i) do
   if not from[j] then from[j]=i table.insert(q,j) end
  end
 end
end
function T.advance(s,log)
 local b=s.battle
 local function attack(u)
  for _,a in b.army do
   if a.k==1 and a.hp>0 and T.distance(b,a.i,u.i)<=((u.rank and (s.era==3 or s.era==5)) and 2 or 1) then
    a.hp=math.max(0,a.hp-2)
    log((u.rank or T.names[u.k]).." hit your "..a.unit.." for 2","Battle")
    return true
   end
  end
  if T.distance(b,u.i,T.home(b))==1 then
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
  if u.k==1 then u.used=false
  elseif u.hp>0 and not attack(u) then
   u.i=nextStep(b,u) or u.i
   if not attack(u) and (not b.keep or G.visible(b)[tostring(u.i)]) then log(T.names[u.k].." advanced","Battle") end
  end
 end
 siege(b,log)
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
