local B=require(script.Parent.VillageBook)
local T=require(script.Parent.Reach)
local W=require(script.Parent.VillageWorld)
local Audio=require(script.Parent.CloudAudio)
local M={}
local intro="Lantern Reach"
local names={Hire="Lumberjack",Mason="Stonekeeper",Smith="Blacksmith",Gather="Gather wood",Quarry="Cut stone",Distant="High quarry",Saw="Mill timber",Smelt="Smelt ore",Collect="Collect gold",Salvage="Salvage wood",Search="Seek Mythos",Survey="Survey seam",Excavate="Excavate",Gems="Collect gems",Recruit="Call archers",Shield="Shield keep",Scout="Scout ridge",Stabilize="Stabilize vein",Extract="Extract Logiae",Rail="Rail assembly",ResumeWork="Finish frame",Scrap="Salvage frame",Auto="Switch power",Restart="New rehearsal"}
local function fmt(s,k) return (s[k] or 0).."/"..B.limit(s,k) end
local function summary(s) return s.gold.." gold at home, "..s.pit.." at pit. Wood "..fmt(s,"wood")..", stone "..fmt(s,"stone").."." end
local function nextThreat(s)
 local d=999
 for _,u in s.battle.army do if u.hp>0 and u.k~=1 then d=math.min(d,T.dist(u.i,T.keep)) end end
 return d
