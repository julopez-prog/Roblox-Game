-- E4. One field register per charter. Keys are stable (never array offsets).
local M=require(script.Parent.Marchlands)
local A={}
-- hp, attack, defense, movement, reach, spaces, gold, study, model, metal
A.roles={
 Warrior={10,2,2,1,1,1,6,"","SunwardGuard"},
 Defender={15,1,3,1,1,2,8,"Drill","Pavise"},
 Archer={10,2,1,1,2,1,8,"Drill","Longbow"},
 Rider={10,2,1,2,1,2,9,"Riding","Lancer"},
 Swordsman={15,3,3,1,1,2,14,"Mail","Pikeman"},
 Knight={10,3,1,3,1,3,20,"Engineering","Lancer"},
 Guard={20,4,4,1,1,2,0,"","Warden"},
 Rifle={10,3,1,1,3,2,14,"Metallurgy","FieldRifle"},
 Spotter={10,1,1,2,2,1,8,"Drill","Falconer"},
 Shield={15,1,3,1,1,2,10,"Mail","Pavise"},
 Jet={12,4,2,0,6,6,24,"Air","Kestrel",6},
 Interceptor={10,3,2,0,4,2,12,"Air","SignalTower"}
}
A.names={"Warrior","Defender","Archer","Rider","Swordsman","Knight","Guard","Rifle","Spotter","Shield","Jet","Interceptor"}
A.exits={{1,0},{2,1},{2,-1},{3,0}}
A.views={Command=true,Enlist=true,Dossier=true,Register=true,Company=true,March=true,Hospital=true,Patient=true,Fortify=true,Forecast=true,Airpower=true,Dispatches=true}
A.ops={
 Muster={1,"Command"},Post={1,"Fortify"},Enlarge={1,"Fortify"},Book={2,"Register"},WithdrawOrder={2,"Register"},
 Deploy={3,"Company"},Recall={2,"Register"},Disband={2,"Register"},SelectBand={2,"Company"},
 MarchUnit={4,"Company"},Skirmish={1,"Command"},Fight={2,"Company"},Mark={2,"Company"},
 Ward={1,"Hospital"},Medicine={1,"Hospital"},Priority={2,"Hospital"},MendWard={1,"Hospital"},
 SalvageBay={1,"Hospital"},Airstrip={1,"Airpower"},Tower={1,"Airpower"},AimRail={1,"Airpower"},Sortie={2,"Airpower"}
}
for page in A.views do M.views[page]=true end
for op,v in A.ops do M.pages[op]=v[2] end
function A.new()
 return {version=1,nextId=1,post=0,ward=0,men={},victories=0,history={},last="Field base established"}
end
local function record(c,msg)
 c.last=msg table.insert(c.history,1,msg) c.history[13]=nil
 return msg
end
function A.spaces(c)
 local n,b=0,0
 for _,u in c.men do
  if u.state=="active" then n+=A.roles[u.role][6]
  elseif u.state=="booked" or u.state=="ready" then b+=A.roles[u.role][6] end
 end
 return n,b,({[0]=0,20,30,40})[c.post]
end
function A.beds(c)
 local busy,waiting=0,0
 for _,u in c.men do
  if u.state=="care" then busy+=1 elseif u.state=="waiting" then waiting+=1 end
 end
 return busy,c.broken and 1 or ({[0]=1,4,6})[c.ward],waiting
end
function A.urgent(c)
 local q={}
 for _,u in c.men do
  if u.state=="waiting" or u.state=="care" or u.state=="reserve" then table.insert(q,u) end
 end
 local rank={waiting=1,care=2,reserve=3}
 table.sort(q,function(a,b)
  if a.state~=b.state then return rank[a.state]<rank[b.state] end
  if a.deadline~=b.deadline then return a.deadline<b.deadline end
  if a.due~=b.due then return a.due<b.due end
  if (a.priority==true)~=(b.priority==true) then return a.priority==true end
  return a.id<b.id
 end)
 return q
end
function A.warning(s)
 local c=s.corps
 if not c then return end
 local patient=A.urgent(c)[1]
 if patient and patient.state=="waiting" then
  local left=patient.deadline-s.turn
  return "◆ "..patient.role.." #"..patient.id.." · "..(left==1 and "last turn for a bed" or left.." turns for a bed")
 end
