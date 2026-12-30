-- Lantern Reach is its own small campaign. The server owns every position and action.
local T={}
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
function T.moves(b,i)
 local list={}
 for _,j in {i+7,i-1,i+1,i-7} do
  if j>0 and j<36 and j~=T.keep and not T.blocked[j] and T.dist(i,j)==1 and not T.at(b,j) then table.insert(list,j) end
 end
 return list
end
function T.hit(s) return s.tech.Drill and 5 or 3 end
function T.range(u) return u.unit=="Archer" and 3 or 2 end
function T.action(s,op,a,c)
 local b=s.battle
 if not b then return nil,"Join Lantern Reach to train" end
 if op=="Recruit" then
  if b.relief then return nil,"Archers already called" end
  if s.gold<4 then return nil,"Collect 4 gold for archers" end
  local cell=T.moves(b,T.keep)[1]
  if not cell then return nil,"Free an adjacent tile" end
  s.gold-=4 b.relief=true
  table.insert(b.army,{i=cell,hp=7,k=1,unit="Archer",used=false})
  return "Archers arrived"
 elseif op=="Shield" then
  if b.shield or s.wood<2 then return nil,"Needs 2 wood and no active shield" end
  b.shield=true s.wood-=2 return "Keep protected for this turn"
 end
 local u=b.army[tonumber(a)]
 local to=tonumber(c)
 if not u or u.hp<=0 or u.k~=1 or u.used or not to or to%1~=0 or to<1 or to>35 then return nil,"Select a ready Sunward unit" end
 local enemy=T.at(b,to)
 local msg
 if enemy and enemy.k~=1 and T.dist(u.i,to)<=T.range(u) then
  enemy.hp=math.max(0,enemy.hp-T.hit(s))
  if enemy.hp==0 then b.kills+=1 s.gold+=2 msg="Rival defeated  /  +2 gold"
  else msg=T.names[enemy.k].." hit for "..T.hit(s) end
 elseif table.find(T.moves(b,u.i),to) then
  u.i=to msg="Advanced one tile"
  if to==18 and not b.standard then b.standard=true s.gold+=4 msg="Beacon captured  /  +4 gold" end
 else return nil,"Move one tile or attack in range" end
 u.used=true
 return msg
end
-- Shortest unoccupied path. Seek an adjacent soldier before damaging the keep.
local function nextStep(b,u)
 local q={u.i} local from={[u.i]=u.i}
 for _,i in ipairs(q) do
  if T.dist(i,T.keep)==1 then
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
   if a.k==1 and a.hp>0 and T.dist(a.i,u.i)==1 then
    a.hp=math.max(0,a.hp-2)
    log(T.names[u.k].." hit your "..a.unit.." for 2","Battle")
    return true
   end
  end
  if T.dist(u.i,T.keep)==1 then
   local damage=b.shield and 0 or 4
   b.hp=math.max(0,b.hp-damage)
   log(T.names[u.k]..(damage>0 and " struck the keep for 4" or " stopped by the shield"),"Battle")
   return true
  end
 end
 for _,u in b.army do
  if u.k==1 then u.used=false
  elseif u.hp>0 and not attack(u) then
   u.i=nextStep(b,u) or u.i
   if not attack(u) then log(T.names[u.k].." advanced","Battle") end
  end
 end
 b.shield=false
 if b.hp<=0 then b.result="Defeat"
 elseif b.kills>=2 or s.turn>=8 then b.result="Victory" end
 if b.result~="" then log(b.result.." at Lantern Reach","Battle") end
end
function T.danger(s)
 if not s.battle or s.battle.result~="" then return false end
 for _,u in s.battle.army do
  if u.hp>0 and u.k~=1 and T.dist(u.i,T.keep)<=4 then return true end
 end
 return false
end
return T
