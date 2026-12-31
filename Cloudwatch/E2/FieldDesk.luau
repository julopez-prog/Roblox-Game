-- E4. Every confirmation previews the same op the server validates.
local A=require(script.Parent.FieldArmy)
local W=require(script.Parent.VillageWorld)
local D={views=A.views}
local function tag(u) return u.role.." #"..u.id end
local function status(u)
 if u.state=="active" then return u.hp.." HP · "..u.move.." MP" end
 if u.state=="booked" then return "Trained T"..u.due end
 if u.state=="waiting" then return "◆ Bed by T"..u.deadline end
 if u.state=="care" then return "Out T"..u.due end
 return ({reserve="In reserve",lost="Lost T"..(u.lostAt or u.fell or 0),ready="Deploy now"})[u.state]
end
function D.menu(ui,advice,nav,cmd,add,icon)
 local s,p=ui.s,ui.page
 local c=s.corps
 local function tab(id,title,sub,art) nav(id,title,sub) icon(art) end
 local function order(op,title,sub,desc,art) cmd(op,title,sub,desc) icon(art) end
 local function selectUnit(u)
  local id=tostring(u.id)
  add("Man"..id,tag(u),status(u),function() ui.soldier=id ui:go(u.state=="active" and "Company" or "Patient") end)
  icon(A.roles[u.role][9])
 end
 if not c then
  advice("Iris field army","Build a permanent base on the trade road. Field troops stay with your civilization between islands.")
  order("Muster","Build field base","3 gold","Add a 20-space outpost next for 2 gold.","Barracks")
  tab("Crossing","Iris route","Road & supplies","Starbridge")
  return
 end
 local n,b,m=A.spaces(c)
 local free=m-n-b
 local space=n.." active + "..b.." booked / "..m
 local used,beds,w=A.beds(c)
 local medical=used.."/"..beds.." beds · "..w.." waiting"
 local id=ui.soldier or ""
 local u=c.men[id]
 local roster=A.list(c)
 local f=c.foe
 local alert=A.warning(s)
 alert=alert and alert..". " or ""
 local ward=c.broken and "BayClosed" or used>0 and "BayActive" or "Infirmary"
 if p=="Command" then
  advice("Field army · "..free.." free",alert..space..". "..(f and f.sortie and "Clear road y=0 by T"..(f.sortie-1) or c.last))
  if c.post==0 then
   order("Post","Raise outpost","2 gold · 20 slots","Houses your field soldiers. The Palace has one medical bed.","Outpost")
  else tab("Enlist","Recruit","One turn","Barracks") end
  tab("Register","Roster",#roster.." records","Pavise")
  tab("Hospital","Hospital",medical,ward)
  tab("Fortify","Outpost",m.." spaces","Outpost")
  if f then tab("Forecast","Forecast",f.role.." · "..f.hp.." HP","FieldRifle")
  else order("Skirmish","Face patrol","Iris road","A rival advances on each End turn. Any soldier at zero HP risks permanent loss.","Harrier") end
  tab("Dispatches","Field log","Orders & losses","Mira")
 elseif p=="Fortify" then
  advice("Outpost · Lv. "..c.post,space..". Wounded soldiers free their spaces immediately.")
  if c.post<3 then order(c.post==0 and "Post" or "Enlarge","Expand to "..(20+c.post*10),c.post==0 and "2 gold" or "8 gold · 4 wood",alert.."Add field capacity.","Outpost") end
  tab("Register","Roster","Free space","Pavise")
  tab("Airpower","Air & rail","Grid weapons","Kestrel")
  tab("Hospital","Hospital",medical,ward)
 elseif p=="Airpower" then
  local q=c.charge
  advice("Air & rail",q and ("Rail → "..q.x..","..q.y..(s.auto and " · move by T"..(q.due-1) or " · power off")) or "A working grid powers the field, tower and rail.")
  if not c.air then order("Airstrip","Airfield","16 stone · 12 metal","Enables jet sorties while powered.","Kestrel") end
  if not c.tower then order("Tower","Air tower","4 stone · 2 metal","Enables interceptors while powered.","SignalTower") end
  if not q then order("AimRail","Mark line","8 damage","Requires assembled rail. The enemy can move before discharge.","RailBattery") end
  tab("Lines","Power grid",s.auto and "On" or "Off","Arc2")
  tab("Enlist","Recruit","Air crews","Kestrel")
 elseif p=="Enlist" then
  advice("Recruit · "..free.." free",space..". Select a class for its research, stats and cost.")
  for _,name in A.names do
   local r=A.roles[name]
   add("Class"..name,name,name=="Guard" and "Earn in battle" or r[7].." gold · "..r[6].." slot"..(r[6]==1 and "" or "s"),function() ui.class=name ui:go("Dossier") end)
   icon(r[9])
  end
 elseif p=="Dossier" then
  local name=ui.class or "Warrior" local r=A.roles[name]
  local _,why=W.preview(s,"Book:"..name)
  local price=r[7].." gold"..(r[10] and " + "..r[10].." metal" or "")
  advice(name.." · "..r[6].." slots",r[1].." HP · ATK "..r[2].." / DEF "..r[3].." · Move "..r[4].." · Range "..r[5]..". "..(why or "Ready T"..(s.turn+1).." · acts T"..(s.turn+2)))
  if name~="Guard" then order("Book:"..name,"Book "..name,price,"Reserve "..r[6].." of "..free.." free slots. Train one turn. Cancel before End turn for a full refund.",r[9]) end
  tab("Fortify","Outpost",free.." slots free","Outpost")
  if r[8]~="" then tab("Research",r[8],s.tech[r[8]] and "Studied" or "Research needed","Waylight") end
  if r[10] or name=="Interceptor" then tab("Airpower","Facilities",r[10] and "Airfield" or "Air tower","Kestrel") end
 elseif p=="Register" then
  advice("Field roster",space..". Select a soldier for orders, booking or care.")
  for _,v in roster do selectUnit(v) end
  tab("Enlist","Recruit",free.." slots free","Barracks")
  tab("Hospital","Hospital",medical,ward)
 elseif p=="Hospital" then
  advice("Hospital · "..used.."/"..beds,alert..(c.work and "Crew due T"..c.work.due or c.broken and "Ward closed. Current patients stay." or "Earliest deadline first. "..(c.medicine and "1 turn" or "2 turns").." in care."))
  if not c.work then
   if c.broken then
    order("MendWard","Repair bay","2 wood · 1 turn","Reopen before the rescue check on T"..(s.turn+1)..".",ward)
    if s.wood<2 then order("SalvageBay","Salvage","2 wood next turn","Keep a turn free for repairs.","TimberMill") end
   elseif c.ward<2 then order("Ward",c.ward==0 and "Build ward" or "Upgrade ward","4 gold · 2 wood","One crew for one turn. "..(c.ward==0 and 4 or 6).." beds including Palace.",ward) end
  end
  if not c.medicine then order("Medicine","Field Medicine","6 gold","Future wound chance 70%. New admissions take one turn.","Mira") end
  for _,v in A.urgent(c) do selectUnit(v) end
  tab("Register","All records","Including losses","Pavise")
 elseif p=="Patient" and u then
  local r=A.roles[u.role]
  advice(tag(u),status(u).." · "..u.xp.." XP · needs "..r[6].." slots · "..free.." free"..(free<r[6] and " · short "..(r[6]-free) or ""))
  if u.state=="ready" then
   for i,name in {"Road","South","North","East"} do
    local op="Deploy:"..id..":"..i local _,why=W.preview(s,op)
    order(op,name,why and "Blocked" or "Open","Deploy here. Move and attack next turn.",r[9])
   end
  elseif u.state=="booked" then order("WithdrawOrder:"..id,"Cancel booking","Full refund","Return the price and release all reserved spaces.",r[9])
  elseif u.state=="waiting" then order("Priority:"..id,u.priority and "Normal priority" or "Prioritize","Same deadline","Patients with earlier deadlines always come first.",ward)
  elseif u.state=="reserve" then order("Recall:"..id,"Book return",r[6].." spaces","Keep experience. Select an exit once booked.",r[9])
  elseif u.state=="lost" then advice(tag(u),"Permanent loss · T"..(u.lostAt or u.fell).." · "..u.xp.." XP. Service record retained.") end
  tab("Fortify","Inspect outpost",free.." free","Outpost")
  tab("Hospital","Hospital",medical,ward)
 elseif p=="Company" and u and u.state=="active" then
  local r=A.roles[u.role]
  advice(tag(u).." · "..u.hp.." HP",u.x..","..u.y.." · "..u.move.." MP · Range "..r[5].." · "..u.xp.." XP. "..(u.ready and "Ready" or "Acts next turn"))
  if r[4]>0 then
   tab("March","Move",u.band and "In formation" or "Patrol",r[9])
   order("SelectBand:"..id,u.band and "Detach" or "Group up","Formation","Toggle formation membership. Each member must have movement.", "Pavise")
  end
  if f then tab("Forecast","Forecast",f.role.." · "..f.hp.." HP","FieldRifle")
  else order("Skirmish","Face patrol","Iris road","Risk of permanent loss. Confirm to open the engagement.","Harrier") end
  order("Disband:"..id,"Stand down","Free "..r[6].." spaces","Return to reserve once the road is safe.","Outpost")
  tab("Register","Roster",free.." free","Pavise")
 elseif p=="March" and u and u.state=="active" then
  local mode=ui.inBand and "Band" or "Solo"
  advice(tag(u).." · "..u.move.." MP",ui.inBand and "Hold formation. All grouped soldiers must reach their endpoint." or "Send patrol. Moving alone detaches this unit.")
  for _,dir in {"West","North","South","East"} do
   local op="MarchUnit:"..id..":"..dir..":"..mode
   local msg=W.preview(s,op)
   order(op,dir,msg and "Preview move" or "Blocked",msg or "No route",A.roles[u.role][9])
  end
  add("BandMode",ui.inBand and "Send patrol" or "Hold formation","Switch mode",function() ui.inBand=not ui.inBand ui:draw() end) icon("Pavise")
 elseif p=="Forecast" and f then
  if not u or u.state~="active" then
   for _,v in roster do if v.state=="active" then u=v id=tostring(u.id) ui.soldier=id break end end
  end
  local pred,why=A.forecast(s,u)
  local brief=pred and ("Hit "..pred.out.." · reply "..pred.back.." · HP after "..pred.hp.." / "..pred.target.." · cover ×"..pred.cover) or why
  advice(u and tag(u).." vs "..f.role or "Rival on the road",brief..". "..medical)
  if u then
   local op=(u.role=="Jet" and "Sortie:" or "Fight:")..id
   order(op,u.role=="Jet" and "Fly sortie" or "Strike",pred and "View exchange" or "Unavailable",brief..". Zero HP risks permanent loss.",A.roles[u.role][9])
   if u.role=="Spotter" then order("Mark:"..id,"Mark target","+1 attack","Other troops hit harder this turn.","Falconer") end
   if A.roles[u.role][4]>0 then tab("March","Retreat","Preview move","Lancer") end
  end
  tab("Register","Switch soldier","Field roster","Pavise")
  tab("Hospital","Hospital",medical,ward)
 else
  advice("Dispatches",table.concat(c.history,"  /  ",1,math.min(2,#c.history)))
  for _,v in A.urgent(c) do if v.state~="reserve" then selectUnit(v) end end
  for i,msg in c.history do add("Entry"..i,"Report "..i,"Open",function() ui.report=msg ui:draw() end) end
  if ui.report then advice("Field report",ui.report) end
  tab("Command","Field army",space,"Pavise")
 end
end
return D
