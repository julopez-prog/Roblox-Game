-- Saffron east wall. Orders run on VillageWorld's private copy, including previews.
local A=require(script.Parent.FieldArmy)
local M=require(script.Parent.Marchlands)
local S={}
S.views={Bastion=true,Invasion=true,Watch=true,WallPlan=true,Devices=true,Repairs=true,ReviewWall=true,Chronicle=true,Sweep=true,FireLine=true}
S.ops={
 Assault={2,"Bastion"},StoneWall={1,"WallPlan"},Battery={1,"FireLine"},Fuse={1,"FireLine"},Divide={1,"FireLine"},
 HoldGate={1,"Watch"},GuardBay={2,"Watch"},Rejoin={2,"Watch"},Screen={2,"Bastion"},Arm={2,"Devices"},
 Works={2,"Repairs"},SearchLane={2,"Sweep"},Disable={2,"Sweep"},EnterLane={2,"Sweep"}
}
for page in S.views do M.views[page]=true end
for op,info in S.ops do M.pages[op]=info[2] end
S.names={Cable="Cable snare",Bell="Dust bell",Net="Lift net",Vane="Vortex vane"}
S.pads={"Cable","Bell","Net","Vane"}
S.scenarios={Ram="Rainvale ram",Patrol="Three riders",Wing="Sky raiders"}
S.jobs={Rubble={"Salvage",1,0,0},Scree={"Loose stone",1,0,0},Coppice={"Cut timber",2,0,0},Dig={"Dig stone",2,0,0},
 Trail={"Patch trail",1,0,2},Gate={"Rebuild gate",1,10,0},Bay={"Open ward",1,2,0},Battery={"Fix towers",1,2,2}}
function S.new()
 return {version=1,hp=8,max=8,pair=false,fused=false,offline=false,ready={0,0},pads={},spent={},trail=true,
  rubble=false,scree=true,history={},wave=0,guard={},raiders={},shield="None",round=0,outcome="East gate secure",lanes={}}
end
function S.valid(s)
 local d=s.siege
 if d==nil then return true end
 local function uint(v) return type(v)=="number" and v>=0 and v%1==0 end
 if not s.route or type(d)~="table" or d.version~=1 or not uint(d.hp) or (d.max~=8 and d.max~=14) or d.hp>d.max
  or not uint(d.round) or d.round>3 or not uint(d.wave) or type(d.history)~="table" or #d.history>80
  or type(d.guard)~="table" or type(d.lanes)~="table" or type(d.ready)~="table" or not uint(d.ready[1]) or not uint(d.ready[2])
  or type(d.spent)~="table" or type(d.pads)~="table" or type(d.raiders)~="table" or #d.raiders>4 then return false end
 for _,key in {"pair","fused","offline","trail","rubble","scree"} do if type(d[key])~="boolean" then return false end end
 if d.fused and not d.pair or d.live and not S.scenarios[d.live] then return false end
 if d.job and (type(d.job)~="table" or not S.jobs[d.job.kind] or not uint(d.job.due) or d.job.due<=s.turn) then return false end
 if d.shield~="None" and d.shield~="Gate" and d.shield~="Ward" then return false end
 for i,r in d.raiders do
  if r.id~=i or not uint(r.hp) or not uint(r.dist) or r.dist>4 then return false end
 end
 for id in d.guard do if not s.corps or not s.corps.men[id] then return false end end
 for k,v in d.pads do if not S.names[k] or type(v)~="boolean" then return false end end
 return true
end
function S.public(s)
 -- Never forward a rival's undiscovered trap placement to either path button.
 local d=s.siege
 if d then s.siege=table.clone(d) s.siege.secret=nil end
 return s
end
function S.localUnit(u)
 return u.state=="active" and u.ready and not u.moved and math.abs(u.x-2)<=2 and math.abs(u.y)<=2 and A.roles[u.role][4]>0
end
function S.garrison(s)
 local gate,ward={},{}
 if s.corps then for _,u in A.list(s.corps) do
  if S.localUnit(u) then
   local guard=s.siege and s.siege.guard[tostring(u.id)]
   table.insert(guard and ward or gate,u)
  end
 end end
 return gate,ward
end
-- Selection is stable even when the first tower or an earlier trap just killed a target.
function S.target(rows,radius)
 local best
 for _,r in rows do
  if r.hp>0 and r.seen and not r.cover and r.dist<=radius and
   (not best or r.dist<best.dist or r.dist==best.dist and (r.hp<best.hp or r.hp==best.hp and r.id<best.id)) then best=r end
 end
 return best