end
function A.list(c)
 local a={}
 for _,u in c.men do table.insert(a,u) end
 table.sort(a,function(l,r) return l.id<r.id end)
 return a
end
local function recruit(c,name,state)
 local id=c.nextId c.nextId+=1
 local u={id=id,role=name,hp=A.roles[name][1],xp=0,state=state}
 c.men[tostring(id)]=u return u
end
local function whole(v) return type(v)=="number" and v>=0 and v%1==0 end
local function point(x,y)
 return type(x)=="number" and type(y)=="number" and x%1==0 and y%1==0 and math.abs(x)<64 and math.abs(y)<64
end
function A.valid(s)
 local c=s.corps
 if c==nil then return true end
 if not s.route or type(c)~="table" or c.version~=1 or not whole(c.nextId) or not whole(c.post) or c.post>3
  or not whole(c.ward) or c.ward>2 or not whole(c.victories) or type(c.men)~="table" or type(c.history)~="table" then return false end
 if c.work and (type(c.work)~="table" or not whole(c.work.due) or c.work.due<=s.turn or type(c.work.repair)~="boolean" or not c.work.repair and c.ward>=2) then return false end
 if c.charge and (type(c.charge)~="table" or not whole(c.charge.due) or not point(c.charge.x,c.charge.y) or not c.foe) then return false end
 if c.broken and c.ward<1 then return false end
 local occupied={}
 for id,u in c.men do
  if type(u)~="table" or not whole(u.id) or u.id<1 or u.id>=c.nextId or tostring(u.id)~=id or not A.roles[u.role]
   or not whole(u.hp) or u.hp>A.roles[u.role][1] or not whole(u.xp) then return false end
  local k=u.state
  if k=="active" then
   if type(u.ready)~="boolean" or u.hp==0 or not point(u.x,u.y) or not whole(u.move) or u.move>A.roles[u.role][4] or occupied[u.x..","..u.y] then return false end
   occupied[u.x..","..u.y]=true
  elseif k=="waiting" then
   if u.hp~=0 or not whole(u.deadline) or u.deadline<=s.turn then return false end
  elseif k=="care" or k=="booked" then
   if not whole(u.due) or u.due<=s.turn or k=="care" and u.hp~=0 then return false end
  elseif k~="ready" and k~="reserve" and k~="lost" then return false end
 end
 local n,b,m=A.spaces(c)
 if c.foe and (not point(c.foe.x,c.foe.y) or not A.roles[c.foe.role] or not whole(c.foe.hp) or c.foe.hp==0 or occupied[c.foe.x..","..c.foe.y]) then return false end
 local busy=A.beds(c)
 return n+b<=m and busy<=({[0]=1,4,6})[c.ward]
end
-- Both terms use pre-hit weights. A lethal hit or missing reach cancels reply.
function A.exchange(l,r,cover,reply,bonus)
 local a,d=A.roles[l.role],A.roles[r.role]
 local attack=a[2]+(bonus or 0)
 local x,y=attack*l.hp/a[1],d[3]*r.hp/d[1]*cover
 local out=math.floor(4.5*attack*x/(x+y)+.5)
 local back=reply and out<r.hp and math.floor(4.5*d[3]*y/(x+y)+.5) or 0
 return out,back,math.max(0,l.hp-back),math.max(0,r.hp-out)
end
-- End of world turn t. The wound event is written exactly once per defeat.
function A.fall(c,u,t,roll)
 if u.state~="active" or u.hp>0 then return end
 u.x=nil u.y=nil u.move=nil u.band=nil u.ready=nil u.priority=nil
 u.roll=roll u.fell=t
 local wounded=roll<(c.medicine and .7 or .6)
 u.state=wounded and "waiting" or "lost"
 if wounded then u.deadline=t+2 end
 return record(c,u.role.." #"..u.id..(wounded and " wounded · bed by T"..u.deadline or " lost in action"))
