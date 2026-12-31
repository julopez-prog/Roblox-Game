local B=require(script.Parent.VillageBook)
local T=require(script.Parent.Reach)
local W=require(script.Parent.VillageWorld)
local Audio=require(script.Parent.CloudAudio)
local Region=require(script.Parent.Marchlands)
local Chart=require(script.Parent.MarchChart)
local Field=require(script.Parent.FieldDesk)
local S=require(script.Parent.Siege)
local Bastion=require(script.Parent.Bastion)
local M={}
local intro="Lantern Reach"
local names={Hire="Lumberjack",Mason="Stonekeeper",Smith="Blacksmith",Gather="Gather wood",Quarry="Cut stone",Distant="High quarry",Saw="Mill timber",Smelt="Smelt ore",Collect="Collect gold",Salvage="Salvage wood",Search="Seek Mythos",Survey="Survey seam",Excavate="Excavate",Diamonds="Collect diamonds",Recruit="Call archers",Shield="Shield keep",Scout="Scout ridge",Stabilize="Stabilize vein",Extract="Extract Logiae",Rail="Rail assembly",ResumeWork="Finish frame",Scrap="Salvage frame",Auto="Switch power",Restart="New rehearsal"}
local function fmt(s,k) return (s[k] or 0).."/"..B.limit(s,k) end
local function summary(s) return s.gold.." gold at home, "..s.pit.." at pit. Wood "..fmt(s,"wood")..", stone "..fmt(s,"stone").."." end
local function nextThreat(s)
 local d=999
 for _,u in s.battle.army do if u.hp>0 and u.k~=1 then d=math.min(d,T.distance(s.battle,u.i,T.home(s.battle))) end end
 return d
end
-- Rebuild a single legal objective from the last server acknowledgement.
-- Opening a card changes the instruction, never the objective or the save.
function M.goal(s)
 local b=s.battle
 if not b or not b.field or (s.era~=1 and s.era~=2) then return end
 local round=T.round(s)
 local function goal(n,op,kind,tile,tip,detail,actor)
  return {n=n,op=op,kind=kind,tile=tile,tip=tip,detail=detail,actor=actor}
 end
 if b.result~="" then
  return goal(18,"Restart","result",nil,b.result=="Defeat" and "Rebuild the defense and try this island again."
   or s.era==1 and "Island 1 secured. Start Island 2 to train an archer."
   or "Both islands secured! Continue to Island 3 for free play.")
 end
 local function legal(op) return W.preview(s,op)~=nil end
 local function claim(j,n)
  local q=W.offer(s,j)
  local tile=T.site(b,j)
  if q and tile and not T.at(b,tile) and not T.worker(b,tile) then
   return goal(n,q.op,"claim",tile,j==1 and "Tap the gold cart to collect "..q.amount.." gold." or "Tap the farm to collect "..q.amount.." food for healing.")
  end
 end
 local function troop(i,target,beacon)
  local u=b.army[i]
  local op="Act:"..i..":"..target
  local foe=T.at(b,target)
  return goal(beacon and 1 or 15,op,"troop",u.i,
   "Select your "..u.unit..(beacon and " to secure the beacon." or " to attack."),
   beacon and (s.beaconPaid and "Move onto the beacon to block siege fire." or "Move onto the beacon for 4 gold.")
   or "Strike "..(foe.rank or T.names[foe.k]).." for "..T.hit(s,u).." damage.",i)
 end
 if not b.standard then
  for i,u in b.army do
   if u.k==1 and u.hp>0 and not u.used and not T.at(b,b.flag) and legal("Act:"..i..":"..b.flag) then
    return troop(i,b.flag,true)
   end
  end
 end
 local progress=s.progress or {}
 local timber=T.lots(b)[7]
 local depot=T.site(b,3)
 local worker=b.field.crew["3"]
 if s.era==1 and b.standard and not progress.delivery and not progress.cart then
  if s.study=="Forestry" then return goal(5,"End","end",nil,"End turn to finish Forestry.") end
  if not s.tech.Forestry and T.land(s,timber)=="Timber" and not T.at(b,timber) and legal("Study:Forestry") then
   return goal(3,"Study:Forestry","study",timber,"Tap Timber to open research.","Choose Forestry to unlock woodcutters.")
  end
  if s.tech.Forestry and not depot and T.land(s,timber)=="Timber" and not T.at(b,timber) and s.gold>=T.price(3)+2 then
   local pad=T.pads(s,3,timber)[1]
   if pad then
    local op="Place:3:"..pad..":"..timber
    if legal(op) then return goal(6,op,"place",timber,"Tap Timber to plan woodcutters.","Build beside the timber for 2 gold.") end
   end
  end
  if depot and T.available(b,3) and not worker and not T.at(b,depot) and legal("HireJob:3") then
   return goal(8,"HireJob:3","hire",depot,"Select Woodcutters to hire a worker.","Hire a lumberjack for 2 gold.")
  end
  if worker and not worker.worked and T.available(b,3) and not T.at(b,worker.i) then
   local op="Harvest:"..worker.i
   if legal(op) then return goal(9,op,"work",worker.i,"Select your lumberjack.","Cut wood. Working costs no movement.") end
   for _,id in T.steps(s,3) do
    if T.land(s,id)=="Timber" and legal("Walk:3:"..id) and s.wood<B.limit(s,"wood") then
     return goal(9,"Walk:3:"..id,"work",worker.i,"Select your lumberjack.","Move onto Timber before cutting.")
    end
   end
  end
 end
 local gold=claim(1,10)
 if gold and (not progress.cart or s.gold<7) then return gold end
 local farm=claim(6,11)
 if farm and round==2 then return farm end
 if s.era==2 and b.standard then
  local base=T.site(b,10)
  if not base and s.gold>=3 then
   local pad=T.pads(s,10)[1]
   local op=pad and "Place:10:"..pad..":0"
   if op and legal(op) then return goal(12,op,"base",b.keep,"Tap the Palace to organize your defense.") end
  elseif base and not T.at(b,base) and #b.army==3 and s.gold>=4 and legal("Train:1:Gold") then
   return goal(13,"Train:1:Gold","train",base,"Select your military base to train an archer.")
  end
 end
 -- A damaged, ready ally can heal and still attack. Never spend diamonds.
 for i,u in b.army do
  if u.k==1 and u.hp>0 and not u.used and u.maxHp and u.hp<=u.maxHp-2 then
   if s.food<2 and farm then return farm end
   if legal("Ration:"..i) then
    return goal(14,"Ration:"..i,"heal",u.i,"Select your wounded "..u.unit..".","Heal for 2 food. You can still strike.",i)
   end
  end
 end
 local best,priority
 for i,u in b.army do
  if u.k==1 and u.hp>0 and not u.used then
   for _,enemy in b.army do
    if enemy.k~=1 and enemy.hp>0 and T.canHit(b,u,enemy.i) and legal("Act:"..i..":"..enemy.i) then
     local score=T.distance(b,enemy.i,b.keep)*10+enemy.hp
     if not priority or score<priority then priority=score best=troop(i,enemy.i,false) end
    end
   end
  end
 end
 if best then return best end
 if not b.shield and nextThreat(s)<=2 and legal("Shield") then
  return goal(16,"Shield","shield",b.keep,"Tap the Palace. A rival is close enough to raid.")
 end
 return goal(17,"End","end",nil,round>=8 and "End turn to resolve the final defense."
  or b.shield and "Shield raised. End turn to block the raid."
  or b.kills>=2 and "Both rivals are down. End turn to secure the island."
  or nextThreat(s)>2 and "No rivals in range. End turn to let them approach."
   or "End turn to ready your troops for the next strike.")
end