end
local function add(d,phase,home,away)
 local snap={}
 for i,r in d.raiders do snap[i]={id=r.id,hp=r.hp,dist=r.dist,kind=r.kind} end
 table.insert(d.history,{round=d.round,phase=phase,home=home,away=away,wall=d.hp,men=snap})
 if #d.history>80 then table.remove(d.history,1) end
end
function S.replay(d,rival)
 local rows={}
 for _,e in d.history do
  local msg=if rival then e.away else e.home
  if msg then table.insert(rows,{text=msg,phase=e.phase,wall=e.wall,round=e.round,men=e.men}) end
 end
 return rows
end
local function use(d,k,r,reason)
 if not d.pads[k] then return false end
 d.pads[k]=false d.spent[k]=(d.spent[k] or 0)+1
 add(d,"Approach",S.names[k].." spent · #"..r.id.." "..reason,"#"..r.id.." · "..S.names[k].." · "..reason)
 return true
end
local function fire(s,d)
 if not d.pair or d.offline then return end
 if d.fused and not (s.tech.Power and s.auto) then
  add(d,"Defense","Prism offline · restore grid",nil) return
 end
 for i=1,d.fused and 1 or 2 do
  if d.ready[i]<=s.turn then
   local r=S.target(d.raiders,2)
   if not r then break end
   local shot=d.fused and 10 or 3
   d.ready[i]=s.turn+(d.fused and 2 or 1)
   r.hp=math.max(0,r.hp-shot)
   local detail="#"..r.id.." hit for "..shot.." · "..r.hp.." HP"
   add(d,"Defense",(d.fused and "Prism" or "Tower "..i).." · "..detail.." · ready T"..d.ready[i],detail)
  end
 end
end
S.fire=fire
local function approach(d)
 for _,r in d.raiders do
  if r.hp<=0 then continue end
  r.stop=false r.cover=false
  r.dist=math.max(d.hp==0 and 0 or 1,r.dist-1)
  r.seen=r.dist<=2
  if r.dist>1 then continue end
  use(d,"Bell",r,"raised alarm")
  if r.air then
   r.stop=use(d,"Net",r,"sortie halted")
  else
   if r.group and use(d,"Vane",r,"formation split") then
    for _,u in d.raiders do if u.group then u.split=true end end
   end
   r.stop=use(d,"Cable",r,"stopped")
  end
 end
end
local function contact(s,d,gate,ward,roll)
 for _,u in gate do
  local target=S.target(d.raiders,A.roles[u.role][5])
  if target then
   local hit=A.roles[u.role][2]
   target.hp=math.max(0,target.hp-hit) u.xp+=1
   add(d,"Contact",u.role.." #"..u.id.." hit #"..target.id.." for "..hit,"#"..target.id.." took "..hit)
  end
 end
 local protected=d.shield
 for _,r in d.raiders do
  if r.hp>0 and not r.stop and r.dist<=1 then
   local inside=r.air or r.dist==0
   if not inside and d.hp>0 then
    if protected=="Gate" then
     add(d,"Contact","Gate shield absorbed one hit","Gate shield") protected="None"
    else
     local hit=r.split and 1 or r.power
     d.hp=math.max(0,d.hp-hit) d.impact=true
     if d.hp==0 then
      d.rubble=true d.trail=false s.route.open=false s.route.region.gate=true
      add(d,"Breach","East gate open · trail and bridge cut","East gate breached · enter next turn")
     else add(d,"Contact","Wall −"..hit.." · "..d.hp.." HP","Wall · "..d.hp.." HP") end
    end
   elseif inside then
    if protected=="Ward" then
     protected="None" add(d,"Contact","Ward shield absorbed one hit","Shield blocked attack")
    elseif #ward>0 then
     local u=ward[1]
     u.hp=math.max(0,u.hp-r.power) u.xp+=1
     add(d,"Contact","Ward guard #"..u.id.." · "..u.hp.." HP","Ward guarded")
     if u.hp==0 then
      local msg=A.fall(s.corps,u,s.turn+1,(roll+(u.id-1)*.381966)%1)
      table.remove(ward,1) add(d,"Aftermath",msg,nil)
     end
    elseif s.corps and s.corps.ward>0 and not s.corps.broken then
     s.corps.broken=true add(d,"Contact","Ward struck · need 2 wood","Ward damaged")
    elseif d.pair and not d.offline then
     d.offline=true add(d,"Contact","Battery damaged · 2 wood + 2 stone","Towers silenced")
    else
     d.trail=false s.battle.hp=math.max(1,s.battle.hp-2)
     add(d,"Contact","Palace hit · mine trail blocked","Palace hit")
    end
   end
  end
  r.split=nil
 end