end
function A.care(c,t)
 local queue={}
 for _,u in A.list(c) do
  if u.state=="care" and u.due<=t then
   u.state="reserve" u.due=nil u.hp=A.roles[u.role][1]
   record(c,u.role.." #"..u.id.." recovered · reserve")
  elseif u.state=="waiting" then table.insert(queue,u) end
 end
 if c.work and c.work.due<=t then
  if c.work.repair then c.broken=nil else c.ward+=1 end
  c.work=nil record(c,"Ward open")
 end
 table.sort(queue,function(a,b)
  if a.deadline~=b.deadline then return a.deadline<b.deadline end
  if (a.priority==true)~=(b.priority==true) then return a.priority==true end
  return a.id<b.id
 end)
 local used,max=A.beds(c)
 for _,u in queue do
  if used<max then
   used+=1 u.state="care" u.due=t+(c.medicine and 1 or 2) u.deadline=nil
   record(c,u.role.." #"..u.id.." admitted · discharge T"..u.due)
  elseif t>=u.deadline then
   u.state="lost" u.lostAt=t u.deadline=nil
   record(c,u.role.." #"..u.id.." lost · no bed by T"..t)
  end
 end
end
local function distance(a,b) return math.max(math.abs(a.x-b.x),math.abs(a.y-b.y)) end
local function cell(s,x,y)
 local g=s.route.region
 if g.map then
  local t=g.map[x..","..y]
  return t and t[1] or "Unknown"
 end
 return M.tile(g,x,y)
end
local function sight(s,a,b)
 local n=distance(a,b)
 for j=1,n-1 do
  local x=math.floor(a.x+(b.x-a.x)*j/n+.5)
  local y=math.floor(a.y+(b.y-a.y)*j/n+.5)
  local k=cell(s,x,y)
  if k=="Ridge" or k=="Grove" or k=="Home" and not s.route.region.gate then return false,k end
  if k=="Unknown" then return false,"unseen terrain" end
 end
 return true
end
local function cover(s,u)
 local k=cell(s,u.x,u.y)
 if k=="Home" and u.id then return 3 end
 if k=="Grove" then return 1.5 end
 if u.id then
  for _,a in s.corps.men do
   if a~=u and a.state=="active" and a.role=="Shield" and distance(u,a)==1 then return 1.5 end
  end
 end
 return 1
end
local function powered(s) return s.tech.Power and s.auto end
local function works(s,u)
 if u.role=="Jet" and not (s.corps.air and powered(s)) then return "Power the airfield first" end
 if u.role=="Interceptor" and not (s.corps.tower and powered(s)) then return "Power the tower first" end
end
function A.forecast(s,u)
 local c=s.corps local foe=c.foe
 if not foe then return nil,"Start a patrol encounter first" end
 if not u or u.state~="active" or not u.ready then return nil,"Unit ready next turn" end
 if works(s,u) then return nil,works(s,u) end
 local d=distance(u,foe)
 if d>A.roles[u.role][5] then return nil,"Range "..A.roles[u.role][5].." · "..d.." tiles away" end
 if u.role=="Rifle" and u.moved and d>1 then return nil,"Hold position to fire at distance" end
 local open,what=sight(s,u,foe)
 if not open and u.role~="Jet" then return nil,"Shot blocked by "..what end
 local reply=d<=A.roles[foe.role][5] and open
 local out,back,l,r=A.exchange(u,foe,cover(s,foe),reply,foe.marked and 1 or 0)
 return {out=out,back=back,hp=l,target=r,cover=cover(s,foe),canReply=reply}
end
local function blocked(s,x,y,ignore)
 local g=s.route.region local k=cell(s,x,y)
 if k=="Edge" or k=="Ridge" or k=="River" or k=="Sea" or k=="Span" and not s.route.open or k=="Ford" and s.turn%4==0 or k=="Home" and not g.gate then return k end
 if not g.scout.voyage and g.scout.x==x and g.scout.y==y then return "Dawn" end
 local c=s.corps
 if c.foe and c.foe.x==x and c.foe.y==y then return "Rival" end
 for _,u in c.men do if u.state=="active" and not ignore[tostring(u.id)] and u.x==x and u.y==y then return u.role end end