function M.timeline(ui)
 if ui.pref.skip or ui.pref.paused then return end
 local g=M.goal(ui.s)
 if not g then return end
 local p,kind=ui.page,g.kind
 local function instruction(id,msg,tile,n)
  local cues={
   claim=g.n==10 and "Tap to collect gold" or "Tap to collect food",
   troop="Select your "..(g.actor and ui.s.battle.army[g.actor].unit or "troop"),
   study="Tap the marked timber",place="Select timber for woodcutters",hire="Tap the woodcutters",
   base="Select your palace",train="Select your military base",shield="Tap the palace",work="Select your lumberjack",
   heal="Select the wounded troop",result=ui.s.battle.result=="Defeat" and "Retry this island" or "Continue to the next island",
   ["end"]=g.n==5 and "End turn to finish Forestry" or "End turn to refresh troops",
  }
  local actions={Back="Return to the marked step",Resume="Resume the guided lesson",Confirm="Confirm your order",
   Defense="Open the defense panel",Base="Choose military base",Shield="Raise the palace shield",
   Train="Open troop training",Troop1="Choose the archer"}
  local commands={study="Choose Forestry research",place="Build the woodcutters here",hire="Hire a lumberjack",
   base="Build the military base",train="Train your first archer",heal="Heal with two food",
   work=g.op:match("^Walk") and "Move onto the timber" or "Cut wood here",
   troop=g.n==1 and "Move onto the beacon" or "Strike the marked rival"}
  local short=actions[id] or (p=="Lesson" and cues[kind]) or commands[kind]
  return {n=n or g.n,id=id,msg=short or msg,op=g.op,tile=tile,kind=kind,
   target=tile and "Pin"..tile or id}
 end
 local key=g.op:gsub(":","_")
 if p=="Menu" then return instruction("Back","Back returns to Mira. Pause the guide for other options.") end
 if p=="Tasks" then return instruction("Resume","Resume the marked step or pause for free play.") end
 if p=="Confirm" then
  if ui.quote and ui.quote.op==g.op then return instruction("Confirm","Confirm "..ui.quote.label.." to continue.") end
  return instruction("Back","Go back to the marked action.")
 end
 if p=="Lesson" then
  if kind=="result" then return instruction("Restart",g.tip) end
  if kind=="end" then return instruction("End",g.tip) end
  return instruction(nil,g.tip,g.tile)
 end
 if p=="Research" and kind=="study" then return instruction(key,g.detail,nil,4) end
 if p=="SitePlan" and (kind=="place" or kind=="base") then
  return instruction(key,g.detail or "Build the base here for 3 gold.",nil,kind=="place" and 7 or 12)
 end
 if p=="Inspect" then
  if kind=="hire" then return instruction(key,g.detail) end
  if kind=="base" or kind=="shield" then return instruction("Defense","Open Defense at the Palace.") end
  if kind=="train" then return instruction("Train","Open troop training.") end
 end
 if p=="Defense" then
  if kind=="base" then return instruction("Base","Choose Build base to place it.") end
  if kind=="shield" then return instruction("Shield","Spend 2 wood to block this raid.") end
 end
 if kind=="train" then
  if p=="Train" then return instruction("Troop1","Choose the Archer. It needs one slot.") end
  if p=="Troop" then return instruction(key,"Train for 4 gold. The Archer can act now.") end
 end
 if p=="Crew" and kind=="work" then return instruction(key,g.detail) end
 if p=="Tactics" and kind=="heal" then return instruction(key,g.detail) end
 if p=="Tactics" and kind=="troop" and ui.actor==g.actor then
  return instruction(key,g.detail,tonumber(g.op:match(":(%d+)$")),g.n==1 and 2 or g.n)
 end
 return instruction("Back","Return to the battlefield for Mira’s next step.")