end
function S.resolve(s,roll)
 local d=s.siege
 if not d or not d.live then return true end
 if d.shield~="None" and s.wood<2 then return nil,"Shield needs 2 wood. Clear shield or gather "..(2-s.wood).." more." end
 local gate,ward=S.garrison(s)
 for id in d.guard do
  if not S.localUnit(s.corps.men[id]) then return nil,"Guard #"..id.." moved. Reset garrison orders." end
 end
 d.impact=false d.round+=1
 add(d,"Orders",#gate.." at gate · "..#ward.." at ward",nil)
 if d.shield~="None" then
  s.wood-=2 add(d,"Orders",d.shield.." shield · −2 wood",nil)
 end
 approach(d)
 fire(s,d)
 contact(s,d,gate,ward,roll)
 d.guard={} d.shield="None"
 local count=0
 for _,r in d.raiders do if r.hp>0 then count+=1 end end
 if count==0 or d.round>=3 then
  d.live=nil
  d.outcome=d.hp==0 and "Gate breached" or count==0 and "Raid repelled" or "Gate held"
  add(d,"Aftermath",d.outcome.." · "..(d.hp==0 and "10 wood to rebuild" or d.hp.." HP"),d.outcome)
 else
  d.outcome=count==1 and "1 attacker remains" or count.." attackers remain"
  add(d,"Aftermath",d.outcome,d.outcome)
 end
 d.last=s.turn+1
 return true
end
function S.finish(s,deliver,log)
 local d=s.siege local j=d and d.job
 if not j or j.due>s.turn then return end
 local k=j.kind d.job=nil
 if k=="Gate" then d.hp=d.max s.route.region.gate=true d.outcome="Gate rebuilt"
 elseif k=="Trail" then d.trail=true
 elseif k=="Bay" then s.corps.broken=nil
 elseif k=="Battery" then d.offline=false
 else deliver(s,(k=="Coppice" or k=="Rubble") and "wood" or "stone",2) end
 local receipts={Gate="Gate rebuilt · "..d.hp.." HP",Trail="Trail open · mine accessible",Rubble="Salvage complete · +2 wood",Scree="Loose stone · +2 stone",Coppice="Timber delivered · +2 wood",Dig="Stone delivered · +2 stone",Bay="Ward open · beds restored",Battery="Towers repaired"}
 d.receipt=receipts[k] d.completed=s.turn
 log(d.receipt,"Gate")
end
local function job(s,d,k)
 local j=S.jobs[k] if not j then return nil,"Choose a crew task" end
 if d.job or #s.queues>0 or s.corps and s.corps.work then return nil,"Crew busy · finish the current work first" end
 if k=="Gate" and d.hp==d.max or k=="Trail" and d.trail or k=="Bay" and not (s.corps and s.corps.broken)
  or k=="Battery" and not d.offline then return nil,"No repairs needed here" end
 if k=="Rubble" and not d.rubble or k=="Scree" and not d.scree then return nil,"Exhausted · use local timber or stone" end
 local staged=k=="Gate" and math.min(s.cargo.wood or 0,math.max(0,j[3]-s.wood)) or 0
 if s.wood+staged<j[3] then return nil,"Need "..(j[3]-s.wood-staged).." more wood · "..(d.rubble and "salvage rubble" or "cut local timber") end
 if s.stone<j[4] then return nil,"Need "..(j[4]-s.stone).." more stone · "..(d.scree and "gather loose stone" or "dig locally") end
 if k=="Rubble" then d.rubble=false elseif k=="Scree" then d.scree=false end
 if staged>0 then s.cargo.wood-=staged end
 s.wood-=j[3]-staged s.stone-=j[4]
 d.job={kind=k,due=s.turn+j[2]}
 return j[1].." · ready T"..d.job.due
end
local function raid(s,d,k,roll)
 if d.live or s.corps and s.corps.foe then return nil,"Finish the current engagement first" end
 if not S.scenarios[k] then return nil,"Select an approach" end
 d.live=k d.round=0 d.wave+=1 d.raiders={} d.history={} d.guard={} d.shield="None" d.impact=false
 d.secret=roll<.5 and "North" or "South" d.lanes={}
 local function foe(kind,hp,power,dist)
  table.insert(d.raiders,{id=#d.raiders+1,kind=kind,hp=hp,power=power,dist=dist,seen=dist<=2,air=kind=="Jet",group=k=="Patrol"})
 end
 if k=="Ram" then foe("Ram",28,5,2)
 elseif k=="Patrol" then foe("Rider",8,3,2) foe("Warrior",5,2,2) foe("Rider",6,3,3)
 else foe("Jet",9,4,2) foe("Rider",8,3,2) end
 d.outcome=S.scenarios[k].." approaching"
 add(d,"Plan",d.outcome,"Approach east wall")
 return d.outcome
end
local function sweep(s,d,k,lane)
 if lane~="North" and lane~="South" or d.wave==0 then return nil,"Select a raid and an approach lane" end
 local p=s.route.region.scout
 if p.voyage or p.x~=2 or p.y~=0 then return nil,"Move Dawn to the Palace beside both lanes" end
 if p.moves<1 then return nil,"Dawn needs 1 move next turn" end
 local label=d.lanes[lane]
 if label=="Spent" or label=="Crossed" then return nil,"Lane already cleared" end
 if k=="Disable" and label~="Snare" then return nil,"Scout this lane first" end
 if k=="SearchLane" and label then return nil,"Lane already scouted" end
 p.moves-=1
 if k=="SearchLane" then label=d.secret==lane and "Snare" or "Clear"
 elseif k=="Disable" then label="Spent"
 elseif d.secret==lane then label="Spent" p.moves=0
 else label="Crossed" end
 d.lanes[lane]=label
 if k=="EnterLane" and label=="Spent" then return "Snare sprung · Dawn stopped" end
 return lane.." · "..label
end
function S.apply(s,k,a,roll)
 if not s.route then return nil,"Connect Iris first" end
 local d=s.siege or S.new() s.siege=d
 if k=="Works" then return job(s,d,a) end
 if s.battle.result~="" then return nil,"Enter the next island to continue" end
 if k=="Assault" then return raid(s,d,a,roll) end
 if k=="SearchLane" or k=="Disable" or k=="EnterLane" then return sweep(s,d,k,a) end
 if k=="StoneWall" then
  if d.max==14 or d.hp<8 then return nil,"Requires an intact timber gate" end
  if s.stone<6 then return nil,"Need "..(6-s.stone).." more stone from the crew" end
  s.stone-=6 d.max=14 d.hp=14 return "Stone gate · 14 HP"
 elseif k=="Battery" then
  if d.pair then return nil,"Twin towers built" end
  if s.stone<4 then return nil,"Need "..(4-s.stone).." more stone" end
  s.stone-=4 d.pair=true return "Two towers · 3 damage each"
 elseif k=="Fuse" or k=="Divide" then
  if not d.pair or d.offline or d.fused==(k=="Fuse") then return nil,"Requires two functioning tower sites" end
  if k=="Fuse" and not (s.tech.Power and s.auto) then return nil,"Study Power and switch on the grid" end
  local t=math.max(d.ready[1],d.ready[2]) d.ready={t,t}
  d.fused=k=="Fuse" return d.fused and "Prism · south site free" or "Twin towers restored"
 elseif k=="Arm" then
  if not S.names[a] or d.pads[a] then return nil,"Choose an unarmed trap" end
  if d.live then return nil,"Rearm between raids" end
  if s.wood<1 then return nil,"Gather 1 wood" end
  s.wood-=1 d.pads[a]=true return S.names[a].." armed"
 end
 if not d.live then return nil,"Start an east gate defense first" end
 if k=="Screen" then
  if a~="Gate" and a~="Ward" and a~="None" then return nil,"Choose gate or ward" end
  if a=="Gate" and d.hp==0 then return nil,"The wall has fallen. Shield the ward." end
  if a~="None" and s.wood<2 then return nil,"Need 2 wood for a shield" end
  d.shield=a return a=="None" and "Shield cancelled" or a.." shield queued · pay at turn end"
 elseif k=="HoldGate" then
  d.guard={} return "Garrison holding · overrides cleared"
 elseif k=="GuardBay" or k=="Rejoin" then
  local u=s.corps and s.corps.men[a]
  if not u or not S.localUnit(u) then return nil,"Move a ready ground soldier near the Palace first" end
  d.guard[a]=k=="GuardBay" or nil
  return u.role.." #"..a..(d.guard[a] and " guarding ward" or " holding gate")
 end
 return nil,"Select a gate order"
end
return S