end
function A.walk(s,u,dir,group)
 if not u or u.state~="active" or u.move<1 or not M.dir[dir] then return nil,"No movement left. End turn." end
 local c=s.corps local team={}
 local dx,dy=table.unpack(M.dir[dir])
 for id,v in c.men do
  if u==v or group and v.band and v.state=="active" then team[id]=true end
 end
 local positions={}
 for _,v in A.list(c) do
  if team[tostring(v.id)] then
   local x,y=v.x+dx,v.y+dy
   local k=cell(s,x,y)
   local stop=blocked(s,x,y,team)
   if stop then return nil,stop.." blocks #"..v.id..". Hold or split the patrol." end
   local road=v.y==0 and y==0 and math.abs(x)<=2 and math.abs(v.x)<=2
   local price=road and 1 or math.min(2,A.roles[v.role][4])
   if v.move<price or v.move==0 then return nil,v.role.." #"..v.id.." is out of movement. Send patrol instead." end
   table.insert(positions,{u=v,x=x,y=y,cost=price})
  end
 end
 local report={}
 for _,p in positions do
  local v=p.u
  v.x=p.x v.y=p.y v.move-=p.cost v.moved=true
  if not group then v.band=nil end
  table.insert(report,"#"..v.id.." → "..v.x..","..v.y.." · "..v.move.." MP")
 end
 M.observe(s)
 return table.concat(report,"   ")
end
local function defeat(c)
 c.foe=nil c.charge=nil c.victories+=1
 if c.victories==1 then recruit(c,"Guard","reserve") end
 return record(c,c.victories==1 and "Patrol routed · Guard earned in reserve" or "Patrol routed")
end
function A.tick(s,roll,log)
 local c=s.corps if not c then return end
 local t=s.turn local f=c.foe
 if c.charge and f then
  local q=c.charge
  if not powered(s) then q.due+=1 record(c,"Rail suspended · restore grid")
  elseif t>=q.due then
   c.charge=nil
   if f.x==q.x and f.y==q.y and sight(s,{x=2,y=0},f) then
    f.hp=math.max(0,f.hp-8)
    if f.hp==0 then defeat(c) f=nil else record(c,"Rail hit · 8 damage") end
   else record(c,"Rail fired · target moved") end
  end
 end
 if f and f.sortie then
  if t>=f.sortie then
   local target
   for _,v in A.list(c) do
    if v.state=="active" and v.role=="Interceptor" and v.ready and not works(s,v) and distance(f,v)<=4 then
     f.hp=math.max(0,f.hp-7) v.xp+=1 record(c,"Interceptor fired · 7 damage")
     if f.hp==0 then defeat(c) f=nil end
     break
    end
   end
   if f then
    for _,v in A.list(c) do
     if v.state=="active" and v.y==0 and v.x>=-2 and v.x<=2 then target=v break end
    end
    if target then
     target.hp=math.max(0,target.hp-6)
     record(c,"Air raid · #"..target.id.." hit for 6")
     if target.hp==0 then A.fall(c,target,t,roll) end
    else record(c,"Air raid missed · road clear") end
    f.sortie=t+2
   end
  end
 elseif f then
  local target
  for _,v in A.list(c) do
   if v.state=="active" and distance(v,f)<=A.roles[f.role][5] and sight(s,f,v)
    and (not target or v.hp<target.hp) then target=v end
  end
  if target then
   local out,back,hp,remaining=A.exchange(f,target,cover(s,target),target.ready and distance(f,target)<=A.roles[target.role][5] and not works(s,target))
   f.hp=hp target.hp=remaining
   record(c,"Rival hits #"..target.id.." for "..out.." · reply "..back)
   if remaining==0 then A.fall(c,target,t,roll) end
   if f.hp==0 then defeat(c) end
  else
   local dx=f.x<2 and 1 or 0
   if dx>0 and not blocked(s,f.x+dx,f.y,{}) then f.x+=dx
   elseif f.x>=1 and c.ward>0 and not c.broken then c.broken=true record(c,"Ward damaged · repair for 2 wood") end
  end
 end
 if f then f.marked=nil end
 for _,v in c.men do
  if v.state=="booked" and v.due<=t then
   v.state="ready" v.due=nil record(c,v.role.." #"..v.id.." trained · select exit")
  elseif v.state=="active" then v.move=A.roles[v.role][4] v.moved=nil v.ready=true end
 end
 A.care(c,t)
 if log then log(A.warning(s) or c.last,"Army") end
