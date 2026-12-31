local S=require(script.Parent.Siege)
local A=require(script.Parent.FieldArmy)
local D={}
local function wall(d)
 return d.hp==0 and "GateGap" or d.max==14 and "IronGate" or "BastionGate"
end
function D.menu(ui,advice,nav,cmd,add,icon)
 local s=ui.s local p=ui.page local d=s.siege or S.new()
 local gate,ward=S.garrison(s)
 local status=#gate.." hold · "..#ward.." guard ward"
 local hp=d.hp.."/"..d.max.." HP"
 local medical=A.warning(s)
 local function tab(key,title,sub,model) nav(key,title,sub) icon(model) end
 local function act(key,title,sub,desc,model) cmd(key,title,sub,desc) icon(model) end
 local function screen()
  if d.shield~="None" then act("Screen:None","Cancel shield",d.shield,"Keep both wood. No shield next round.","Pavise")
  else
   if d.hp>0 then act("Screen:Gate","Shield gate","2 wood","Absorb the first wall hit. Pay once when the turn ends.","Pavise") end
   act("Screen:Ward","Shield ward","2 wood","Intercept the first attacker inside. Pay at turn end.","Infirmary")
  end
 end
 if p=="Bastion" then
  local message=medical or (d.live and (status.." · "..(d.shield=="None" and "No shield" or d.shield.." shield")) or d.outcome)
  advice("East gate · "..hp,message..(d.live and " · Round "..(d.round+1).."/3" or d.hp==0 and " · Need 10 wood" or ""))
  if d.live then
   tab("Watch","Garrison",#gate.." at gate","Pavise")
   tab("ReviewWall","Orders","Check & commit","BastionGate")
  else tab("Invasion","Defend gate","Pick a raid","Ram") end
  tab("WallPlan","Fortify",d.pair and "Towers & wall" or "Build defenses",wall(d))
  tab("Repairs","Repairs",d.job and "Due T"..d.job.due or "Local crew","TimberMill")
  if d.wave>0 then
   tab("Chronicle","Replay","Two accounts","Mira")
   tab("Sweep","Scout lanes","Dawn","SunwardGuard")
  end
  if s.corps then tab("Hospital","Hospital",s.corps.broken and "Damaged" or "Patients","Infirmary") end
 elseif p=="Invasion" then
  advice("Rainvale at the pass","Choose a three-turn attack. Damage, casualties and repair costs persist.")
  act("Assault:Ram","Siege ram","28 HP · 5 hit","Two hits break timber. A third hit reaches the ward through the gap.","Ram")
  act("Assault:Patrol","Patrol","3 troops","Stop the lead rider and split the group. Towers fire before contact.","Lancer")
  act("Assault:Wing","Air raid","Jet + rider","An aircraft bypasses the gate. Arm a lift net or guard the ward.","Kestrel")
  tab("WallPlan","Fortify",hp,wall(d))
 elseif p=="Watch" then
  advice("Garrison",status..". Choose a soldier to switch duty. Each acts once.")
  act("HoldGate","Hold together","Reset overrides","Return all ready soldiers to the east gate.","Pavise")
  tab("ReviewWall","Orders","Review plan","BastionGate")
  for _,list in {gate,ward} do for _,v in list do
   local key=tostring(v.id) local guard=d.guard[key]
   act((guard and "Rejoin:" or "GuardBay:")..key,v.role.." #"..key,guard and "Undo guard" or "Guard ward",guard and "Rejoin the gate before commitment." or "Leave the gate. Take an incoming ward hit instead of attacking.",A.roles[v.role][9])
  end end
  if #gate+#ward==0 then tab("Command","Field army","Deploy nearby","Barracks") end
 elseif p=="ReviewWall" then
  local alert=d.shield~="None" and (s.wood<2 and "Short on wood. Cancel shield." or d.shield.." shield −2 wood") or "No shield"
  advice("Round "..math.min(3,d.round+1).." of 3",status..". "..alert..". Resolve ends the turn.")
  tab("Watch","Garrison","Change orders","Pavise")
  tab("FireLine","Tower fire","Check targets","Vigil")
  screen()
 elseif p=="WallPlan" then
  advice("Defenses · "..hp,d.max==8 and "Two 5-point hits break timber. Stone buys one more turn." or "Stone withstands two hits of 5. The third opens a breach.")
  tab("FireLine","Towers",d.fused and "Prism" or "Twin sentries","Vigil")
  tab("Devices","Traps","One use each","SnarePad")
  if d.max==8 then act("StoneWall","Stone wall","6 stone","8 → 14 HP. Takes three hits of 5 instead of two.","IronGate") end
  tab("Repairs","Crew",hp,"TimberMill")
 elseif p=="FireLine" then
  local target=S.target(d.raiders,2)
  local nextShot=d.offline and "Damaged" or d.fused and not s.auto and "Power off" or "Ready T"..math.max(s.turn,d.ready[1])
  advice(d.pair and (d.fused and "Prism" or "Twin sentries") or "Tower sites",d.pair and nextShot.." · "..(target and "Target #"..target.id or "No target")..". Nearest, then weakest." or "Range 2. Two shots of 3 each turn. Blocked targets are skipped.")
  if not d.pair then act("Battery","Build pair","4 stone","Two sentries. Up to 12 damage in two turns.","Vigil")
  elseif d.offline then tab("Repairs","Repair","Restore fire","TimberMill")
  elseif not d.fused then act("Fuse","Fuse towers","Needs power","10 damage every two turns. Frees the south site. Grid failure stops fire.","Prism")
  else act("Divide","Split towers","2 × 3 per turn","Reclaim both sites. Keep the current reload time.","Vigil") end
  tab("Devices","Traps","Before towers","SnarePad")
  tab("Bastion","East gate",hp,wall(d))
 elseif p=="Devices" then
  advice("East approach",d.live and "Armed traps trigger once. Rearm after the raid." or "Each pad costs 1 wood and triggers once in the approach lane.")
  local trigger={Cable="Stop lead ground troop",Bell="Alert on first crossing",Net="Halt a low sortie",Vane="Break formation"}
  for _,k in S.pads do
   local line=trigger[k]
   if d.pads[k] or d.live then
    add("Inspect"..k,S.names[k],d.pads[k] and "Armed" or d.spent[k] and "Spent" or "Empty",function() ui.notice=line ui:draw() end) icon("SnarePad")
   else act("Arm:"..k,S.names[k],d.spent[k] and "Rearm · 1 wood" or "1 wood",line..". Spent after one use.","SnarePad") end
  end
  tab("Bastion","East gate",hp,wall(d))
 elseif p=="Repairs" then
  local eta=d.job and S.jobs[d.job.kind][1].." · T"..d.job.due
  advice("Palace crew",eta or medical or ("Wood "..s.wood..((s.cargo.wood or 0)>0 and " + "..s.cargo.wood.." staged" or "").." · Stone "..s.stone..". Side path open."))
  local function work(k,sub,detail,key)
   act("Works:"..k,S.jobs[k][1],sub,detail,key)
  end
  if not d.job then
   if s.corps and s.corps.broken then work("Bay","2 wood","Side trail · 1 turn. Admit before checking expiry.","Infirmary") end
   if d.hp<d.max then work("Gate","10 wood","Use stored wood and staged cargo. Restore "..d.max.." HP next turn.",wall(d)) end
   if d.rubble then work("Rubble","+2 wood","Clear once. Two wood next turn.","GateGap") end
   if d.scree then work("Scree","+2 stone","Local scree · one turn. No imports needed.","Bore1") end
   if not d.trail then work("Trail","2 stone","Reopen the mine trail next turn. The bridge is separate.","Starbridge") end
   if d.offline then work("Battery","2 wood + 2 stone","Restore automatic fire after one turn.","Vigil") end
   work("Coppice","+2 wood · 2 turns","Renewable local timber. No road required.","TimberMill")
   work("Dig","+2 stone · 2 turns","Renewable stone. No mine or treasury required.","Bore1")
  end
  tab("Crossing","Iris bridge",s.route.open and "Open" or "Cut off","Starbridge")
  tab("Bastion","East gate",hp,wall(d))
 elseif p=="Sweep" then
  local u=s.route.region.scout
  advice("Dawn · "..u.moves.." moves","Probe from the Palace. A hidden snare stops a crossing. Each action costs 1 move.")
  for _,k in {"North","South"} do
   local state=d.lanes[k]
   if not state then act("SearchLane:"..k,"Scout "..k,"1 move","Check the adjacent lane without entering.","SunwardGuard")
   elseif state=="Snare" then act("Disable:"..k,"Disarm "..k,"1 move","Spend the device from the safe tile.","SnarePad") end
   if state~="Spent" and state~="Crossed" then act("EnterLane:"..k,"Cross "..k,state or "1 move","Attempt this lane. Unseen hazards can stop Dawn.","Lancer")
   else add("Lane"..k,k,state,function() ui:go("Patrol") end) icon("Waylight") end
  end
  tab("Patrol","Dawn","Scout movement","SunwardGuard")
 elseif p=="Chronicle" then
  local rows=S.replay(d,ui.awayLog)
  local n=math.clamp(ui.frame or #rows,1,math.max(1,#rows))
  local e=rows[n]
  advice((ui.awayLog and "Rainvale" or "Saffron").." · "..n.."/"..#rows,e and ("R"..e.round.." · "..e.phase.." · "..e.text) or "Choose a raid first.")
  local function seek(name,title,f)
   add(name,title,"Read only",function() f() ui:draw() end) icon("Mira")
  end
  seek("Earlier","Previous",function() ui.frame=math.max(n-1,1) end)
  seek("Later","Next",function() ui.frame=math.min(n+1,#rows) end)
  seek("ViewSide",ui.awayLog and "Defender" or "Attacker",function() ui.awayLog=not ui.awayLog ui.frame=nil end)
  tab("Bastion","Return",hp,wall(d))
 end
end
local v=Vector3.new
local chips={}
function D.burst(m,box,water)
 -- The three movable fragments live only for the 600 ms impact window.
 local flag=Instance.new("Folder") flag.Name="GateImpact" flag.Parent=m
 local pieces={}
 for j=1,3 do
  local o=table.remove(chips) or Instance.new("Part")
  o.Name="StoneChip" o.Material=Enum.Material.Slate o.Color=Color3.fromHex(water and "8ADAEA" or j==1 and "D59C58" or "ABB1A4")
  o.Size=v(.22,.17,.27) o.CanCollide=false o.CanTouch=false o.CanQuery=false o.Anchored=true o.Parent=flag
  pieces[j]=o
 end
 local origin=m:GetPivot()*CFrame.new(14,.23,0)
 local puff=Instance.new("Attachment") puff.Parent=pieces[1]
 local smoke=Instance.new("ParticleEmitter")
 smoke.Rate=0 smoke.Lifetime=NumberRange.new(.17,.28) smoke.Speed=NumberRange.new(1,3)
 smoke.Color=ColorSequence.new(Color3.fromHex(water and "B8F3FF" or "D6B38D")) smoke.SpreadAngle=Vector2.new(60,60)
 smoke.Texture="rbxasset://textures/particles/smoke_main.dds"
 smoke.Transparency=NumberSequence.new(.48,1) smoke.Size=NumberSequence.new(.4,1.32) smoke.Parent=puff
 local function pose(t)
  for j,o in pieces do
   local a=math.clamp((t-.09)/.31,0,1)
   o.CFrame=origin*CFrame.new(.25+a*(j*.51),1.1*(1-a)+3.8*a*(1-a),(j-2)*a*1.52)*CFrame.Angles(j*a,4*a,2*a)
   o.Transparency=t<.09 and 1 or math.clamp((t-.39)/.16,0,1)
  end
 end
 pose(0)
 task.spawn(function()
  local t=0 local emitted=false
  while t<.6 and flag.Parent do
   pose(t)
   if t>=.24 and not emitted then emitted=true smoke:Emit(6) end
   t+=game:GetService("RunService").Heartbeat:Wait()
  end
  if flag.Parent then
   puff:Destroy()
   for _,o in pieces do o.Parent=nil if #chips<3 then table.insert(chips,o) else o:Destroy() end end
   flag:Destroy()
  end
 end)
end
function D.draw(ui,put,box,mark)
 local s=ui.s local src=s.siege or S.new()
 local d=src local playback=ui.page=="Chronicle"
 local rival=playback and ui.awayLog
 if playback then
  local rows=S.replay(src,rival)
  local snap=rows[math.clamp(ui.frame or #rows,1,math.max(1,#rows))]
  if snap then d=table.clone(src) d.hp=snap.wall d.raiders=snap.men end
 end
 local gate=put(wall(d),v(14,.16,0),1,90)
 local light=Instance.new("Highlight") light.Adornee=gate light.FillTransparency=.9
 light.OutlineColor=Color3.fromHex(d.hp>0 and "59C8FF" or "FF6646") light.FillColor=light.OutlineColor light.Parent=gate
 for _,side in {-1,1} do
  put("WallSpan",v(14,.12,4*side),1,90)
  put("WallTurn",v(14,.12,8*side),1,side==1 and 0 or -90)
  if d.pair and (side<0 or not d.fused) then
   put(d.offline and "GateGap" or d.fused and "Prism" or "Vigil",v(11.7,.17,4*side),.9,90)
  elseif d.fused and s.corps and s.corps.ward>0 then put(s.corps.broken and "BayClosed" or A.beds(s.corps)>0 and "BayActive" or "Infirmary",v(11.68,.11,4),.67) end
 end
 for j=1,6 do box(v(14.5+j*.95,.135,0),.86,.12,1.62,j%2==0 and "AB9674" or "B69971") end
 if not rival and not playback then
  for j,k in S.pads do
   if d.pads[k] then put("SnarePad",v(16.75,.22,(j-2.5)*1.33),.42) end
  end
  local gateCrew,ward=S.garrison(s)
  for _,list in {gateCrew,ward} do for j,u in list do
   if j>4 then break end
   local pos=list==gateCrew and v(12,.36,(j-2.5)*.95) or d.fused and v(9.66+(j-1)*.98,.36,5.84) or v(6.4+(j-1)*.98,.36,6.22)
   put(A.roles[u.role][9],pos,.53,90)
  end end
  if not d.trail then put("GateGap",v(5.68,.21,4),.61) end
 end
 if d.live or playback then
  for idx,r in d.raiders do
   if r.hp>0 and (rival or r.dist<=2) then
    local pos=v(r.dist==0 and 11 or 13.7+r.dist*2.75,r.kind=="Jet" and 2.8 or .38,(idx-1)*2.1)
    local model=put(r.kind=="Ram" and "Ram" or A.roles[r.kind][9],pos,r.kind=="Ram" and .89 or .75,-90)
    if #d.raiders==1 and not playback and ui.page~="Confirm" then
     local badge=mark("RamHP","Ram "..r.hp,"ReviewWall",pos+v(1.32,3.55,1.62))
     badge.BackgroundColor3=Color3.fromHex("85382F")
    end
    local glow=Instance.new("Highlight") glow.Adornee=model glow.FillTransparency=.68
    glow.FillColor=Color3.fromHex("CF4334") glow.OutlineColor=Color3.fromHex("FF8764") glow.Parent=model
   end
  end
 end
 if ui.page~="Confirm" and not playback then
  local pin=mark("EastHP",d.hp==0 and "Breach" or "Gate "..d.hp.." HP",d.hp==0 and "Repairs" or "WallPlan",v(14,5.65,-.35))
  if d.hp==0 then pin.BackgroundColor3=Color3.fromHex("923532") end
  if d.pair then mark("Tower",d.offline and "Damaged" or d.fused and "Prism" or "Sentries","FireLine",v(11.7,4.75,-4.2)) end
  if s.corps and s.corps.ward>0 then mark("Bay",s.corps.broken and "Repair" or "Ward",s.corps.broken and "Repairs" or "Hospital",d.fused and v(11.68,3.55,4) or v(7.6,3.55,8.1)) end
 end
end
return D
