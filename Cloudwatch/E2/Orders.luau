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
 for _,u in s.battle.army do if u.hp>0 and u.k~=1 then d=math.min(d,T.distance(s.battle,u.i,T.home(s.battle))) end end
 return d
end
function M.show(ui)
 ui.cue=nil
 local s,p=ui.s,ui.page
 local b=s.battle
 local wood=s.tech.Coppice and 5 or 4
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
   local win=b.result=="Victory"
   advice(win and (s.crowns==5 and "Crownfall secured" or "Victory") or "Keep lost",win and "The village keeps your supplies. See your campaign record." or "Retake the beacon early. Your village is safe.")
   cmd("Restart",win and s.era<5 and "Next island" or "Try again","Keep Saffron","Reset troops and keep. Carry all village supplies forward.")
   nav("Eras","Island route") nav("Record","Campaign record")
   if win and s.crowns==5 then
    cmd("Ascend","Ascend","Reset village","Resets supplies, plots, studies and troops. Keep your crest. Gain 1 starting gold per ascent, up to 5.")
   end
   nav("Log","Battle journal")
   return
  end
  local progress=s.progress or {}
  local queued=s.tasks.wood
  if queued then
   advice("Gathering queued","+"..queued.qty.." wood at turn end. Stored now  "..s.wood.."/"..B.limit(s,"wood")..".")
   ui.cue="End"
  elseif s.worker=="" and W.preview(s,"Hire") then
   advice("Hold the keep","I’m Mira. Hire a worker to supply Saffron.")
   cmd("Hire","Hire a lumberjack","4 gold","Leaves "..(s.gold-4).." gold. Your crew stays free.")
   ui.cue="Hire"
  elseif not progress.delivery and W.preview(s,"Gather") then
   advice("Supply the keep","Gather "..wood.." wood from the grove.")
   cmd("Gather","Gather wood","+"..wood.." at turn end","Two legs in one turn. "..(B.limit(s,"wood")-s.wood).." free slots. Excess stays with the worker.")
   ui.cue="Gather"
  elseif not progress.cart and W.preview(s,"Collect") then
   advice("Bring gold home","The pit holds "..s.pit.." gold. Send the crew before the next payout.")
   cmd("Collect","Collect pit gold","Free cart","+"..math.min(s.pit,s.tech.Dispatch and 8 or 4).." gold at turn end. Uses one crew.")
   ui.cue="Collect"
  elseif progress.cart and not progress.invested and not ui.passed and T.round(s)<=4 then
   advice("Choose an investment","Compare benefits or keep your supplies.")
   nav("Invest","Compare plans","Storage, mine or Drill") ui.cue="Invest"
  elseif #s.queues>0 then
   advice("Work in progress",s.queues[1].kind.." · "..s.queues[1].left.." turn left. Check the crossings.")
   ui.cue="End"
  elseif (s.worker=="" or (not progress.delivery and not W.preview(s,"Gather"))) and W.preview(s,"Salvage") then
   advice("Recover supplies","Salvage wood for free while the pit fills.")
   cmd("Salvage","Salvage wood","+2 at turn end") ui.cue="Salvage"
  else
   advice("Hold the keep",d<=4 and "Rivals in sight. Strike within range or shield the keep." or "Hold for 8 turns or defeat both rivals.")
   if W.preview(s,"Gather") then cmd("Gather","Gather wood","+"..wood.." at turn end","Two legs in one turn. Excess stays with your worker.") end
  end
  if s.era and not b.standard and T.round(s)>=3 then
   advice("Secure the beacon","Move onto +4 before round "..(s.era==2 and 5 or 6)..". Siege fire costs 5 HP each round.")
   ui.cue="Defense"
  end
  if (progress.invested or ui.passed) and ui.cue~="Defense" then ui.cue=nil end
  if d<=2 and not b.shield and W.preview(s,"Shield") then
   line="Rival near the keep. Shield for 2 wood or strike in range." ui.cue="Defense"
  end
  nav("Defense","Defense",b.shield and "Shielded" or b.hp.." HP")
  nav("More","More","Orders")
 end
 if p=="Record" then
  advice("Saffron  /  "..(s.ascents or 0).." ascents",s.crowns.." crowns · week "..(s.week or "—").." · "..(b.result=="Victory" and W.points(s).." points" or "Win to record a score"))
  add("Scores","Weekly scores","Top five",function() ui:scores() end)
  nav("Crests","Standards","Choose trim") nav("Eras","Island route") nav("Codex","Sky Codex")
 elseif p=="Scores" then
  local q=ui.rankings or {}
  advice("Week "..(q.week or "—"),(q.offline or q.pending) and "Score service unavailable." or "Rank by island, keep HP, then speed. Turn on ranked play before victory.")
  add("Ranked","Ranked play",ui.pref.ranked and "On" or "Off",function() ui.pref.ranked=not ui.pref.ranked ui:settings() ui:draw() end)
  for i,row in q.rows or {} do
   add("Rank"..i,"#"..i..(row.mine and "   You" or "   Keeper"),row.points.." pts",function() go("Record") end)
  end
  if not q.rows or #q.rows==0 then nav("Record","No scores yet","Your record") end
 elseif p=="Crests" then
  advice("Raise a standard","Choose a trim for your banner and units. Keep it through ascension.")
  for i,name in {"Sun gold","Seaglass","Orchid"} do
   cmd("Crest:"..i,name,i==s.crest and "Equipped" or i==3 and s.crowns<1 and (s.ascents or 0)==0 and "Win Fir Gate" or "Free","Raise "..name.." in Saffron.")
  end
 elseif p=="Codex" then
  local found=0
  for i,v in T.eras do
   local known=i<=s.crowns
   if known then found+=1 end
   add("Crown"..i,known and v[1] or "Unknown island",known and v[2] or "Win island "..i,function() go("Eras") end)
  end
  for _,name in {"Store","Workshop","Forge","Skyglass"} do
   local known=B.count(s,name)>0
   if known then found+=1 end
   add(name,known and B.plan[name][2] or "Undiscovered",known and "Built" or "Open plans",function() go("Build") end)
  end
  if s.found then found+=1 end
  nav("Mine","Mythos",s.found and "Discovered" or math.min(3,s.attempts).."/3 searches")
  advice("Sky Codex · "..found.."/10","Secure islands, complete buildings and search for Mythos.")
 elseif p=="Eras" then
  advice("Sky route · "..s.crowns.."/5",T.eras[s.era][3])
  for i,v in T.eras do
   add("Island"..i,i.." · "..v[1],i<=s.crowns and "Secured" or i==s.era and "Here" or "Locked",function()
    ui.detail=v[2].." · "..v[3].."  Unlocks "..T.allies[i].."." ui.destination="Lesson" go("Receipt")
   end)
  end
 elseif p=="Overview" then
  advice("World chart","64 × 64 · Choose known ground. Clouded cells remain hidden.")
  add("Return","Return to keep","Center",function() ui:focusCell(b.keep) end)
  for _,k in b.bridges do
   local c=b.cells[tostring(k)]
   if c then add("Bridge"..k,"Bridge "..k,c[4]==0 and "Visible" or "Last seen on "..c[4],function() ui:focusCell(k) end) end
  end
 elseif p=="Defense" then
  advice("Guard a crossing","Capture the beacon to stop siege fire. Move or strike once.")
  for i,u in b.army do
   if u.k==1 and u.hp>0 and not u.used then ui.cue=ui.cue or "Unit"..i add("Unit"..i,u.unit,u.hp.." HP · Ready",function() ui.actor=i go("Tactics") end) end
  end
  if not b.relief then
   cmd("Recruit","Call archers","4 gold","Ready now. Range "..(s.tech.Wind and 4 or 3)..".")
   for i=2,s.era or 1 do
    local unit=T.allies[i]
    cmd("Levy:"..i,unit,"4 gold",(T.health[i]+(s.tech.Mail and 3 or 0)).." HP · range "..(T.ranges[unit]+(s.tech.Wind and i==4 and 1 or 0))..". One reinforcement per defense.")
   end
  end
  if not b.shield then cmd("Shield","Shield keep","2 wood","Stops direct hits this turn. Beacon fire bypasses shields.") end
  nav("Stats","First contact","Rival reports")
  nav("Guide","Field manual","Rules and hints")
 elseif p=="Invest" then
  advice("Choose a plan","Inspect a price before committing any supplies.")
  add("Store","Storehouse","24 wood capacity",function() ui.kind="Store" ui.plot=B.free(s,"Store") ui.rot=0 go("Plot") end)
  cmd("Mine2","Mine II","+2 gold per turn","Increase pit output from 4 to 6 per turn.")
  cmd("Study:Drill","Drill","+2 damage",B.tech.Drill[5])
  add("Pass","Wait","Keep supplies",function() ui.passed=true ui:root("Lesson") end)
 elseif p=="More" then
  advice("Orders","Choose a site or inspect your work.")
  nav("Labor","Workers") nav("Eras","Island route") nav("Record","Campaign record") nav("Codex","Sky Codex") nav("Mine","Pit",s.pit.." gold") nav("Build","Construction") nav("Research","Tech tree")
  nav("Ledger","Stores") nav("Queue","Work queue") nav("Log","Journal") nav("Guide","Mira’s guide")
  nav("Invest","Compare plans") nav("Stats","First contact")
 elseif p=="Stats" then
  advice("First contact","Only visible forces are reported.")
  add("Self","Sunward",b and "Keep · "..b.hp.." HP" or "Palace "..s.hall,function() go("Village") end)
  if b then
   for i=2,3 do
    local u=b.army[i]
    add("Tribe"..i,u.hidden and "Unknown tribe" or T.names[u.k],u.hidden and "Beyond sight" or (u.rank or u.unit).." · "..u.hp.." HP",function() go("Log") end)
   end
  end
  nav("Ledger","Your stores") nav("Log","Journal")
 elseif p=="Access" then
  advice("Play settings",ui.pref.metrics and ui:timings() or "Local timings stay on this device. Hints can resume at any step.")
  for _,pair in {{"skip","Skip guide"},{"paused","Pause hints"},{"still","Reduce motion"},{"large","150% type"},{"contrast","High contrast"},{"simple","Fewer details"},{"quiet","Quiet mode"},{"captionsOff","Hide sound labels"},{"metrics","Local timings"}} do
   local k=pair[1]
   add(k,pair[2],ui.pref[k] and "On" or "Off",function() ui.pref[k]=not ui.pref[k] ui:settings() ui:draw() end)
  end
  if b then add("Replay","Replay hints","Current step",function() ui.pref.skip=false ui.pref.paused=false ui:settings() ui:root("Lesson") end) end
 elseif p=="Reconcile" then
  advice("Check this order","The receipt did not arrive. Check the same order or reload the saved state.")
  add("RetryOrder","Check order","Same request",function() ui:send(ui.pending.op,true) end)
  add("Reload","Reload","Last save",function() ui:load(ui.slot) end)
 elseif p=="Title" then
  advice("Tribes of Cloudmarch","Defend your sky keep. Grow the village that arms it.")
  nav("Lesson","Continue defense") nav("Village","Saffron") nav("Eras","Island route")
  nav("Sound","Sound","Music and effects")
  add("Classic","Legacy · Classic R4","Original campaign",function() ui.exit:Fire() end)
 elseif p=="Error" then
  advice("Save unavailable","No progress was replaced. Check your connection and reload the latest confirmed turn.")
  add("Retry","Retry","Reload",function() ui:load(ui.slot) end)
  add("Classic","Legacy · Classic R4","Session play",function() ui.exit:Fire() end)
 elseif p=="Lesson" then lesson()
 elseif p=="Tactics" then
  local u=b.army[ui.actor]
  advice(u.unit.."   /   "..u.hp.." HP","Tap a mint dot to move or a red target to strike. Range "..T.range(u)..", damage "..T.hit(s,u)..". One action per turn.")
  for _,e in b.army do
   if e.k~=1 and e.hp>0 and T.distance(b,u.i,e.i)<=T.range(u) then
    cmd("Act:"..ui.actor..":"..e.i,"Hit "..T.names[e.k],e.hp.." → "..math.max(0,e.hp-T.hit(s,u)).." HP","Strike before the rival can counter on its turn.")
   end
  end
  for _,i in T.moves(b,u.i) do
   local dir=({[64]="South",[-64]="North",[7]="South",[-7]="North",[1]="East",[-1]="West"})[i-u.i]
   if b.bridges and table.find(b.bridges,i) and not ui.cue then ui.cue="Act_"..ui.actor.."_"..i dir="Guard a crossing" end
   if i==T.beacon(b) and not b.standard then ui.cue="Act_"..ui.actor.."_"..i dir="Move to beacon" end
   cmd("Act:"..ui.actor..":"..i,dir,i==T.beacon(b) and not b.standard and (s.beaconPaid and "Secure" or "Beacon +4") or "Move",dir=="Move to beacon" and "Stop siege fire. First capture pays 4 gold per island." or dir=="Guard a crossing" and "Move onto the deck. Enemies must go around you." or "Move one tile toward the "..dir:lower()..".")
  end
 elseif p=="Guide" then
  advice(intro,"Take the +4 beacon before siege fire starts. Hold 8 rounds or defeat both rivals.")
  nav("Lesson","Battlefield","Keep "..b.hp.."/"..(b.maxHp or 14)) menu() nav("Log","Journal")
  nav("Access","Guide settings") cmd("Restart","New defense","Keep supplies","Restart this defense with your current supplies?")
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
  if b then nav("Lesson","Battlefield","Keep "..b.hp.."/"..(b.maxHp or 14)) else nav("Gate","East gate","Forecast") end
 elseif p=="Labor" then
  local _,mill,smelt=B.neighborOutput(s)
  advice("Palace workers","Each trade works independently. A crew can salvage 2 wood for free.")
  if s.worker=="" then cmd("Hire",nil,"4 gold","A local trip brings 4 wood.")
  else cmd("Gather",nil,"+"..wood.." wood","One turn from the grove.") end
  if s.stonekeeper then cmd("Quarry",nil,s.tech.Masonry and "+4 stone" or "+3 stone","One turn to the quarry.")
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
  advice("East mine   /   Lv. "..s.mine,s.pit.."/"..(rate*3).." at pit. +"..(rate+(s.tech.Vault and 1 or 0)).." each turn. "..(rate>(s.tech.Dispatch and 8 or 4) and "Payout exceeds cart capacity." or "Collect to spend."))
  cmd("Collect",nil,"Up to "..(s.tech.Dispatch and 8 or 4),"Haul existing gold before the next payout.")
  cmd("Search",nil,"2 gold",not s.found and s.attempts>=2 and "Two misses recorded. Complete this search for your first Mythos." or "One turn. 15% chance. "..(s.found and "First find claimed." or "First find by search 3.").." Completed "..s.attempts..".")
  nav("Seam","Diamond seam",s.gemBin.."/3 gems")
  nav("Ridge","Logiae ridge",s.ridge==0 and "Unsurveyed" or s.remaining.." left")
  if s.mine<4 then
   local k="Mine"..(s.mine+1)
   cmd(k,"Mine Lv. "..s.mine+1,B.words(B.prices[k]),"Produces "..(B.output[s.mine+1]+(s.tech.Vault and 1 or 0)).." gold from the turn after completion.")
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
  add("Place",problem and "Why blocked?" or "Build "..def[2],problem and "View reason" or "Reserve cost",function()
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
  if q.op=="Gather" then q.desc="Two legs · 1 turn · "..wood.." wood · "..(B.limit(s,"wood")-s.wood).." free slots." end
  advice(q.label,(cost~="" and cost.."  /  " or "")..(why or q.desc))
  if not why then ui.cue="Confirm" add("Confirm",({Hire="Hire for 4 gold",Gather="Confirm gathering",Collect="Send the cart",Mine2="Upgrade mine",["Study:Drill"]="Study Drill",Restart=q.label})[q.op] or q.label,cost,function() send(q.op) end)
  else
   nav(why:find("Crew") and "Queue" or why:find("Requires") and "Research" or "Ledger","Check needs","Review")
  end

 elseif p=="Menu" then
  advice("Cloudmarch","Save mode   /   "..ui.save.."    •    Revision "..s.revision)
  if b then nav("Lesson","Mira","Battlefield") nav("Guide","Field manual","How to play") else nav("Village","Village") end
  nav("Access","Settings","Guide and display") nav("Sound","Sound") nav("Log","Journal")
  nav("Record","Campaign record") nav("Eras","Island route") nav("Codex","Sky Codex") nav("Title","Main menu","Legacy and campaign")
  add("Reload","Reload","Last save",function() ui:load(ui.slot) end)
 elseif p=="Sound" then
  advice("Sound and music","Set your preferred mix.")
  for _,key in {"Music","SFX","Ambience"} do
   add(key,key,Audio.isOn(key) and "Playing" or "Off",function() Audio.toggle(key) ui.pref[({Music="musicOff",SFX="sfxOff",Ambience="ambientOff"})[key]]=not Audio.isOn(key) ui:settings() ui:draw() end)
  end
 else advice("Opening Saffron","Reading your last checkpoint…") end
 return head,line,items
end
return M