end
function A.apply(s,k,a,b,d,roll)
 if not s.route then return nil,"Connect Iris through Trade routes first" end
 if k=="Muster" then
  if s.corps then return nil,"Field base already built" end
  if s.gold<3 then return nil,"Need 3 gold to commission the base" end
  s.gold-=3 s.corps=A.new() return "Field base built · add an outpost"
 end
 local c=s.corps if not c then return nil,"Commission the field base for 3 gold" end
 local function buy(gold,wood,stone,metal)
  local cost={gold=gold or 0,wood=wood or 0,stone=stone or 0,metal=metal or 0}
  for _,name in {"gold","wood","stone","metal"} do
   if s[name]<cost[name] then return "Need "..cost[name].." "..name.." · short "..(cost[name]-s[name]) end
  end
  for name,n in cost do s[name]-=n end
 end
 local function room(role)
  local n,m,cap=A.spaces(c)
  local short=A.roles[role][6]+n+m-cap
  if short>0 then return "Short "..short.." space · "..(cap==0 and "build an outpost" or cap==40 and "release troops" or "upgrade outpost") end
 end
 local u=c.men[a or ""]
 if k=="Post" or k=="Enlarge" then
  if (k=="Post")~=(c.post==0) or c.post>=3 then return nil,"Check current outpost level" end
  local err=buy(c.post==0 and 2 or 8,c.post==0 and 0 or 4)
  if err then return nil,err end
  c.post+=1 return record(c,"Outpost · "..(10+10*c.post).." spaces")
 elseif k=="Book" then
  local r=A.roles[a]
  if not r or a=="Guard" then return nil,"Win a field engagement to earn the Guard" end
  if r[8]~="" and not s.tech[r[8]] then return nil,"Requires "..r[8] end
  local err=works(s,{role=a}) or room(a) or buy(r[7],0,0,r[10])
  if err then return nil,err end
  u=recruit(c,a,"booked") u.due=s.turn+1
  return record(c,a.." #"..u.id.." booked · deploy T"..u.due)
 elseif k=="WithdrawOrder" then
  if not u or u.state~="booked" then return nil,"Training already complete" end
  local r=A.roles[u.role]
  s.gold+=r[7] local m=r[10] or 0 local B=require(script.Parent.VillageBook)
  local fit=math.min(m,B.limit(s,"metal")-s.metal)
  s.metal+=fit if m>fit then s.cargo.metal=(s.cargo.metal or 0)+m-fit end
  c.men[a]=nil return record(c,"Booking cancelled · +"..r[7].." gold · "..r[6]..(r[6]==1 and " space freed" or " spaces freed")..(m>0 and " · +"..m.." metal" or ""))
 elseif k=="Recall" then
  if not u or u.state~="reserve" then return nil,"Requires a recovered soldier" end
  local err=room(u.role) if err then return nil,err end
  u.state="ready" return record(c,"Return booked · select a free exit")
 elseif k=="Deploy" then
  local pos=A.exits[tonumber(b)]
  if not pos or not u or u.state~="ready" then return nil,"Choose a ready soldier and a valid exit" end
  local stop=blocked(s,pos[1],pos[2],{}) or works(s,u)
  if stop then return nil,stop.." · choose a different exit or clear this square" end
  u.x,u.y=table.unpack(pos) u.state="active" u.move=0 u.ready=false
  M.observe(s) return record(c,u.role.." #"..a.." deployed · ready T"..(s.turn+1))
 elseif k=="Disband" then
  if not u or u.state~="active" or c.foe then return nil,"Withdraw after the engagement ends" end
  u.state="reserve" u.x=nil u.y=nil u.band=nil u.move=nil u.ready=nil
  return record(c,"#"..a.." stood down · space released")
 elseif k=="SelectBand" then
  if not u or u.state~="active" or A.roles[u.role][4]==0 then return nil,"Select a ground unit" end
  u.band=not u.band return record(c,"#"..a..(u.band and " joined formation" or " detached"))
 elseif k=="MarchUnit" then
  if d~="Band" and d~="Solo" then return nil,"Choose formation or patrol" end
  local msg,err=A.walk(s,u,b,d=="Band")
  if not msg then return nil,err end
  return record(c,msg)
 elseif k=="Skirmish" then
  if c.foe or not s.route.open then return nil,"Clear the patrol and repair the bridge first" end
  local n=A.spaces(c)
  if n<1 then return nil,"Deploy a field soldier first" end
  for _,x in {-1,-2,-3} do
   if not blocked(s,x,0,{}) then
    local role=c.victories%3==2 and "Jet" or c.victories%2==0 and "Warrior" or "Rifle"
   if role=="Rifle" and math.abs(2-x)<=3 then continue end
    c.foe={role=role,hp=A.roles[role][1],x=x,y=0}
    if role=="Jet" then c.foe.sortie=s.turn+2 return record(c,"Air raid · road y=0 · move by T"..(s.turn+1)) end
    return record(c,role.." approaching from Iris · inspect Forecast")
   end
  end
  return nil,"Clear an entrance west of the bridge"
 elseif k=="Fight" or k=="Mark" or k=="Sortie" then
  local result,err=A.forecast(s,u) if not result then return nil,err end
  if (u.role=="Jet")~=(k=="Sortie") then return nil,"Jets fly sorties from a powered field" end
  if k=="Mark" and (u.role~="Spotter" or c.foe.marked) then return nil,"Needs a Spotter and an unmarked rival" end
  u.ready=false u.move=0
  if k=="Mark" then c.foe.marked=true return record(c,"Marked · allies gain 1 attack this turn") end
  c.foe.hp=result.target u.hp=result.hp u.xp+=1
  if u.hp==0 then
   local msg=A.fall(c,u,s.turn,roll) A.care(c,s.turn) return msg
  end
  if result.target==0 then return defeat(c) end
  return record(c,"Dealt "..result.out.." · received "..result.back.." · "..u.hp.." HP")
 elseif k=="MendWard" or k=="Ward" or k=="SalvageBay" then
  if c.work or #s.queues>0 then return nil,"Crew busy · finish construction in Work queue" end
  if k=="SalvageBay" then
   if not c.broken or s.wood>=2 then return nil,"Salvage only when the ward needs timber" end
   table.insert(s.queues,{kind="Salvage",left=1,cost={}}) return record(c,"Salvage · 2 wood next turn")
  end
  if k=="Ward" and (c.ward>=2 or c.broken) or k=="MendWard" and not c.broken then return nil,"Check ward condition first" end
  local err=k=="Ward" and buy(4,2) or nil
  if k=="MendWard" then err=buy(0,2) end
  if err then return nil,err end
  c.work={due=s.turn+1,repair=k=="MendWard"} return record(c,"Ward crew · opens T"..c.work.due)
 elseif k=="Medicine" then
  if c.medicine then return nil,"Field Medicine already learned" end
  local err=buy(6) if err then return nil,err end
  c.medicine=true return record(c,"Field Medicine · new admissions take one turn")
 elseif k=="Priority" then
  if not u or u.state~="waiting" then return nil,"Only waiting patients can be prioritized" end
  u.priority=not u.priority return record(c,"#"..a.." · "..(u.priority and "priority within deadline" or "normal priority"))
 elseif k=="Tower" or k=="Airstrip" then
  if not powered(s) then return nil,"Requires Power and an active grid" end
  local prop=k=="Tower" and "tower" or "air"
  if c[prop] then return nil,"Facility already built" end
  local err=buy(0,0,k=="Tower" and 4 or 16,k=="Tower" and 2 or 12)
  if err then return nil,err end
  c[prop]=true return record(c,k.." online")
 elseif k=="AimRail" then
  if not s.rail or not powered(s) or not c.foe or c.charge then return nil,"Needs powered rail, a visible rival and no pending charge" end
  local f=c.foe if f.y~=0 or not sight(s,{x=2,y=0},f) then return nil,"No clear line from the gate" end
  c.charge={x=f.x,y=f.y,due=s.turn+2}
  return record(c,"Rail marked · move by T"..(s.turn+1))
 end
 return nil,"Choose a field order"
end
return A