end
function M.show(ui)
 ui.cue=nil ui.blocked=nil
 local s,p=ui.s,ui.page
 local b=s.battle
 local wood=B.load(s)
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
   if W.instant(s,op) and W.preview(s,op) then ui:send(op) return end
   ui.quote={op=op,label=label or names[op] or op,desc=desc or caption or "",cost=B.prices[op]}
   if op:sub(1,6)=="Raise:" then ui.quote.cost=B.price(s,tonumber(op:sub(7))) end
   if op:sub(1,6)=="Study:" then ui.quote.cost=B.tech[op:sub(7)][3] end
   go("Confirm")
  end)
 end
 local function advice(title,detail) head=title line=detail end
 local function send(op) ui:send(op) end
 local function menu() nav("More","Orders",s.village) end
 local f=b and b.field
 ui.mapCue=nil ui.padList=nil
 local function icon(model) items[#items].icon=model end
 local function research(key)
  ui.studyFocus=key go("Research")
 end
 local function inspect(i)
  ui.focusId=i ui.pinSite=true go("Inspect")
 end
 local function plan(j,focus)
  ui.job=j ui.deposit=focus ui.pad=nil go("SitePlan")
 end
 local function openJob(j,target)
  local job=T.jobs[j] local id=T.site(b,j)
  if not s.tech[job[1]] then research(job[1])
  elseif not id then plan(j,target)
  elseif f.crew[tostring(j)] and T.available(b,j) then ui.job=j ui.deposit=target go("Crew")
  else inspect(id) end
 end
 local function crew(j)
  local job=T.jobs[j] local w=f.crew[tostring(j)]
  local kind=T.land(s,w.i)
  local op="Harvest:"..w.i
  local msg,why=W.preview(s,op)
  advice(job[3],(w.used and "Moved" or "Move up to 2 steps").."  ·  "..(w.worked and "Worked" or "Free work").."\n"..(msg or (kind==job[2] and why or "Tap a mint tile toward "..job[2]:lower()..".")))
  if msg then cmd(op,({[2]="Extract diamonds",[3]="Cut wood",[5]="Excavate",[9]="Hunt",[14]="Pan gold"})[j],j==9 and "2 gold" or "Free",msg) icon(T.tools[j]) ui.cue=items[#items].id end
  for _,i in T.steps(s,j) do
   if T.land(s,i)==job[2] then
    local x,y=(i-1)%64-(w.i-1)%64,math.ceil(i/64)-math.ceil(w.i/64)
    local dir=(x==0 and "" or x>0 and "E"..x or "W"..-x)..(y==0 and "" or y>0 and " S"..y or " N"..-y)
    cmd("Walk:"..j..":"..i,"Move "..dir,job[2],"Free move to "..job[2]:lower()..".")
    icon(T.tools[j])
    if not msg and (not ui.cue or ui.deposit==i) then ui.cue=items[#items].id ui.mapCue=i end
   end
  end
  if w.used and not msg then ui.cue="End" end
  add("Workplace","Worksite",T.facilities[j],function() inspect(T.site(b,j)) end) icon(T.tools[j])
 end
 local function improve(j)
  local tech,level,price=T.improvement(b,j)
  if not tech then return end
  local effect=({[4]="+1 gold per turn",[6]="+2 food per turn",[9]="+1 food per hunt",[14]="+1 gold per harvest",[10]=level==1 and "Pikeman, Rider and Warden" or "Falconer and Seraph"})[j] or "+1 troop space"
  if level>=3 then add("MaxLevel","Upgrade","Max · Level 3",function() ui.notice="Maximum level reached" end)
  elseif not s.tech[tech] then add("Unlock","Upgrade · Lv. "..(level+1),"Research "..B.tech[tech][2],function() research(tech) end)
  else cmd("Improve:"..j,"Upgrade · Lv. "..(level+1),price.." gold",effect.." · "..price.." gold") end
  icon(T.tools[j])
 end
 local function site(j)
  local w=f.crew[tostring(j)] local job=T.jobs[j]
  advice(T.facilities[j],w and job[3].." · "..(w.used and "Moved" or "Ready to move") or "Hire a "..job[3]:lower().." to collect "..job[5]:lower()..".")
  if w then
   add("Crew","Worker",job[3],function() openJob(j) end) icon("Mira")
   local offer=W.offer(s,j)
   if offer then cmd(offer.op,offer.label,"+"..offer.amount,offer.desc) icon(T.tools[j]) end
   if j==2 then nav("Seam","Seam","Survey & upgrade") end
  else
   cmd("HireJob:"..j,"Hire","2 gold",job[3].." · 2 gold. Ready immediately.") icon("Mira") ui.cue=items[#items].id
  end
  if j==2 or j==3 or j==5 then
   add("Trade","Upgrade",B.tier(s,j)==3 and "Max · Level 3" or "Level "..B.tier(s,j),function() ui.trade=j go("Trade") end) icon(T.tools[j])
  else improve(j) end
 end
 local function roster()
  local n,cap=T.capacity(b)
  advice("Garrison · "..n.."/"..cap,"Friendly post within 1 tile, including diagonals, grants +4 HP at turn end and +3 damage in sight.")
  for i,u in b.army do
   if u.k==1 and u.hp>0 then
    add("Unit"..i,u.unit,u.hp.." HP · "..(T.support(b,u) and "Buffed" or u.used and "Acted" or "Ready"),function()
     ui.actor=i if u.used then ui.focusId=u.i ui.pinSite=false go("Inspect") else go("Tactics") end
    end)
    icon(T.models[table.find(T.allies,u.unit) or 6])
   end
  end
  if T.available(b,10) then nav("Train","Train","Instant") end
 end
 local function defense()
  local n,cap=T.capacity(b)
  if s.route then nav("Command","Field army","Iris front") icon("Pavise") end
  advice("Defense · "..n.."/"..cap.." slots",T.available(b,10) and "Inspect a troop to train. Outposts add 2 spaces." or "Build a military base before training.")
  if not T.site(b,10) then add("Base","Build base","3 gold",function() plan(10) end) icon("Barracks") ui.cue="Base"
  elseif T.available(b,10) then nav("Train","Train troops","Instant") ui.cue="Train" end
  add("Roster","Army",n.."/"..cap.." slots used",function() go("Roster") end) icon("SunwardGuard")
  for j=11,13 do
   if not T.site(b,j) then add("Post","Outpost","2 gold · +2",function() plan(j) end) icon("Outpost") break end
  end
  add("Walls","Walls","Pick a grid edge",function() ui.edge=b.keep go("Walls") end) icon("Palisade")
  if not b.shield then cmd("Shield","Shield","2 wood","Block raids and direct hits this turn.") icon("Warden") end
  for j,name in T.facilities do
   if T.site(b,j) and not T.available(b,j) then cmd("Reclaim:"..j,"Restore",name,"Clear the site, then restore it for free.") icon(T.tools[j]) end
  end
 end
 local function lesson()
  local d=nextThreat(s)
  if b.result~="" then
   local win=b.result=="Victory"
   advice(win and (s.crowns==5 and "Crownfall secured" or "Victory") or "Keep lost",win and "The village keeps your supplies. See your campaign record." or "Retake the beacon early. Your village is safe.")
   if s.corps then
    local A=require(script.Parent.FieldArmy)
    local busy,cap,waiting=A.beds(s.corps)
    line=A.warning(s) or busy.."/"..cap.." in care · "..waiting.." waiting. Rescue clocks carry over."
    nav("Hospital","Hospital","Check deadlines") icon("Infirmary")
   end
   if s.siege then
    nav("Repairs","Repairs",s.siege.hp==0 and "Gate breached" or "Palace crew") icon("GateGap")
    if s.siege.wave>0 then nav("Chronicle","Siege report",s.siege.outcome) icon("Vigil") end
   end
   cmd("Restart",win and s.era<5 and "Next island" or "Try again","Keep "..s.village,"Reset troops and keep. Carry all village supplies forward.")
   if win then nav("Postcard","Victory card","Save a view") end
   nav("Eras","Island route") nav("Record","Campaign record")
   if win and s.crowns==5 then
    cmd("Ascend","Ascend","Reset village","Reset the village and troops. Keep name, crest and discoveries. Gain 1 starting gold and 10% pit yield per ascent, up to 5.")
   end
   nav("Log","Battle journal")
   return
  end
  if f then
   line=not b.standard and "Claim the beacon for +4 gold." or T.danger(s) and "Rivals nearby. Move a troop or shield the Palace." or "Guard the Palace through turn 8."
   return
  end
  local progress=s.progress or {}
  local queued=s.tasks.wood
  if queued then
   advice("Gathering queued","+"..queued.qty.." wood at turn end. Stored now  "..s.wood.."/"..B.limit(s,"wood")..".")
   ui.cue="End"
  elseif s.worker=="" and W.preview(s,"Hire") then
   advice("Hold the keep","I’m Mira. Hire a worker to supply "..s.village..".")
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
   advice("Secure the beacon","Claim the beacon. From round "..(s.era==2 and 5 or 6)..", siege fire costs 5 HP each turn.")
   ui.cue="Defense"
  end
  if (progress.invested or ui.passed) and ui.cue~="Defense" then ui.cue=nil end
  if d<=2 and not b.shield and W.preview(s,"Shield") then
   line="Rival near the keep. Shield for 2 wood or strike in range." ui.cue="Defense"
  end
  nav("Defense","Defense",b.shield and "Shielded" or b.hp.." HP")
  nav("More","Orders","")
 end
 if p=="Record" then
  advice(s.village.."  /  "..(s.ascents or 0).." ascents",s.crowns..(s.crowns==1 and " crown" or " crowns").." · week "..(s.week or "—").." · "..(b.result=="Victory" and W.points(s).." points" or "Win to record a score"))
  add("Scores","Weekly scores","Top five",function() ui:scores() end)
  nav("Crests","Standards","Choose trim") nav("Names","Island name",s.village) nav("Eras","Island route")
 elseif p=="Names" then
  advice("Island charter","Choose a name. No changes to supplies or progress.")
  for i,name in B.islands do cmd("Name:"..i,name,s.village==name and "Current" or "Free","Adopt the name "..name..".") end
 elseif p=="Postcard" then
  advice(s.village.."   /   "..T.eras[s.era][1],"Seed "..(b.victorySeed or "—").." · "..W.points(s).." pts · "..b.hp.." HP · "..(T.round(s)-1).." rounds")
  add("SaveCard","Save postcard","Capture",function() ui:postcard() end)
  add("ShareCard","Share postcard","Preview",function() ui:postcard(true) end)
  nav("Record","Campaign record")
 elseif p=="Works" then
  advice("Production yards",B.sky[s.era or 1]..". Inspect a site to compare output.")
  for i,name in B.trade do
   add("Trade"..i,name,"Level "..B.tier(s,i),function() ui.trade=i go("Trade") end)
  end
  nav("Mine","East mine") nav("Labor","Workers")
 elseif p=="Trade" then
  local i=ui.trade local t=B.tier(s,i)
  advice(B.trade[i].."   /   Lv. "..t,t==3 and "Masterwork in service" or B.yields[i]..". Inspect the price before you commit.")
  if t<3 then
   local op=i==1 and "Mine"..(t+1) or "Raise:"..i
   local price=i==1 and B.prices[op] or B.price(s,i)
   cmd(op,"Upgrade to "..(t+1),B.words(price),B.yields[i])
  end
  nav((i==2 and "Seam" or i==1 and "Mine" or "Labor"),"Production") nav("Ledger","Stores")
 elseif p=="Scores" then
  local q=ui.rankings or {}
  advice("Week "..(q.week or "—"),(q.offline or q.pending) and "Score service unavailable." or "Top five · "..math.min(50000,q.total or 0).."/50000. Rank by ascent, island, HP and speed.")
  add("Ranked","Ranked play",ui.pref.ranked and "On" or "Off",function() ui.pref.ranked=not ui.pref.ranked ui:settings() ui:draw() end)
  for i,row in q.rows or {} do
   add("Rank"..i,"#"..i..(row.mine and "   You" or "   Keeper"),"A"..math.floor(row.points/100000).." · "..row.points.." pts",function() go("Record") end)
  end
  if not q.rows or #q.rows==0 then nav("Record","No scores yet","Your record") end
 elseif p=="Crests" then
  advice("Raise a standard","Choose a trim for your banner and units. Keep it through ascension.")
  for i,name in {"Sun gold","Seaglass","Orchid"} do
   cmd("Crest:"..i,name,i==s.crest and "Equipped" or i==3 and s.crowns<1 and (s.ascents or 0)==0 and "Win Fir Gate" or "Free","Raise "..name.." in "..s.village..".")
  end
 elseif p=="Codex" then
  local found,seen=B.discoveries(s)
  local function entry(i,name,where,hint,lore)
   local known=seen[i]
   add("Entry"..i,known and name or "Uncharted",known and "Read" or hint,function()
    if known then ui.detail=name.." · "..lore ui.destination="Codex" go("Receipt") else go(where) end
   end)
  end
  for i,v in T.eras do entry(i,v[1],"Eras","Secure island "..i,v[3]) end
  for i,v in T.eras do entry(i+5,v[2],"Eras","Face rival "..i,v[2].." guards "..v[1]..". "..v[3]) end
  for i,name in {"Store","Workshop","Forge","Skyglass"} do
   entry(10+i,B.plan[name][2],"Build","Open plans",B.plan[name][4])
  end
  entry(15,"Mythos","Mine",math.min(3,s.attempts).."/3 searches","The gold dust took on a violet sheen. The prospectors call it starlight.")
  entry(16,"Rail relic","Ridge","Study the ridge","Two Logiae power the ridge line. The original brass rail went into the village archive.")
  advice("Sky Codex · "..found.."/16","Each four finds add a stripe to your flag. Ascension keeps your collection.")
 elseif p=="Eras" then
  advice("Sky route · "..s.crowns.."/5",T.eras[s.era][3])
  for i,v in T.eras do
   add("Island"..i,i.." · "..v[1],i<=s.crowns and "Secured" or i==s.era and "Here" or "Locked",function()
    ui.detail=v[2].." · "..v[3] ui.destination="Lesson" go("Receipt")
   end)
  end
 elseif p=="Overview" then
  advice("World chart","64 × 64 · Choose known ground. Clouded cells remain hidden.")
  add("Return","Return to keep","Focus keep",function() ui:focusCell(b.keep) end)
  for _,k in b.bridges do
   local c=b.cells[tostring(k)]
   if c then add("Bridge"..k,"Bridge "..k,c[4]==0 and "Visible" or "Last seen on "..c[4],function() ui:focusCell(k) end) end
  end
 elseif p=="SitePlan" then
  local j=ui.job local choices=T.pads(s,j,ui.deposit)
  ui.padList=choices
  if not ui.pad or not table.find(choices,ui.pad) then ui.pad=choices[1] end
  advice(T.facilities[j],ui.pad and "Gold marks your choice. Tap a mint foundation to move it." or "No vacant land. Free a foundation.")
  if ui.pad then
   cmd("Place:"..j..":"..ui.pad..":"..(ui.deposit or 0),"Build here",T.price(j).." gold",T.facilities[j].." · "..T.price(j).." gold")
   icon(T.tools[j]) ui.cue=items[#items].id
   add("NextPad","Next plot",table.find(choices,ui.pad).." / "..#choices,function() ui.pad=choices[table.find(choices,ui.pad)%#choices+1] ui:draw() end)
  end
 elseif p=="Crew" then crew(ui.job)
 elseif p=="Roster" then roster()
 elseif p=="Train" then
  local n,cap=T.capacity(b)
  advice("Train · "..n.."/"..cap.." used","Each troop needs 1 slot. "..math.max(0,cap-n).." free. Tap for stats and deployment.")
  for _,i in {6,1,2,7,3,4,5} do
   local ok=T.level(b,10)>=T.baseTier[i]
   add("Troop"..i,T.allies[i],ok and (s.gold<4 and "1 slot · 1 diamond" or "1 slot · 4 gold") or "Base Lv. "..T.baseTier[i],function() ui.tier=i go("Troop") end)
   icon(T.models[i]) items[#items].locked=not ok
  end
 elseif p=="Troop" then
  local i=ui.tier local unit=T.allies[i] local hp=T.health[i]+(s.tech.Mail and 3 or 0)
  local a={unit=unit,wind=s.tech.Wind and (i==1 or i==4)}
  local currency=s.gold<4 and "Diamonds" or "Gold"
  local op="Train:"..i..":"..currency
  local why,reason,j=T.training(s,i)
  local n,cap=T.capacity(b)
  local stat="ATK "..T.hit(s,a).." · Range "..T.range(a).." · 1 slot · "..math.max(0,cap-n).."/"..cap.." free"
  advice(unit.." · "..hp.." HP",stat.."\n"..(why or "Deploys beside your base immediately."))
  if not why then cmd(op,"Train "..unit,currency=="Gold" and "4 gold" or "1 diamond",unit.." · 1 slot. "..(n+1).."/"..cap.." used after training.") icon(T.models[i])
  elseif reason=="Upgrade" then improve(10)
  elseif reason=="Post" and not T.site(b,j) then
   add("Post","Build outpost","2 gold · +2 slots",function() plan(j) end) icon("Outpost")
  elseif reason=="Exit" then
   add("FindBase","Locate base","Clear an exit",function() ui:focusCell(T.site(b,10)) end) icon("Barracks")
   nav("Roster","Move a troop","View garrison")
  elseif reason=="Funds" then nav("Tasks","Find gold","Available tasks")
  elseif reason=="Roster" then nav("Roster","Army roster",n.." slots used")
  else nav("Defense",reason=="Post" and "Restore post" or "Military base","Open defense") end
 elseif p=="Walls" then
  local id=ui.edge
  advice("Walls · grid edges","Tap a tile, then pick its edge. Walls block movement and sight. Upgrade to level 3.")
  for d,offset in {-64,1,64,-1} do
   local to=id+offset
   local wall=T.wall(b,id,to)
   local level=wall and wall.level or 0
   local op="Wall:"..id..":"..to local _,why=W.preview(s,op)
   local side=({"North","East","South","West"})[d]
   cmd(op,side..(wall and " · L"..level or ""),why and (level==3 and "Max · "..wall.hp.." HP" or "Unavailable") or (wall and "Upgrade " or "Build ")..(level+2).."g",side.." · "..(level+2).." gold for "..((level+1)*4).." HP.")
   icon("Palisade")
  end
 elseif p=="Defense" and f then defense()
 elseif p=="Defense" then
  advice("Guard a crossing",b.standard and "Beacon secured. Move or strike once per unit." or "Capture the beacon to stop siege fire. Move or strike once.")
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
  if not b.shield then cmd("Shield","Shield village","2 wood","Blocks direct hits and raids this turn. Beacon fire bypasses shields.") end
  for j,name in T.facilities do
   local hp,_,state=T.status(b,j)
   if state~="Owned" then
    cmd("Reclaim:"..j,(hp==0 and "Rebuild " or "Retake ")..name,state.." · "..hp.."/6 HP","Move onto the site or clear adjacent rivals, then restore for free.")
   end
  end
  nav("Stats","First contact","Rival reports")
  nav("Guide","Field manual","Rules and hints")
 elseif p=="Invest" then
  advice("Choose a plan","Inspect a price before committing any supplies.")
  add("Store","Storehouse","24 wood capacity",function() ui.kind="Store" ui.plot=B.free(s,"Store") ui.rot=0 go("Plot") end)
  cmd("Mine2","Mine II",B.harvest(s,2).." gold per turn","Mine II produces "..B.harvest(s,2).." gold per turn.")
  cmd("Study:Drill","Drill","+2 damage",B.tech.Drill[5])
  add("Pass","Wait","Keep supplies",function() ui.passed=true ui:root("Lesson") end)
 elseif p=="Automation" and f then
  advice("Automatic actions",s.era<=2 and "Starts on Island 3 after guided actions." or "One study at a time. Keep 4 gold for troops.")
  add("AssistCollect","Auto-collect",s.gatherOff and "Off" or "On",function() send("AssistCollect") end) icon("Granary")
  add("AssistStudy","Auto-research",s.studyOff and "Off" or "On",function() send("AssistStudy") end) icon("Waylight")
 elseif p=="Tasks" and f then
  -- Every proposed order is checked against the same snapshot as Confirm.
  -- A task is a shortcut, never another queue of paid commands.
  local step=M.timeline(ui)
  if step then
   advice("Mira · Island "..s.era,step.msg)
   add("Resume","Resume lesson","Go to target",function() ui:root("Lesson") end) icon("Mira")
   add("Pause","Pause guide","Free play",function() ui.pref.paused=true ui:settings() ui:root("Tasks") end)
  else
   -- Emit groups in priority order. Preview with the same checks as Confirm.
   for _,j in {10,6,4,9,11,12,13,14} do
    local tech,level,price=T.improvement(b,j)
    if level<3 and T.available(b,j) and s.tech[tech] and s.gold>=price then
     cmd("Improve:"..j,"Upgrade "..T.facilities[j],price.." gold","Level "..(level+1).." · "..price.." gold") icon(T.tools[j])
    end
   end
   for _,j in {1,2,3,5} do
    local tier=j==1 and s.mine or B.tier(s,j)
    if T.available(b,j) and tier<(j==1 and 4 or 3) then
     local op=j==1 and "Mine"..(tier+1) or "Raise:"..j
     local price=B.prices[op] or B.price(s,j)
     if not B.short(s,price) and W.preview(s,op) then
      cmd(op,"Upgrade "..B.trade[j],B.words(price),B.yields[j]) icon(T.tools[j])
     end
    end
   end
   if s.hall<4 then
    local op="Hall"..(s.hall+1)
    if W.preview(s,op) then cmd(op,"Upgrade Palace",B.words(B.prices[op]),"Palace level "..(s.hall+1)) icon("Aureole") end
   end
   for _,j in {3,5,2,9,14,10,11,12,13} do
    local job=T.jobs[j]
    if (not job or s.tech[job[1]]) and not T.site(b,j) and s.gold>=T.price(j) then
     local pad=T.pads(s,j)[1]
     if pad and W.preview(s,"Place:"..j..":"..pad..":0") then
      add("Plan"..j,T.facilities[j],"Build · "..T.price(j).." gold",function() plan(j) end) icon(T.tools[j])
      if j>=11 then break end
     end
    end
   end
   for _,def in B.buildings do
    local key=def[1]
    if not B.short(s,def[3]) then
     local slot=B.free(s,key)
     if slot and W.preview(s,"Build:"..key..":"..slot..":0") then
      add("Plot"..key,"Build "..def[2],B.words(def[3]),function() ui.kind=key ui.plot=slot ui.rot=0 go("Plot") end)
      icon(({Store="Granary",Farm="Croft",Mill="Timber1",Ore="Alpine",Forge="Arc1",Workshop="Arc1",Hut="Lodge"})[key] or "Market")
     end
    end
   end
   if s.study=="" then
    local function suggest(def,pic)
     local key=def[1]
     if not s.tech[key] and (def[4]=="" or s.tech[def[4]]) and not B.short(s,def[3]) and W.preview(s,"Study:"..key) then
      add("Study"..key,def[2],"Research · "..B.words(def[3]),function() research(key) end) icon(pic)
     end
    end
    local trades={}
    for _,j in {3,5,2,9,14} do
     local key=T.jobs[j][1] trades[key]=true suggest(B.tech[key],T.tools[j])
    end
    for _,def in B.studies do if not trades[def[1]] then suggest(def,"Waylight") end end
   end
   for _,i in {6,1,2,7,3,4,5} do
    if not T.training(s,i) then
     add("Train"..i,"Train "..T.allies[i],s.gold<4 and "1 slot · 1 diamond" or "1 slot · 4 gold",function() ui.tier=i go("Troop") end)
     icon(T.models[i])
    end
   end
   for _,j in {1,6,3,5,2,9,14} do
    local q=W.offer(s,j)
    if q then
     cmd(q.op,q.label,"+"..q.amount..(q.turns>0 and " at turn end" or j==9 and " · 2 gold" or " now"),q.desc)
     icon(T.tools[j])
    end
   end
   for i,u in b.army do
    if u.k==1 and u.hp>0 and not u.used then
     local move=not b.standard and table.find(T.moves(b,u.i),T.beacon(b))
     local hasTarget=false
     for _,e in b.army do if e.hp>0 and e.k~=1 and T.canHit(b,u,e.i) then hasTarget=true break end end
     if move or hasTarget or #T.moves(b,u.i)>0 then
      add("Ready"..i,u.unit,hasTarget and "Strike in range" or move and "Take beacon" or "Move",function() ui.actor=i go("Tactics") end)
      icon(T.models[table.find(T.allies,u.unit) or 6])
     end
    end
   end
   if not b.shield and T.danger(s) and W.preview(s,"Shield") then cmd("Shield","Protect Palace","2 wood","Block raids this turn.") icon("Warden") end
   for _,j in {3,5,2,9,14} do
    local job=T.jobs[j]
    local w=f.crew[tostring(j)]
    if w and not w.used and not W.offer(s,j) and #T.steps(s,j)>0 then
     add("Walk"..j,job[3],"Move worker",function() openJob(j) end) icon("Mira")
    elseif W.preview(s,"HireJob:"..j) then
     cmd("HireJob:"..j,"Hire "..job[3],"2 gold","Hire near "..T.facilities[j]..".") icon("Mira")
    end
   end
   local ready=#items
   local busy=#s.queues+(s.study~="" and 1 or 0)
   for _ in s.tasks do busy+=1 end
   ui.readyCount=ready
   advice("Tasks · "..ready.." ready",ready>0 and "Tap a card to act" or "End turn for new orders")
   if busy>0 then
    nav("Queue","Work queue",busy.." in progress")
   end
   if ui.pref.paused or ui.pref.skip then
    if M.goal(s) then
     add("Resume","Resume Mira","Continue lesson",function()
      ui.pref.skip=false ui.pref.paused=false ui:settings() ui:root("Lesson")
     end) icon("Mira")
     table.insert(items,1,table.remove(items))
    else nav("Guidance","Mira","Guide settings") end
   end
  end
 elseif p=="More" or p=="Village" then
  advice("Orders","Unlock a trade, build its site, then hire a worker.")
  add("Research","Research",s.study~="" and s.study or "Tech tree",function() research(not s.tech.Forestry and "Forestry" or nil) end)
  icon("Waylight") ui.cue="Research"
  nav("Defense","Defense","Army & walls")
  if s.route then
   nav("Bastion","East gate",s.siege and s.siege.live and "Under siege" or "Sieges & repairs") icon("BastionGate")
   nav("Command","Field army","Base & care") icon("Pavise")
  end
  nav("Supplies","Resources","Workers & stores")
  nav("Develop","Develop","Build & research")
  if b then nav("Record","Campaign","Islands & scores") else nav("Gate","East gate","Forecast") end
  if s.era then nav("Crossing","Trade routes",s.route and (s.route.open and "Iris" or "Bridge down") or "Connect Iris") icon("Starbridge")
  else nav("Reports","Intel","Reports & guide") end
 elseif s.route and S.views[p] then
  Bastion.menu(ui,advice,nav,cmd,add,icon)
 elseif s.route and Field.views[p] then
  Field.menu(ui,advice,nav,cmd,add,icon)
 elseif s.route and Region.views[p] then
  Chart.menu(ui,advice,nav,cmd,add,icon)
 elseif p=="Crossing" then
  local r=s.route
  if not r then
   advice("Iris crossing","Build a Storehouse for 24 wood capacity, then connect the village across the river.")
   if s.store then cmd("CharterIris","Connect Iris","Open road","Iris keeps 6 wood for repairs and grows 1 per turn up to 12.")
   else
    add("Expand","Storehouse","4 gold · 6 wood",function() ui.kind="Store" ui.plot=B.free(s,"Store") ui.rot=0 go("Plot") end)
    nav("Queue","Work queue")
   end
  end
  nav("Ledger","Stores","Home stock")
  nav("Reports","Intel","Reports & guide")
 elseif p=="Supplies" then
  advice("Resources","Choose a crew or check deliveries.")
  nav("Labor","Workers","Wood & stone") nav("Mine","Mines","Gold & diamonds")
  nav("Ledger","Stores","Inventory") nav("Queue","Work queue",#s.queues.." booked")
 elseif p=="Develop" then
  advice("Develop","Choose what to improve.")
  nav("Reports","Intel","Reports & guide")
  nav("Build","Construction","Plots & palace") nav("Works","Production","Upgrade sites")
  nav("Research","Tech tree",s.study~="" and s.study or "Research") nav("Invest","Compare plans","Costs & benefits")
 elseif p=="Reports" then
  advice("Intel","Check standings, discoveries and battle reports.")
  nav("Stats","First contact") nav("Codex","Sky Codex") nav("Log","Journal") nav("Guide","Field manual")
 elseif p=="Stats" then
  advice("First contact","Only visible forces are reported.")
  add("Self","Sunward",b and "Keep · "..b.hp.." HP" or "Palace "..s.hall,function() go("More") end)
  if b then
   for i=2,3 do
    local u=b.army[i]
    add("Tribe"..i,u.hidden and "Unknown tribe" or T.names[u.k],u.hidden and "Beyond sight" or (u.rank or u.unit).." · "..u.hp.." HP",function() go("Log") end)
   end
  end
  nav("Ledger","Your stores") nav("Log","Journal")
 elseif p=="Access" then
  advice("Settings","Choose a category.")
  nav("Display","Display","Size & motion") nav("Guidance","Guidance","Tutorial hints")
  nav("Listening","Audio cues","Quiet & captions") nav("Privacy","Data","Privacy & timing")
 elseif p=="Display" or p=="Guidance" or p=="Listening" or p=="Privacy" then
  local groups={
   Display={{"still","Reduce motion"},{"large","150% type"},{"contrast","High contrast"},{"simple","Fewer details"}},
   Guidance={{"skip","Skip guide"},{"paused","Pause hints"}},
   Listening={{"quiet","Quiet mode"},{"captionsOff","Hide sound labels"}},
   Privacy={{"metrics","Local timings"},{"analytics","Share milestones"}},
  }
  advice(p=="Listening" and "Audio cues" or p,p=="Privacy" and (ui.pref.metrics and ui:timings() or "Optional sharing sends five gameplay steps to Roblox analytics.") or "Tap a setting to change it.")
  for _,pair in groups[p] do
   local k=pair[1]
   add(k,pair[2],ui.pref[k] and "On" or "Off",function() ui.pref[k]=not ui.pref[k] ui:settings() ui:draw() end)
  end
  if b and p=="Guidance" then add("Replay","Replay hints","Current step",function() ui.pref.skip=false ui.pref.paused=false ui:settings() ui:root("Lesson") end) end
 elseif p=="Reconcile" then
  advice("Check this order","The receipt did not arrive. Check the same order or reload the saved state.")
  add("RetryOrder","Check order","Same request",function() ui:send(ui.pending.op,true) end)
  add("Reload","Reload","Last save",function() ui:load(ui.slot) end)
 elseif p=="Title" then
  advice("Tribes of Cloudmarch","Defend your sky keep. Grow the village that arms it.")
  nav("Lesson","Continue defense") nav("More","Orders") nav("Eras","Island route")
  add("Reload","Reload","Last save",function() ui:load(ui.slot) end)
  add("Classic","Legacy · Classic R4","Original campaign",function() ui.exit:Fire() end)
 elseif p=="Error" then
  advice("Save unavailable","No progress was replaced. Check your connection and reload the latest confirmed turn.")
  add("Retry","Retry","Reload",function() ui:load(ui.slot) end)
  add("Classic","Legacy · Classic R4","Session play",function() ui.exit:Fire() end)
 elseif p=="Inspect" then
  local id=ui.focusId
  local j=T.address(b,id)
  local u,n=T.at(b,id)
  local function study(k)
   local def=B.tech[k]
   if s.study=="" then cmd("Study:"..k,def[2],B.words(def[3]),def[5])
   else nav("Research","Study",s.study.." pending") end
  end
  if u and not ui.pinSite then
   if u.k==1 then
    advice(u.unit.." · "..u.hp.."/"..(u.maxHp or u.hp).." HP","Range "..T.range(u).."  ·  Damage "..T.hit(s,u).."  ·  "..(u.used and "Acted" or "Ready"))
    if not u.used then add("Command","Move / strike","",function() ui.actor=n go("Tactics") end) end
    if u.hp<(u.maxHp or u.hp) then cmd("Ration:"..n,"Heal","2 food","Restore up to 3 HP.") end
   else
    advice(u.rank or T.names[u.k],T.names[u.k].."  ·  "..u.hp.." HP  ·  Hits for 2. Protect the palace.")
    for a,ally in b.army do
     if ally.hp>0 and ally.k==1 and not ally.used and T.canHit(b,ally,id) then
      cmd("Act:"..a..":"..id,"Strike",ally.unit.." · −"..T.hit(s,ally).." HP")
     end
    end
   end
   nav("Defense","Defense","Your army")
  elseif j then
   local hp,maxHp,state=T.status(b,j)
   local hpText=hp.."/"..maxHp.." HP"
   if state~="Owned" then
    advice(T.facilities[j],state.."  ·  "..hpText.."  ·  Clear adjacent enemies to restore.")
    cmd("Reclaim:"..j,hp==0 and "Rebuild" or "Retake","Free")
    nav("Defense","Defense")
   elseif f and T.jobs[j] then site(j)
   elseif f and j==10 then improve(j) defense()
   elseif f and j>=11 and j<=13 then improve(j) roster()
   elseif j==0 then
    advice("Palace · Lv. "..s.hall,hpText.."   ·   "..s.population.." people   ·   "..s.gold.." gold")
    if s.route then nav("Boundary","East gate",s.route.region.gate and "Open" or "Closed") end
    nav("Defense","Defense","Troops & shield") nav("Invest","Invest","Compare plans")
    if s.hall<4 then
     local op="Hall"..(s.hall+1)
     cmd(op,"Upgrade",B.words(B.prices[op]),({"Unlock 5 plots and a second crew.","Enable advanced workshops.","Reach the maximum palace level."})[s.hall])
    else add("MaxPalace","Upgrade · Max level","Palace level 4",function() go("Build") end) end
    if W.preview(s,"Salvage") then cmd("Salvage","Salvage","+2 wood") else nav("Research","Research") end
    ui.cue=ui.lessonCue=="Salvage" and "Salvage" or ui.lessonCue=="Invest" and "Invest" or ui.lessonCue=="Defense" and "Defense" or nil
   elseif j==4 then
    if f then improve(4) end
    advice("Market",hpText.." · "..s.food.." food · "..(s.route and ("+"..Region.market(s).." gold/turn from adjacent works") or "One trade each turn"))
    if s.route then nav("Region","Trade","Iris & banking") end
    if s.lastTrade~=s.turn then cmd("TradeFood","Sell food","2 food → 2 gold") end
    nav("Ledger","Stores") nav("Research","Research")
   elseif j==6 then
    if f then improve(6) end
    local food=B.neighborOutput(s)+5+(T.level(b,6)-1)*2+(s.era==3 and 1 or 0)
    advice("Farm",hpText.." · "..food.." food/turn for "..s.population.." people. Every 4 surplus adds a citizen.")
    if f and f.crop>0 then cmd("Reap","Collect food","+"..f.crop,"Collect "..f.crop.." food now.") icon("TerraceFarm") end
    nav("Build","Build","Farm or mill")
    if not s.tech.Granary then study("Granary") end
   elseif j>=7 then
    advice(T.facilities[j],hpText.." · Stops a direct assault from this tile. Station a guard here to hold it.")
    nav("Defense","Garrison","Ready troops")
    if not b.shield then cmd("Shield","Shield","2 wood") end
   else
    local tier=j==1 and s.mine or B.tier(s,j)
    local info=({[1]=s.pit.."/"..B.output[s.mine]*3 .." gold · +"..B.harvest(s).."/turn",[2]=s.seam==2 and s.diamondBin.."/3 diamonds · +"..tier.."/turn" or "Seam not open",[3]=B.load(s).." wood per trip",[5]=(2+tier).." stone per trip"})[j]
    advice(T.facilities[j].." · Lv. "..tier,hpText.."    "..info)
    local q=W.offer(s,j)
    if q then cmd(q.op,q.label,"+"..q.amount..(q.turns==0 and " now" or " · "..B.time(q.turns)),q.desc) ui.cue=q.op
    elseif j==3 and s.worker=="" then cmd("Hire","Hire worker","4 gold","Gather wood at this site.") ui.cue="Hire"
    elseif j==5 and not s.stonekeeper then cmd("Mason","Hire mason","4 gold")
    elseif j==2 and s.seam~=2 then cmd(s.seam==0 and "Survey" or "Excavate")
    elseif j==3 and s.tasks.wood or j==5 and s.tasks.stone then nav("Queue","In progress","View queue") end
    if tier<(j==1 and 4 or 3) then
     local op=j==1 and "Mine"..(tier+1) or "Raise:"..j
     local price=B.prices[op] or B.price(s,j)
     local benefit=j==1 and ("Gold per turn "..B.harvest(s).." → "..B.harvest(s,tier+1).." · Capacity "..B.output[tier]*3 .." → "..B.output[tier+1]*3) or B.yields[j]
     cmd(op,"Upgrade",B.words(price),benefit)
    else add("MaxMine","Upgrade · Max level","View production",function() go("Works") end) end
    nav(j==1 and "Mine" or j==2 and "Seam" or "Labor",j==1 and "Prospect" or j==2 and "Diamond works" or "Workers")
   end
  elseif id==b.flag then
   advice("Beacon",b.standard and "Secured. Hold the palace." or "Move a troop here for 4 gold and stop siege fire.")
   nav("Defense","Choose troop")
  else
   local kind,slot,lot=T.land(s,id)
   local ops={Rock={"Mountain","Excavate","+3 stone"},Timber={"Forest","Cut trees","+3 wood"},Crystal={"Crystal vein","Extract","+1 diamond"},Herd={"Forest yak","Hunt","2 gold"}}
   local o=ops[kind]
   if f and T.job(kind) then
    local job=T.job(kind)
    advice(kind,T.facilities[job].." · "..T.jobs[job][3])
    add("Work","Manage",T.facilities[job],function() openJob(job,id) end) icon(T.tools[job])
   elseif o then
    local animal=kind=="Herd"
    advice(o[1],animal and (s.gold.." gold · Hunt for +1 citizen and 5 food.") or "One harvest · "..o[3]..(slot and " · Opens plot "..slot or ""))
    if animal and not s.tech.Hunting then study("Hunting")
    else cmd("Harvest:"..id,o[2],o[3],animal and "Spend 2 gold. Gain 1 citizen and 5 food. Keep the forest for a lumber hut." or o[3].." · Exhausts this deposit.") end
   elseif kind=="Building" then
    local level=lot.level or 1
    local tech=level==1 and "Tools" or "Masonry"
    local desc=lot.kind=="Store" and "+8 wood and stone capacity" or "+1 gold per turn"
    advice(B.plan[lot.kind][2].." · Lv. "..level,B.plan[lot.kind][4])
    if level>=3 then add("MaxLevel","Upgrade","Maximum level",function() ui.notice="Level 3 · Maximum" end)
    elseif not s.tech[tech] then add("Unlock","Upgrade","Research "..tech,function() research(tech) end)
    else cmd("Renovate:"..lot.slot,"Upgrade · Lv. "..(level+1),level*4 .." gold",desc.." · "..level*4 .." gold") end
    nav("Ledger","Stores") nav("Build","Construction")
   elseif kind=="Work" then
    advice("Construction",lot.kind.." · "..lot.left.." turns left") nav("Queue","Work queue")
   elseif slot then
    local forest=slot==6 or slot==7 or slot==10 or slot==12
    advice("Plot "..slot,(forest and "Cleared woodland" or B.fertile(slot) and "Fertile soil" or "Open ground").." · Select a plan.")
    if forest then
     if not s.tech.Forestry then study("Forestry")
     else cmd("Build:Hut:"..slot..":0","Lumber hut","2 wood","Staff a neighboring sawmill to gain 1 extra wood per trip.") end
    end
    add("Plans","Build here","Choose plan",function() ui.landSlot=slot go("Build") end)
   else
    advice(kind=="River" and "River" or kind=="Cleared" and "Cleared land" or kind=="Field" and "Open field" or "Frontier",kind=="River" and "Cross at an open bridge." or "Send a unit to scout. Build on marked plots behind the palace.")
    nav("Defense","Choose troop")
   end
  end
  if f and not u and j~=10 and not (j and j>=11 and j<=13) then add("Edges","Walls","Tile edges",function() ui.edge=id go("Walls") end) icon("Palisade") end
 elseif p=="Lesson" then lesson() ui.lessonCue=ui.cue
 elseif p=="Tactics" then
  local u=b.army[ui.actor]
  advice(u.unit.."   /   "..u.hp.." HP","Tap a mint dot to move or a red target to strike. Range "..T.range(u)..", damage "..T.hit(s,u)..". One action per turn.")
  if u.hp<(u.maxHp or u.hp) then cmd("Ration:"..ui.actor,"Heal","2 food","Restore up to 3 HP.") end
  for _,e in b.army do
   if e.k~=1 and e.hp>0 and T.canHit(b,u,e.i) then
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
  nav("Raids","Structure colors","Capture and repair")
  nav("Access","Guide settings") cmd("Restart","New defense","Keep supplies","Restart this defense with your current supplies?")
 elseif p=="Raids" then
  advice("Blue is yours","Rivals on or beside a site take 3 HP per turn. Shield to stop raids. Red sites stop producing.")
  if b.result=="" then
   add("Recover","Rebuild for free","Open Defense",function() ui.notice="Move onto the site, or clear rivals and reclaim it in Defense." go("Defense") end)
  else nav("Lesson","Results","Back to the island") end
 elseif p=="Labor" and f then
  advice("Field crews","Select a trade. A worker moves once and can then work for free.")
  for _,j in {3,5,9,2,14} do
   local job=T.jobs[j]
   add("Job"..j,job[3],not s.tech[job[1]] and job[1] or not T.site(b,j) and "Build" or f.crew[tostring(j)] and "Manage" or "Hire",function() openJob(j) end) icon(T.tools[j])
  end
  nav("Industry","Industry","Mints & mills")
 elseif p=="Labor" then
  advice("Palace workers","Each trade works independently. A crew can salvage 2 wood for free.")
  if s.worker=="" then cmd("Hire",nil,"4 gold","A local trip brings 4 wood.")
  else cmd("Gather",nil,"+"..wood.." wood","One turn from the grove.") end
  if s.stonekeeper then cmd("Quarry",nil,"+"..((s.tech.Masonry and 4 or 3)+B.tier(s,5)-1).." stone",(1+B.wind(s)).." turn(s) to the quarry.")
  else cmd("Mason",nil,"4 gold","Hire a quarry specialist. Local trips bring 3 stone.") end
  cmd("Salvage",nil,"Crew • free","Recover two wood in one turn.")
  nav("Industry","Specialists","Mints & mills")
 elseif p=="Industry" then
  local _,mill=B.neighborOutput(s) local smelt=B.smelting(s)
  advice("Specialists","Unlock more output with new buildings.")
  if s.smith then cmd("Smelt",nil,"Up to "..smelt.." gold","Convert ore in pairs, one gold per ore.")
  else cmd("Smith",nil,"6 gold","Needs a forge and 2 ore. Ore mines run at turn end.") end
  if not f then
  cmd("Saw",nil,"+"..mill.." wood","A sawmill gains one wood per adjacent hut, up to three.")
  cmd("Distant",nil,(6+B.tier(s,5)).." stone / "..((s.tech.Riding and 2 or 3)+B.wind(s)).." turns","Five outbound steps. Riding shortens this trip.")
  end
  if s.route then nav("Lines","Machines","Power & sites") else
  cmd("Auto",s.auto and "Power off" or "Power on","Automation",f and "Automate the forge. Field workers wait for your orders." or "Idle jobs only. Automated mill, lift and forge stop at capacity.")
  end
 elseif p=="Mine" then
  local rate=B.output[s.mine]
  advice("Gold mine · Lv. "..s.mine,T.available(b,1) and (s.pit.."/"..(rate*3).." stored. +"..B.harvest(s).." per turn.") or "Production stopped. Reclaim this site in Defense.")
  cmd("Collect",nil,"Up to "..(s.tech.Dispatch and 8 or 4)..(f and " now" or ""),"Haul existing gold before the next payout.")
  nav("Seam","Diamond mine",s.diamondBin.."/3 diamonds")
  nav("Prospects","Prospecting","Mythos & ridge")
  if s.mine<4 then
   local k="Mine"..(s.mine+1)
   cmd(k,"Mine Lv. "..(s.mine+1),B.words(B.prices[k]),"Produces "..B.harvest(s,s.mine+1).." gold per turn.")
  else nav("Queue","Work queue") end
 elseif p=="Prospects" then
  local active=false
  for _,job in s.queues do if job.kind=="Search" then active=true end end
  local hint=s.found and ("Mythos held: "..s.mythos..". Future searches have a 15% chance.") or (s.attempts>=2 and "Two misses. Your next completed search guarantees 1 Mythos." or s.attempts.."/3 searches complete. First Mythos guaranteed by search 3.")
  advice("Prospecting",active and "Search underway. End the turn to reveal the result." or hint)
  if active then nav("Queue","Search in progress","View crew")
  else
  cmd("Search",nil,"2 gold",not s.found and s.attempts>=2 and "Two misses recorded. Complete this search for your first Mythos." or "One turn. 15% chance. "..(s.found and "First find claimed." or "First find by search 3.").." Completed "..s.attempts..".")
  end
  nav("Ridge","Logiae ridge",s.ridge==0 and "Unsurveyed" or s.remaining.." left")
  nav("Queue","Work queue")
 elseif p=="Seam" and f and not f.crew["2"] then
  advice("Diamond mine","Research Geology, place your mine and hire a miner.")
  add("OpenDiamond","Geology",s.tech.Geology and "Manage mine" or "Research",function() openJob(2) end) icon("Lode")
 elseif p=="Seam" then
  advice("Diamond seam","Stock "..s.diamonds.."  /  Pit "..s.diamondBin.."/3. +"..B.tier(s,2).." per turn after excavation.")
  if s.seam==0 then cmd("Survey",nil,"One turn","Find a workable seam.")
  elseif s.seam==1 then cmd("Excavate",nil,"6 stone","Open the seam for production.")
  else cmd("Diamonds",nil,"Haul "..s.diamondBin,"Deliver the current bin before production.") end
  nav("Build","Observatory","3 diamonds, 4 stone") nav("Research","Research","Banking and Bond")
 elseif p=="Ridge" then
  advice("Logiae ridge",s.ridge==0 and "Scout with Prospecting to reveal a rare vein." or s.remaining.." deposits left. "..s.logiae.."/2 secured. "..(s.rail and "Prototype ready." or "Extract over two turns."))
  if s.ridge==0 then cmd("Scout",nil,"Prospecting","Scout the ridge for one turn.")
  elseif s.ridge==1 then cmd("Stabilize",nil,"6 stone, 2 gold","Secure the vein.")
  else cmd("Extract",nil,"Two turns","Deliver a sealed Logiae unit to the storehouse.") end
  cmd("Rail",nil,"2 Logiae, 8 gold","Prototype requires Power, Palace 3, forge and workshop.")
  nav("Research","Research")
 elseif p=="Build" then
  advice("Construction","Palace "..s.hall.."   /   "..#s.queues.." of "..(s.hall>1 and 2 or 1).." crews busy. Inspect or rotate a plan before reserving supplies.")
  for _,def in B.buildings do
   add(def[1],def[2],B.words(def[3]),function() ui.kind=def[1] ui.plot=ui.landSlot or B.free(s,ui.kind) ui.rot=0 go("Plot") end)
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
  ui.blocked=problem
  advice(def[2].." · Plot "..ui.plot,(problem or (dirs[ui.rot+1].." door. "..preview)).." Cost "..B.words(def[3])..".")
  if problem then
   if problem:find("Crew") or problem:find("underway") or problem:find("reserved") then nav("Queue","Work queue","See active job")
   elseif problem:find("Need") or problem:find("Short") then nav(f and "Tasks" or "Ledger","Find supplies","Check stores")
   else nav("Build","Change plan","View buildings") end
  else add("Place","Build "..def[2],"Reserve cost",function() send(op) end) end
  add("Rotate","Rotate","90 degrees",function() ui.rot=(ui.rot+1)%4 ui:draw() end)
  add("Next","Next plot","Or tap the map",function() ui.plot=ui.plot%20+1 ui:draw() end)
  add("Free","Find open","Road access",function() ui.plot=B.free(s,ui.kind) ui.rot=0 ui:draw() end)
 elseif p=="Research" then
  advice("Research",s.study~="" and s.study.." completes at turn end." or s.gold.." gold, "..s.diamonds.." diamonds, "..s.mythos.." Mythos. Each discovery takes one turn.")
  for _,d in B.studies do
   local key=d[1]
   if s.tech[key] then
    add("Study_"..key,d[2],"Known",function()
     if f then for j,job in T.jobs do if job[1]==key then openJob(j,ui.deposit and T.land(s,ui.deposit)==job[2] and ui.deposit or nil) return end end end
     ui.detail=d[5] ui.destination="Research" go("Receipt")
    end)
   else cmd("Study:"..key,d[2],B.words(d[3]),d[5]) end
  end
 elseif p=="Queue" then
  local jobs={}
  if s.study~="" then table.insert(jobs,B.tech[s.study][2].." finishes this turn") end
  for _,k in {"wood","stone","gold"} do
   local t=s.tasks[k] if t then table.insert(jobs,"+"..t.qty.." "..k.." in "..B.time(t.left)) end
  end
  local cap=s.hall>=2 and 2 or 1
  local free=cap-#s.queues
  advice("Queue · "..free.."/"..cap.." crews free",#jobs>0 and table.concat(jobs,". ").."." or free==cap and "No work pending. Start a building or research a trade." or "End turn to advance work. Tap a job to see its refund before cancelling.")
  for i,j in s.queues do
   local title=B.project(j.kind)
   cmd("Cancel:"..i,title,B.time(j.left).." left · Cancel?",(next(j.cost) and "Returns "..B.words(j.cost).."." or "No materials to refund.").." Frees 1 crew. Completed stages stay.")
  end
  if s.frame>0 then cmd("ResumeWork",nil,"4 wood, 2 stone","Finish the second stage.") cmd("Scrap",nil,"Recover half","Dismantle the remaining frame.") end
  if f then nav("Tasks","Tasks","Find an action") end
  nav("Build","Construction","Start a build")
 elseif p=="Ledger" then
  local food=B.neighborOutput(s)
  advice("Storage","Population "..s.population.."  /  Food "..s.food.."/4. "..food.." grown, "..s.population.." eaten."..(s.shortage>0 and " Short "..s.shortage.." food." or ""))
  if f then
   if not s.store then
    add("Expand","Build Storehouse","4 gold · 6 wood",function() ui.kind="Store" ui.plot=B.free(s,"Store") ui.rot=0 go("Plot") end) icon("Granary")
   else
    for _,lot in s.plots do
     if lot.kind~="Store" then continue end
     local level=lot.level or 1 local key=level==1 and "Tools" or "Masonry"
     if level>=3 then nav("Build","Storage · Max level","View construction")
     elseif not s.tech[key] then add("Unlock","Upgrade storage","Research "..key,function() research(key) end)
     else cmd("Renovate:"..lot.slot,"Upgrade storage",level*4 .." gold","+8 wood and stone capacity") end
     icon("Granary") break
    end
   end
  end
  local costs=W.reserved(s)
  for _,k in B.resources do
   local cap=B.limit(s,k)
   add("Stock"..k,k:sub(1,1):upper()..k:sub(2).."  "..s[k]..(cap<1e6 and "/"..cap or ""),(costs[k] or 0).." held • "..((s.cargo[k] or 0)+(s.route and s.route.cart and (s.route.cart.material or "wood")==k and s.route.cart.qty or 0)).." moving",function() go(({gold="Mine",diamonds="Seam",mythos="Mine",logiae="Ridge",ore="Build"})[k] or "Labor") end)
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
  if s.corps and (q.op=="MendRoad" or q.op:match("^Build:")) then
   local warn=require(script.Parent.FieldArmy).warning(s)
   if warn then q.desc=warn..". Repairing elsewhere can cost a bed." end
  end
  if q.op=="Gather" and not q.amount then q.desc="Two legs · 1 turn · "..wood.." wood · "..(B.limit(s,"wood")-s.wood).." free slots." end
  ui.blocked=why
  local cancel=q.op:match("^Cancel:")
  local title=cancel and "Cancel "..q.label.."?" or (q.op:match("^Hall%d") or q.op:match("^Mine%d")) and B.project(q.op) or q.label
  advice(title,(cost~="" and "Cost "..cost..". " or "")..(why or q.desc))
  if not why then ui.cue="Confirm" add("Confirm",cancel and "Cancel job" or ({Hire="Hire for 4 gold",Gather="Confirm gathering",Collect="Send the cart",Mine2="Upgrade mine",["Study:Drill"]="Study Drill",Restart=q.label})[q.op] or q.label,cost,function() send(q.op) end)
  else
   local needs=why:lower()
   if needs:find("space") and s.corps then nav("Fortify","Inspect outpost","View capacity") icon("Outpost") end
   local study=why:match("^Requires (%w+)") or why:match("^Research (%w+)")
   if needs:find("crew on") or needs:find("underway") or needs:find("finish ") or needs:find("queued") then
    nav("Queue","Work queue","Check time left")
   end
   if needs:find("build storehouse") and not s.store then
    add("Expand","Storehouse","4 gold · 6 wood",function() ui.kind="Store" ui.plot=B.free(s,"Store") ui.rot=0 go("Plot") end) icon("Granary")
   elseif study and B.tech[study] then
    add("Prerequisite",B.tech[study][2],"Open research",function() research(study) end) icon("Waylight")
   elseif needs:find("forge") or needs:find("workshop") then nav("Build","Construction","Find a plot")
   elseif needs:find("reclaim") or needs:find("rival") or needs:find("troop") then nav("Defense","Defense","Choose a troop")
   elseif needs:find("gold") and W.offer(s,1) then
    local cart=W.offer(s,1)
    cmd("Collect","Claim gold","+"..cart.amount.." now") icon("Aurum1")
   elseif needs:find("wood") or needs:find("stone") or needs:find("worker") or needs:find("diamond") then nav("Labor","Workers","Gather supplies")
   end
   if #items==0 then nav(f and "Tasks" or "Ledger",f and "Available tasks" or "Check stores",f and "Find another action" or "See supplies") end
  end

 elseif p=="Menu" then
  if M.timeline(ui) then
   add("Pause","Pause guide","Open full menu",function() ui.pref.paused=true ui:settings() ui:draw() end)
  else
   advice("Cloudmarch","Save mode   /   "..ui.save.."    •    Revision "..s.revision)
   nav("Access","Settings","Display & guide") nav("Sound","Sound","Mix & effects")
   nav("Guide","Field manual","How to play") add("Title","Main menu","Modes & leagues",function() ui:openHarbour() end)
  end
 elseif p=="Sound" then
  advice("Sound and music","Set your preferred mix.")
  for _,key in {"Music","SFX","Ambience"} do
   add(key,key,Audio.isOn(key) and "Playing" or "Off",function() Audio.toggle(key) ui.pref[({Music="musicOff",SFX="sfxOff",Ambience="ambientOff"})[key]]=not Audio.isOn(key) ui:settings() ui:draw() end)
  end
 else advice("Opening Saffron","Reading your last checkpoint…") end
 local art={Base="Barracks",Walls="Outpost",Stores="Granary",Workers="Mira",Chronicle="Haven1",Troop1="Longbow",Tactics="SunwardGuard",Defense="Barracks",Train="Longbow",Develop="Granary",Supplies="Timber1",Record="Haven1",Reports="Mira",Research="Waylight",Labor="Mira",Mine="Aurum1",Build="Granary",Works="Foundry",Ledger="Market",Queue="TerraceFarm",TradeFood="Market",Confirm=ui.quote and ui.quote.icon}
 for _,a in items do a.icon=a.icon or art[a.id] end
 return head,line,items
end
return M