end
function M.show(ui)
 local s,p=ui.s,ui.page
 local b=s.battle
 local items={}
 local head,line="Saffron",""
 local function add(id,t,sub,fn)
  table.insert(items,{id=id,t=t,sub=sub,fn=fn})
 end
 local function go(page) ui:go(page) end
 local function nav(page,t,caption)
  add(page,t,caption or "",function() go(page) end)
 end
 local function cmd(op,label,caption,desc)
  add(op:gsub(":","_"),label or names[op] or op,caption or B.words(B.prices[op] or {}),function()
   ui.quote={op=op,label=label or names[op] or op,desc=desc or caption or "",cost=B.prices[op]}
   if op:sub(1,6)=="Study:" then ui.quote.cost=B.tech[op:sub(7)][3] end
   go("Confirm")
  end)
 end
 local function advice(title,detail) head=title line=detail end
 local function send(op) ui:send(op) end
 local function menu() nav("Village","Village",s.village) end
 local function lesson()
  local d=nextThreat(s)
  if b.result~="" then
   advice(b.result,b.result=="Victory" and "We held the pass! Your real village and supplies are untouched." or "Our keep fell. Call archers early and shield the gate before rivals arrive.")
   cmd("Restart","Play again","Fresh island","Replace only this practice run?")
   add("HomeSlot","Saffron","Main village",function() ui:load("Home") end)
   nav("Log","Battle journal")
   return
  end
  if s.worker=="" and s.turn<=2 and s.gold>=4 then
   advice("Hire your first worker","I’m Mira. Two tribes are marching here. Hire a lumberjack so we can stock the keep.")
   cmd("Hire",nil,"4 gold","Your lumberjack will work while the Palace crew hauls supplies.")
  elseif s.worker~="" and not s.tasks.wood and s.wood<6 and s.turn<=2 then
   advice("Gather at the grove","Send the lumberjack for 4 wood. Supplies arrive when you end the turn.")
   cmd("Gather",nil,"+4 wood","A one-turn round trip from the grove.")
  elseif s.turn==1 then
   advice("Bring it home","Press End turn. Your worker will unload, the pit will fill and the rivals will move.")
  elseif s.turn==2 and #s.queues==0 and s.pit>0 then
   advice("Collect the first payout","Gold at the pit cannot pay for work. Ask the Palace crew to bring home four.")
   cmd("Collect",nil,"+4 gold","Deliver the previous payout before new production.")
  elseif s.turn==2 then
   advice("Watch the pass","End your turn to deliver the gold. You can move the warrior once each turn.")
  elseif s.turn==3 and s.gold>=6 and s.study=="" and not s.tech.Drill then
   advice("Train for the raid","Study Drill for 6 gold. Your attacks will deal 5 damage from next turn.")
   cmd("Study:Drill","Drill","6 gold",B.tech.Drill[5])
  elseif d<=4 then
   advice("Defend the keep","Pick a gold unit, then a nearby rival. Dots mark moves. Hold through turn 8 or defeat both attackers.")
  else
   advice("Take the beacon","Move onto the central banner for 4 gold. Protect the keep through turn 8. Rivals strike after your turn.")
  end
  local ready=false
  for i,u in b.army do
   if u.k==1 and u.hp>0 and not u.used then
    ready=true
    add("Unit"..i,u.unit,u.hp.." HP",function() ui.actor=i go("Tactics") end)
   end
  end
  if not ready and b.army[1].used and s.turn>=3 then advice("Pass the watch","Your units have acted. End the turn to let the rivals advance. The keep has "..b.hp.." HP.") end
  if not b.relief then cmd("Recruit",nil,"4 gold","Add a ranged unit to the keep. Archers strike up to three tiles.") end
  if not b.shield then cmd("Shield",nil,"2 wood","Block attacks on the keep for one enemy turn.") end
  menu() nav("Log","Battle journal") nav("Guide","Field manual")
 end
 if p=="Title" then
  advice("Tribes of Cloudmarch",s.revision>0 and ("Saffron  /  Turn "..s.turn.."    "..(#s.queues>0 and s.queues[1].kind.." in progress" or summary(s))) or "Learn with Captain Mira in a separate island campaign, or build your own settlement.")
  add("Training","Guided island","Captain Mira",function() ui:load("Reach") end)
  add("Main",s.revision>0 and "Resume" or "Start village","Saffron",function() ui:root("Village") end)
  nav("Sound","Sound","Music and effects")
  add("Classic","Classic R4","Original campaign",function() ui.exit:Fire() end)
 elseif p=="Error" then
  advice("Save unavailable","No progress was replaced. Check your connection and reload the latest confirmed turn.")
  add("Retry","Retry","Reload",function() ui:load(ui.slot) end)
  add("Classic","Classic R4","Session play",function() ui.exit:Fire() end)
 elseif p=="Lesson" then lesson()
 elseif p=="Tactics" then
  local u=b.army[ui.actor]
  advice(u.unit.."   /   "..u.hp.." HP","Tap a mint dot to move or a red target to strike. Range "..T.range(u)..", damage "..T.hit(s)..". One action per turn.")
  for _,e in b.army do
   if e.k~=1 and e.hp>0 and T.dist(u.i,e.i)<=T.range(u) then
    cmd("Act:"..ui.actor..":"..e.i,"Hit "..T.names[e.k],e.hp.." → "..math.max(0,e.hp-T.hit(s)).." HP","Strike before the rival can counter on its turn.")
   end
  end
  for _,i in T.moves(b,u.i) do
   local dir=({[7]="South",[-7]="North",[1]="East",[-1]="West"})[i-u.i]
   cmd("Act:"..ui.actor..":"..i,dir,i==18 and "Beacon" or "Move","Move one tile toward the "..dir:lower()..".")
  end
 elseif p=="Guide" then
  advice(intro,"Move one tile or attack once per unit. Rivals strike adjacent soldiers for 2 or the keep for 4. Hold 8 turns or eliminate both.")
  nav("Lesson","Battlefield","Keep "..b.hp.."/14") menu() nav("Log","Journal")
  cmd("Restart","Restart","Practice only","Replace this practice island? Saffron stays safe.")
 elseif p=="Village" then
  local active=s.study~="" and ("Study in progress  /  "..s.study) or #s.queues>0 and ("Working  /  "..s.queues[1].kind) or "Choose a site or issue an order."
  advice(s.village,summary(s).." "..active)
  nav("Labor","Workers",s.worker=="" and "Hire a worker" or "Gather and forge")
  nav("Mine","Mines",s.pit.." gold at pit")
  nav("Build","Construction","Plots and upgrades")
  nav("Research","Research",s.study~="" and s.study or "Browse studies")
  nav("Ledger","Stores","Stock and cargo")
  nav("Queue","Work queue",#s.queues.." booked")
  nav("Log","Journal","Receipts")
  if b then nav("Lesson","Battlefield","Keep "..b.hp.."/14") else nav("Gate","East gate","Forecast") end
 elseif p=="Labor" then
  local _,mill,smelt=B.neighborOutput(s)
  advice("Palace workers","Each trade works independently. A crew can salvage 2 wood for free.")
  if s.worker=="" then cmd("Hire",nil,"4 gold","A local trip brings 4 wood.")
  else cmd("Gather",nil,"+4 wood","One turn from the grove.") end
  if s.stonekeeper then cmd("Quarry",nil,"+3 stone","One turn to the quarry.")
  else cmd("Mason",nil,"4 gold","Hire a quarry specialist. Local trips bring 3 stone.") end
  if s.smith then cmd("Smelt",nil,"Up to "..smelt.." metal","Convert ore in pairs, one metal per ore.")
  else cmd("Smith",nil,"6 gold","Needs a forge and 2 ore. Ore mines run at turn end.") end
  cmd("Salvage",nil,"Crew • free","Recover two wood in one turn.")
  cmd("Saw",nil,"+"..mill.." wood","A sawmill gains one wood per adjacent hut, up to three.")
  cmd("Distant",nil,s.tech.Riding and "7 stone / 2 turns" or "7 stone / 3 turns","Five outbound steps. Riding shortens this trip.")
  cmd("Auto",s.auto and "Power off" or "Power on","Automation","Idle jobs only. Automated mill, lift and forge stop at capacity.")
  nav("Queue","Work queue")
 elseif p=="Mine" then
  local rate=B.output[s.mine]
  advice("East mine   /   Lv. "..s.mine,s.pit.."/"..(rate*3).." at pit. +"..rate.." each turn. "..(rate>(s.tech.Dispatch and 8 or 4) and "Payout exceeds cart capacity." or "Collect to spend."))
  cmd("Collect",nil,"Up to "..(s.tech.Dispatch and 8 or 4),"Haul existing gold before the next payout.")
  cmd("Search",nil,"2 gold",not s.found and s.attempts>=2 and "Two misses recorded. Complete this search for your first Mythos." or "One turn. 15% chance. "..(s.found and "First find claimed." or "First find by search 3.").." Completed "..s.attempts..".")
  nav("Seam","Diamond seam",s.gemBin.."/3 gems")
  nav("Ridge","Logiae ridge",s.ridge==0 and "Unsurveyed" or s.remaining.." left")
  if s.mine<4 then
   local k="Mine"..(s.mine+1)
   cmd(k,"Mine Lv. "..s.mine+1,B.words(B.prices[k]),"Produces "..B.output[s.mine+1].." gold from the turn after completion.")
  end
  nav("Queue","Work queue")
 elseif p=="Seam" then
  advice("Diamond seam","Stock "..s.diamonds.."  /  Pit "..s.gemBin.."/3. Produces one diamond per turn after excavation.")
  if s.seam==0 then cmd("Survey",nil,"One turn","Find a workable seam.")
  elseif s.seam==1 then cmd("Excavate",nil,"6 stone","Open the seam for production.")
  else cmd("Gems",nil,"Haul "..s.gemBin,"Deliver the current bin before production.") end
  nav("Build","Observatory","3 gems, 4 stone") nav("Research","Research","Banking and Bond")
 elseif p=="Ridge" then
  advice("Logiae ridge",s.ridge==0 and "Scout with Prospecting to reveal a rare vein." or s.remaining.." deposits left. "..s.logiae.."/2 secured. "..(s.rail and "Prototype ready." or "Extract over two turns."))
  if s.ridge==0 then cmd("Scout",nil,"Prospecting","Scout the ridge for one turn.")
  elseif s.ridge==1 then cmd("Stabilize",nil,"6 stone, 2 metal","Secure the vein.")
  else cmd("Extract",nil,"Two turns","Deliver a sealed Logiae unit to the storehouse.") end
  cmd("Rail",nil,"2 Logiae, 8 metal","Prototype requires Power, Palace 3, forge and workshop.")
  nav("Research","Research")
 elseif p=="Build" then
  advice("Construction","Palace "..s.hall.."   /   "..#s.queues.." of "..(s.hall>1 and 2 or 1).." crews busy. Inspect or rotate a plan before reserving supplies.")
  for _,def in B.buildings do
   add(def[1],def[2],B.words(def[3]),function() ui.kind=def[1] ui.plot=B.free(s,ui.kind) ui.rot=0 go("Plot") end)
  end
  if s.hall<4 then
   local k="Hall"..(s.hall+1)
   cmd(k,"Palace "..(s.hall+1),B.words(B.prices[k]),({"Opens five more plots and a second queue.","Specialized workshop access.","Eligible for the future ally quest."})[s.hall])
  end
  nav("Queue","Work queue")
 elseif p=="Plot" then
  local def=B.plan[ui.kind]
  local op="Build:"..ui.kind..":"..ui.plot..":"..ui.rot
  local _,problem=W.preview(s,op)
  local dirs={"South","East","North","West"}
  local preview=def[4]
  if not problem then
   local nextPlan=table.clone(s) nextPlan.plots=table.clone(s.plots)
   table.insert(nextPlan.plots,{kind=ui.kind,slot=ui.plot,rot=ui.rot})
   local food,mill,batch=B.neighborOutput(nextPlan)
   if ui.kind=="Mill" or ui.kind=="Hut" and B.count(s,"Mill")>0 then preview="Mill output "..mill.." wood per trip."
   elseif ui.kind=="Farm" or ui.kind=="Windmill" then preview="Total food "..food.." per turn."
   elseif ui.kind=="Forge" or ui.kind=="Ore" and B.count(s,"Forge")>0 then preview="Forge can process "..batch.." ore." end
  end
  advice(def[2].."   /   "..ui.plot,dirs[ui.rot+1].." door. "..(problem and problem.."." or preview).." Cost "..B.words(def[3])..".")
  add("Place",problem and "Why blocked?" or "Confirm",problem and "View reason" or "Reserve cost",function()
   if problem then ui.notice=problem ui:draw() else send(op) end
  end)
  add("Rotate","Rotate","90 degrees",function() ui.rot=(ui.rot+1)%4 ui:draw() end)
  add("Next","Next plot","Or tap the map",function() ui.plot=ui.plot%20+1 ui:draw() end)
  add("Free","Find open","Road access",function() ui.plot=B.free(s,ui.kind) ui.rot=0 ui:draw() end)
 elseif p=="Research" then
  advice("Research",s.study~="" and s.study.." completes at turn end." or s.gold.." gold, "..s.diamonds.." diamonds, "..s.mythos.." Mythos. Each discovery takes one turn.")
  for _,d in B.studies do
   cmd("Study:"..d[1],d[2],s.tech[d[1]] and "Known" or B.words(d[3]),d[5])
  end
 elseif p=="Queue" then
  local tasks={}
  for _,k in {"wood","stone","metal"} do
   local t=s.tasks[k] if t then table.insert(tasks,k.." x"..t.qty.." in "..t.left) end
  end
  advice("Work queue",#tasks>0 and table.concat(tasks,", ").." turn(s)." or "Unspent materials return when you cancel. Finished stages remain on site.")
  for i,j in s.queues do
   cmd("Cancel:"..i,"Cancel "..j.kind,j.left.." turn(s)","Refund "..(next(j.cost) and B.words(j.cost) or "none")..". This frees the crew.")
  end
  if s.frame>0 then cmd("ResumeWork",nil,"4 wood, 2 stone","Finish the second stage.") cmd("Scrap",nil,"Recover half","Dismantle the remaining frame.") end
  nav("Ledger","Stores") nav("Build","Construction")
 elseif p=="Ledger" then
  local food=B.neighborOutput(s)
  advice("Storage","Population "..s.population.."  /  Food "..s.food.."/4. "..food.." grown, "..s.population.." eaten."..(s.shortage>0 and " Short "..s.shortage.." food." or ""))
  local costs=W.reserved(s)
  for _,k in B.resources do
   local cap=B.limit(s,k)
   add("Stock"..k,k:sub(1,1):upper()..k:sub(2).."  "..s[k]..(cap<1e6 and "/"..cap or ""),(costs[k] or 0).." held • "..(s.cargo[k] or 0).." moving",function() go(({gold="Mine",diamonds="Seam",mythos="Mine",logiae="Ridge",ore="Build"})[k] or "Labor") end)
  end
 elseif p=="Gate" then
  local sky=B.count(s,"Skyglass")>0
  advice("Eastern pass",s.tracks and "Tracks detected. "..(sky and "Observatory active." or "The pass remains open.") or "The pass is clear.")
  nav("Stand","Stand","Preview") nav("Retreat","Retreat","Preview")
  nav("Sky","Era outlook",sky and "Early warning" or "Standard")
 elseif p=="Sky" then
  local left=10-(s.turn-1)%10
  advice("Era outlook",left<=(B.count(s,"Skyglass")>0 and 2 or 1) and "A new era approaches in "..left.." turn(s)." or "No change within forecast range.")
  nav("Gate","East gate")
 elseif p=="Stand" or p=="Retreat" then
  advice(p.."   /   Preview",p=="Stand" and "Estimated 7/10 HP. Return fire possible. One free bed." or "10/10 HP. No return fire. Pass exposed.")
  nav("Gate","East gate")
 elseif p=="Report" then
  local t=s.turn-1 local notes={}
  for _,r in s.log do if r.turn==t then table.insert(notes,r.text) end end
  local report=table.concat(notes,"  /  ")
  local cut=utf8.offset(report,112)
  advice("Turn "..t.." complete",#notes==0 and summary(s) or cut and report:sub(1,cut-1).."…" or report)
  menu() nav("Log","Journal","All receipts") nav("Queue","Work queue") nav("Mine","Mine",s.pit.." at pit")
 elseif p=="Log" then
  advice("Journal","Newest orders first. Inspecting a location never repeats an order.")
  for i,r in s.log do
   local destination=({Mine="Mine",Collect="Mine",Search="Mine",Ridge="Ridge",Seam="Seam",Battle="Lesson",Study="Research",Grove="Labor",Gate="Gate",District="Build",Build="Build"})[r.site] or "Village"
   add("Log"..i,"T"..r.turn.."   "..r.site,r.text,function() ui.detail=r.text ui.destination=destination go("Receipt") end)
  end
  if #s.log==0 then menu() end
 elseif p=="Receipt" then
  advice("Receipt",ui.detail)
  nav(ui.destination,"Show location")
 elseif p=="Confirm" then
  local q=ui.quote
  local _,why=W.preview(s,q.op)
  local cost=q.cost and B.words(q.cost) or ""
  advice(q.label,(cost~="" and cost.."  /  " or "")..(why or q.desc))
  if not why then add("Confirm","Confirm",cost,function() send(q.op) end)
  else
   nav(why:find("Crew") and "Queue" or why:find("Requires") and "Research" or "Ledger","Check needs","Review")
  end
  add("Cancel","Cancel","No charge",function() ui:back() end)
 elseif p=="Menu" then
  advice("Cloudmarch","Save mode   /   "..ui.save.."    •    Revision "..s.revision)
  if b then nav("Lesson","Mira","Battlefield") nav("Guide","Field manual","How to play") else nav("Village","Village") end
  nav("Sound","Sound") nav("Log","Journal")
  add("Title","Main menu","Switch worlds",function() ui:load("Home",true) end)
  add("Reload","Reload","Last save",function() ui:load(ui.slot) end)
 elseif p=="Sound" then
  advice("Sound and music","Choose which layers play in this session.")
  for _,key in {"Music","SFX","Ambience"} do
   add(key,key,Audio.isOn(key) and "Playing" or "Off",function() Audio.toggle(key) ui:draw() end)
  end
 else advice("Opening Saffron","Reading your last checkpoint…") end
 return head,line,items
end
return M
