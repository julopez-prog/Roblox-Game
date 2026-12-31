-- Dominion and Sandbox share the island treasury, model portraits and action hierarchy.
local rs=script.Parent
local W=require(rs.Wayfinder)
local F=require(rs.Fronts)
local Audio=require(rs.CloudAudio)
local gold,mint,white,muted="FFD689","88F1D7","FFF7E0","BCDBE6"
local hex,off=Color3.fromHex,UDim2.fromOffset
local function model(s)
 local name=F.yards[s.kind][2]
 if table.find({"Aurum","Bore","Arc","Timber","Facet"},s.kind) then return name..s.level end
 return name
end
local function canRaise(s)
 return s.level<3 and s.hp>0
end
local function payment(state,level)
 local g,w,s,d=F.cost(level)
 local cost,need={},{}
 for _,t in {{"gold",g},{"wood",w},{"stone",s},{"diamonds",d}} do
  if t[2]>0 then
   local unit=t[1]=="diamonds" and "diamond" or t[1]
   table.insert(cost,t[2].." "..unit)
   if t[2]>state[t[1]] then table.insert(need,(t[2]-state[t[1]]).." "..unit) end
  end
 end
 return table.concat(cost,", "),#need>0 and table.concat(need,", ") or nil
end
local function suggestion(state)
 local tasks={}
 if state.active~=state.k or state.winner then return tasks end
 local yard
 for id,s in state.sites do
  if s.owner~=state.k then continue end
  local def=F.yards[s.kind]
  if s.kind=="Barracks" and s.exit and s.hp>0 and (not yard or s.level>state.sites[tostring(yard)].level) then yard=tonumber(id) end
  local tech=F.upgradeNeed(s)
  if s.hp==0 and s.kind~="Palace" and state.gold>=3 then table.insert(tasks,{1,tonumber(id),"Rebuild "..def[1],"3 gold",model(s),"repair"}) end
  if canRaise(s) and (not tech or state.tech[tech]) then
   local cost,need=payment(state,s.level)
   if not need then table.insert(tasks,{1,tonumber(id),"Upgrade "..def[1],cost,model(s),"raise"}) end
  end
 end
 for j,kind in {"Farm","Outpost"} do
  local cost=F.build[kind]
  if state.gold<cost[1] or state.wood<cost[2] or state.stone<cost[3] then continue end
  local best
  for id,p in state.pads do if p[kind] then best=math.min(best or math.huge,tonumber(id)) end end
  if best then
   table.insert(tasks,{2,j,"Place "..F.yards[kind][1],cost[1].." gold, "..(cost[2]>0 and cost[2].." wood" or cost[3].." stone"),F.yards[kind][2],"build",kind,best})
  end
 end
 local suggestions=0
 for i,study in F.studies do
  local tech=study[1]
  local ok,price=F.research(state,tech)
  if ok then
   table.insert(tasks,{3,i,"Research "..study[2],price.." · "..F.effects[tech],"Waylight","research",tech})
   suggestions+=1 if suggestions==3 then break end
  end
 end
 if yard then
  for j,kind in F.roster do
   local def=F.types[kind]
   if (state.gold>=def[5] or state.diamonds>0) and state.sites[tostring(yard)].level>=def[7] then
    table.insert(tasks,{4,j,"Train "..kind,(state.gold>=def[5] and def[5].." gold" or "1 diamond").."  ·  "..def[1].." HP",def[6],"train",kind,yard})
   end
  end
 end
 for i,options in state.options do
  local troop=state.units[i]
  local action="Move to a lit square" local priority=6
  for k,op in options do
   if op=="Siege" then action="Strike "..F.yards[state.sites[k].kind][1] priority=5 break end
   if op=="Attack" then action="Rival in range" priority=5 break end
   if state.cities[k] and state.cities[k]~=state.k then action="Capture a palace" priority=5 end
  end
  if next(options) then table.insert(tasks,{priority,tonumber(i),troop.kind.." ready",action,F.types[troop.kind][6],"unit"}) end
 end
 table.sort(tasks,function(l,r) return l[1]==r[1] and l[2]<r[2] or l[1]<r[1] end)
 return tasks
end
return function(c,a)
 local base,box,label,btn,plate=c.base,c.box,c.label,c.btn,c.plate
 local h={page="",feed={},roster={}}
 local guided=false local pos=0 local lesson={} local idle=0 local pulse=0 local toasted=false
 local pointer,target,talk,glow
 local initialized=false
 local function line(t,str)
  table.insert(h.feed,1,{t,str})
  if #h.feed>24 then table.remove(h.feed) end
 end
 function h.setup(s)
  if initialized then return end
  initialized=true
  line(s.turn,"Command of "..s.tribe.." established")
  if not s.lesson or s.r.mode~="Dominion" or s.r.Opponents~="AI" or s.r.Clock~=0 or s.turn~=1 then return end
  if not c.practice and (c.owner.dominionSeen or c.pref.skip or c.pref.paused) then return end
  local g
  for id in s.options do if s.units[id].kind=="Guard" then g=tonumber(id) break end end
  if not g or not s.options[tostring(g)][tostring(g+s.r.Size)] then return end
  local mine=s.home+2*s.r.Size
  local wood,stone
  for id,b in s.sites do if b.owner==s.k then
   if b.kind=="Timber" then wood=tonumber(id) elseif b.kind=="Bore" then stone=tonumber(id) end
  end end
  if not wood or not stone or not s.sites[tostring(mine)] then return end
  c.owner.dominionSeen=true
  h.origin=g h.destination=g+s.r.Size
  lesson={
   {"Claim"..mine,"Tap to collect gold","Collect"},
   {"Tile"..g,"Select your guard"},
   {"Tile"..h.destination,"Move to the marker","March"},
   {"Claim"..wood,"Collect the cut wood","Collect"},
   {"Claim"..stone,"Collect the mined stone","Collect"},
   {"Tile"..mine,"Select the gold mine"},
   {"Upgrade","Upgrade the gold mine","Upgrade"},
   {"End","End turn for income","End"},
   {"Tile"..h.destination,"Select your guard again"},
   {"Tile"..g,"Strike the practice dummy"},
   {"Orders","Open your orders"},
   {"Tech","Explore the research tree"},
   {"Back","Return to the battlefield"},
   {"Tasks","See your next tasks"},
   {"Close","Close tasks and explore"},
  }
  pos=1 guided=true
 end
 local function finish()
  guided=false h.drill=nil h.page="" h.message="You’re ready. Explore the map!" pos=0
 end
 local function advance()
  pos+=1 idle=0 pulse=1 toasted=false
  if pos>#lesson then finish() Audio.cue("Reward") end
 end
 function h.record(s,op)
  if s.events[#s.events]==nil or s.events[#s.events][3]~=s.log then line(s.turn,s.log or op) end
  h.message=s.log or ""
  if guided and op==lesson[pos][3] then advance() end
  if op=="Place" then h.placing=nil h.page="" end
  if op=="End" or op=="March" or op=="Recruit" or op=="Fortify" then h.page="" end
  if op=="Collect" or op=="Upgrade" then
   if guided then h.page="" end
   h.reward=op=="Collect" and s.log or "Level up"
  end
 end
 function h.guard(b)
  if not guided or b.Name=="SkipGuide" then return true end
  if not target or b~=target then
   pulse=1 idle=0 toasted=false
   if talk then talk.Text="Follow the gold arrow" end
   return false
  end
  if not lesson[pos][3] then advance() end
  return true
 end
 function h.tick(dt)
  if not guided or not pointer or not pointer.Parent or not target or not target.Parent then return end
  idle+=dt
  pulse=math.max(0,pulse-dt)
  if idle>=9 and not toasted then
   toasted=true pulse=1 Audio.cue("Reveal",.29)
  end
  if pulse<.32 and talk then talk.Text=lesson[pos][2] end
  local k=c.pref.still and 0 or (.5+.5*math.sin(idle*5))*(1+pulse)
  local p=(target.AbsolutePosition-base.AbsolutePosition)/base.UIScale.Scale
  local size=target.AbsoluteSize/base.UIScale.Scale
  local left=p.X>=47
  pointer.Rotation=left and 0 or 180
  pointer.Position=off(left and p.X-40+4*k or p.X+size.X+7-4*k,p.Y+size.Y*.5-15)
  glow.Thickness=2+k*1.4
 end
 function h.focus()
  target=nil pointer=nil
  local id=guided and lesson[pos][1]
  c.gui:SetAttribute("Guide",id or nil)
  c.gui:SetAttribute("GuideStep",guided and pos or nil)
  if not guided then return end
  target=base:FindFirstChild(id,true)
  if not target then
   -- Retain the lesson through the AI handoff. Never block a diverged match.
   if h.waiting then return end
   finish() c.gui:SetAttribute("Guide",nil) c.gui:SetAttribute("GuideStep",nil)
   task.defer(a.draw) return
  end
  local ring=box(target,"Cue",0,0,target.Size.X.Offset,target.Size.Y.Offset,nil,6)
  ring.ZIndex=7 glow=c.edge(ring,"FFDA48",3)
  pointer=box(base,"MiraPointer",0,0,30,30) pointer.ZIndex=14
  W.symbol(pointer,"right",-2,-2,34,"202331")
  W.symbol(pointer,"right",0,0,30,"FFDB51")
  h.tick(0)
 end
 function h.skip()
  guided=false h.page="" h.drill=nil pos=0 h.message="Guide off · Open Tasks anytime"
  if h.manual then a.act("Auto") end
 end
 function h.close()
  if guided then pulse=1 return true end
  if h.placing then h.placing=nil h.message=nil a.draw() return true end
  if h.page~="" then h.page="" a.draw() return true end
  return false
 end
 local function tab(name)
  h.placing=nil h.message=nil
  h.page=h.page==name and "" or name
  h.message=nil a.draw()
 end
 function h.tile(b,i,s,u,town,building,half,width,square)
  local own=u and u.k or town or building and building.owner
  local function selectTile()
   if not h.guard(b) then return end
   if h.drill==i then
    h.drill=nil h.page="" h.message="Practice hit  ·  4 damage" line(s.turn,h.message)
    Audio.cue("Impact") a.clearSelection() a.draw() return
   end
   square(i)
  end
  b.Activated:Connect(selectTile)
  if h.drill==i then
   local mark=box(b,"Dummy",width/2-21,-12,42,42,"932E39",22)
   W.portrait(mark,"SunwardGuard",2,2,38)
   c.edge(mark,"FF5966",3)
   label(b,"Drill","Practice",width/2-39,31,78,16,12,white).BackgroundTransparency=.09
  elseif u or town then
   local text=u and (u.kind.." · "..u.hp.." HP") or building.hp==0 and "Ruins" or "Palace"
   local w=math.min(u and 115 or 74,math.max(46,width*1.45))
   local info=box(b,"Unit",(width-w)/2,-math.min(22,width*.36),w,20,own==0 and "514831" or own==s.k and (u and "155559" or "0C3856") or "922D40",5)
   c.edge(info,own==s.k and "76C8EC" or "DEA975")
   label(info,"Name",text,3,1,w-6,17,12,white)
   if own~=0 or town then
    local bar=box(info,"Health",3,19,w-6,3,"142636",2)
    local fraction=u and u.hp/(u.maxHp or F.types[u.kind][1]) or building.hp/F.maxHP(building)
    box(bar,"Fill",0,0,(w-6)*fraction,3,u and "84E5BE" or own==s.k and "369FFF" or "F65C65",2)
   end
  elseif building then
   local nick=({Aurum="Gold mine",Facet="Diamonds",Bore="Quarry",Timber="Wood",Barracks="Base",Granary="Storage"})[building.kind] or F.yards[building.kind][1]
   local w=math.clamp(width*1.04,33,74)
   local tag=box(b,"Structure",(width-w)/2,-math.min(17,width*.3),w,15,building.hp==0 and "852839" or own==s.k and "103755" or own==0 and "574A34" or "762C39",4)
   tag.BackgroundTransparency=.13
   label(tag,"Name",building.hp==0 and "Ruins" or nick,1,0,w-2,14,11,white)
   if building.hp<F.maxHP(building) then box(tag,"Health",1,14,(w-2)*building.hp/F.maxHP(building),2,own==s.k and "5BC2FF" or "FF706A",1) end
  end
  if building and not u and building.hp>0 and building.stock>0 and own==s.k and half<=5 and s.active==s.k then
   local output=F.yards[building.kind][3]
   local w=math.clamp(width*.92,36,59)
   local full=s[output]>=F.capacity(output,s.count,s.extra) or building.stock>=select(2,F.yield(building,s.tech))*4
   b.Structure.Position=off((width-b.Structure.Size.X.Offset)/2,width*.37)
   local stamp=box(b,"Claim"..i,(width-w)/2,-math.min(21,width*.33),w,24,full and "992734" or "102331",6,"TextButton")
   stamp.Text="" c.edge(stamp,"EAC077") stamp.ZIndex=3
   W.symbol(stamp,output,3,4,16)
   label(stamp,"Amount",full and "Full" or "+"..building.stock,19,1,w-21,21,13,white)
   stamp.Activated:Connect(function()
    if h.guard(stamp) then
     if full then h.page="Inspect" a.pick(i) else a.act("Collect",i) end
    end
   end)
  end
 end
 function h.draw(s,selected,notice)
  local w,H=c.w,c.h
  local narrow=w<740 local mini=w<555
  local mine=s.active==s.k
  h.waiting=not mine h.manual=s.lesson
  if not mine then h.placing=nil end
  local tasks=suggestion(s)
  c.gui:SetAttribute("Available",#tasks)
  for _,e in s.events do
   if e[1]>(h.serial or 0) then
    h.serial=e[1] line(e[2],e[3])
    if not h.toast or not h.toast:find("Enemy") or e[3]:find("Enemy") then h.toast=e[3] end
   end
  end
  local storage,fullItems=nil,{}
  for key,b in s.sites do
   if b.owner==s.k and b.kind=="Granary" and (not storage or b.level<s.sites[tostring(storage)].level) then storage=tonumber(key) end
  end
  local headerW=math.min(866,w-16)
  local top=plate(base,"Treasury",(w-headerW)/2,5,headerW,mini and 82 or 57)
  local cols=mini and 3 or 6
  local mw=mini and 49 or 71 local cw=(headerW-mw-12)/cols
  for j,k in {"turn","gold","wood","stone","diamonds","food"} do
   local x,y=6+((j-1)%cols)*cw,mini and 3+math.floor((j-1)/cols)*38 or 4
   local hh=mini and 37 or 49
   local limit=j>1 and F.capacity(k,s.count,s.extra)
   if limit and s[k]>=limit then
    table.insert(fullItems,k)
    local bg=box(top,"Full_"..k,x+1,y,cw-5,hh,"962438",6)
    c.edge(bg,"FF8B80")
   end
   if j>1 then W.symbol(top,k,x+3,y+hh/2-9,18) end
   local pad=j==1 and 0 or 22
   label(top,"Key"..j,string.upper(k),x+pad,y+2,cw-pad-4,hh*.4,10,gold)
   label(top,k,k=="turn" and s.turn.."/"..s.r.Turns or s[k].."/"..limit,x+pad,y+hh*.4,cw-pad-4,hh*.52,16,white)
   box(top,"Divider",x+cw-2,y+6,1,hh-12,"52605C")
  end
  local fullText=table.concat(fullItems,", ")
  if fullText~=h.full and fullText~="" then
   local msg="Storage full · "..fullText
   line(s.turn,msg) h.toast=h.toast or msg
  end
  h.full=fullText
  if #fullItems>0 and not guided and storage and h.page=="" then
   local store=s.sites[tostring(storage)]
   local prompt=store.hp==0 and "Rebuild" or store.level<3 and "Upgrade" or "Max level"
   btn(base,"FullStorage","Storage full · "..prompt,w-198,mini and 178 or 119,189,38,function() h.page="Inspect" a.pick(storage) end,false,"Granary").BackgroundColor3=hex("FF8790")
  end
  if h.toast and not guided then
   local size=math.min(w-18,398)
   local flash=box(base,"Notification",(w-size)/2,H-104,size,40,"0D2535",8)
   c.edge(flash,h.toast:find("Enemy") and "F27884" or gold)
   label(flash,"Text",h.toast,7,1,size-14,37,15,white)
   game:GetService("Debris"):AddItem(flash,3.5) h.toast=nil
  end
  btn(top,"Menu","Menu",headerW-mw-3,7,mw-4,mini and 68 or 43,a.leave,false,nil,true)
  local y=mini and 94 or 69
  local ow=math.min(409,w-(narrow and 22 or 305))
  local goal=plate(base,"Objective",(w-ow)/2,y,ow,36)
  local verb=s.r.Objective=="Defend" and (s.k==1 and "Protect your palace" or "Take the first palace") or "Capture villages"
  label(goal,"Goal",s.r.mode.."  ·  "..verb.."  "..s.count.."/"..#s.villages,7,2,ow-76,29,14,gold)
  local timer=label(goal,"Timer",mine and "Ready" or "Rivals",ow-69,3,61,27,13,mint)
  for j=0,#s.villages-1 do box(goal,"Village",10+(ow-20)*j/#s.villages,32,(ow-20)/#s.villages-3,2,j<s.count and mint or "775E46") end
  if narrow then y+=43 end
  local bw=narrow and 45 or 109
  local function side(id,name,dy,fn,hot)
   return btn(base,id,name,9,y+dy,bw,45,fn,hot,nil,narrow)
  end
  side("Orders","Orders",0,function() tab("Orders") end,h.page=="Orders")
  local tb=side("Tasks","Tasks",52,function() tab("Tasks") end,h.page=="Tasks")
  if #tasks>0 then
   local badge=box(tb,"Count",bw-16,-6,24,21,mint,11)
   label(badge,"Total",tostring(#tasks),1,0,22,20,13,"11232F")
  end
  if guided then
   btn(base,"SkipGuide","Skip",9,y+104,85,42,function() h.skip() a.draw() end)
  else
   side("Automation","Auto",104,function() tab("Automation") end,h.page=="Automation")
   btn(base,"Guide","?",9,y+156,43,40,function() tab("Guide") end,false,nil,true)
  end
  btn(base,"Map","Map",w-149,y,44,44,a.map,false,nil,true)
  for j,t in {"−","+"} do btn(base,"Zoom"..j,t,w-99+(j-1)*48,y,43,44,function() a.zoom(j) end,false,nil,true) end
  if h.placing then
   btn(base,"CancelBuild","Cancel",w-118,y+51,108,42,function() h.close() end)
  end
  local by=H-57
  btn(base,"Journal","Journal",9,by,narrow and 45 or 119,48,function() tab("Journal") end,false,nil,narrow)
  local endW=narrow and 103 or 147
  btn(base,"End",mine and "End turn" or "Waiting",w-endW-9,by,endW,48,mine and function() a.act("End") end or nil,mine and (not guided or lesson[pos][1]=="End"))
  local left=narrow and 62 or 136 local mid=w-left-endW-17
  local receipt=box(base,"Report",left,by,mid,48,"0E2130",8) receipt.BackgroundTransparency=.08
  local hint=guided and lesson[pos][2] or notice~="" and notice or h.message or (mine and s.log or (s.rival or "Rival").." is moving")
  local pad=guided and not narrow and 103 or 0
  if pad>0 then label(receipt,"Step","MIRA   "..pos.." / "..#lesson,6,0,98,48,13,mint) end
  talk=label(receipt,"Status",hint,pad+6,1,mid-pad-12,46,16,white)
  if h.reward then
   local pop=label(base,"Pop",h.reward,w/2-88,H-100,176,34,17,gold)
   pop.BackgroundTransparency=.1 pop.BackgroundColor3=hex("13343D") pop.ZIndex=7
   if not c.pref.still then game:GetService("TweenService"):Create(pop,TweenInfo.new(.7),{Position=pop.Position-off(0,18)}):Play() end
   game:GetService("Debris"):AddItem(pop,1.3) h.reward=nil
  end
  local id=tostring(selected) local u=s.units[id] local site=s.sites[id] local town=s.cities[id]
  local rows={} local heading=h.page local subtitle="" local portrait
  local function row(name,title,detail,fn,pic,hot)
   table.insert(rows,{name,title,detail,fn,pic,hot})
  end
  local function show(i,kind)
   h.page=kind or "Inspect" h.message=nil a.pick(i)
  end
  if h.page=="Tasks" then
   heading="Tasks  ·  "..#tasks.." ready"
   subtitle=#tasks>0 and "Tap a card to act" or mine and "End turn to refresh" or "Waiting for your turn"
   for _,t in tasks do
    row("Task"..t[6]..t[2],t[3],t[4],function()
     if t[6]=="research" then a.tech(t[7])
     elseif t[6]=="build" then
      h.page="" h.placing=t[7] h.message="Place "..t[7].." on a gold square"
      a.build(t[8])
     elseif t[6]=="train" then h.train=t[7] show(t[8])
     else show(t[2]) end
    end,t[5])
   end
  elseif h.page=="Automation" then
   heading="Automatic actions"
   subtitle="Updates on your turn"
   for _,item in {{"autoCollect","Auto-collect","Fill storage as goods arrive","Granary"},{"autoResearch","Auto-research","One study per turn · Keep 4 gold","Waylight"}} do
    row(item[1],item[2].." · "..(s[item[1]] and "On" or "Off"),item[3],mine and function() a.act("Assist",nil,item[1]) end or nil,item[4])
   end
  elseif h.page=="Journal" then
   subtitle="Latest orders first"
   for i,event in h.feed do row("Event"..i,event[2],"Turn "..event[1],nil,"Haven2") end
  elseif h.page=="Orders" then
   subtitle=s.tribe.."  ·  "..s.r.Size.." × "..s.r.Size
   row("Tech","Research",s.gold.." gold available",a.tech,"Waylight",true)
   row("Ready","Next troop","Move or attack",next(s.options) and a.ready or nil,"SunwardGuard")
   row("Home","Palace","Return home",function() show(s.home) end,"Aureole")
   row("Map","World map","Find villages",a.map)
  elseif h.page=="Guide" then
   heading="Field guide" subtitle="Open New game for Dominion practice"
   row("Tasks","See tasks","Supplies collect each turn",function() tab("Tasks") end,"Aurum1")
   row("Ready","Move a troop","Blue moves · Crossed attacks",a.ready,"SunwardGuard")
   row("Map","Take a palace","Break it, then occupy the ruins",a.map,"Aureole")
   row("Tech","Spend gold","Unlock new troops",a.tech,"Waylight")
  elseif h.page=="Inspect" and selected then
   if u then
    local t=F.types[u.kind]
    local atk,reach,steps=F.stats(u,u.k==s.k and s.tech or {})
    heading=u.kind.."  ·  "..u.hp.."/"..(u.maxHp or t[1]).." HP"
    subtitle=atk.." attack  ·  "..reach.." range  ·  "..steps.." move"
    portrait=t[6]
    if mine and u.k==s.k and not u.spent then
     local prompt=not s.options[id] and "No target in reach" or u.moved and "Attack remaining" or u.attacked and "Move remaining" or u.fresh and "Move and attack" or "Move or attack"
     row("Ready",prompt,"Blue moves · Crossed attacks",function() tab("Inspect") end,t[6])
     if u.hp<(u.maxHp or t[1]) then row("Shelter","Heal up to 4 HP",s.food>0 and "Spend 1 food" or s.wood>0 and "Spend 1 wood" or "Gather food or wood first",
      (s.food>0 or s.wood>0) and function() a.act("Fortify",selected) end or nil,"TerraceFarm") end
    else subtitle..=u.k==s.k and "  ·  Resting" or "  ·  Rival" end
   elseif not site then
    heading=F.cell(s,selected) or "Clouds"
    subtitle="Select a troop to travel"
    row("Ready","Next troop","Show movement range",next(s.options) and a.ready or nil,"SunwardGuard")
   end
   if site then
    local k=site.kind local def=F.yards[k] local resource,amount=F.yield(site,s.tech)
    local name=def[1]
    if not u then
     heading=name.."  ·  Lv. "..site.level portrait=model(site)
     local effect=resource and "+"..amount.." "..resource.." / turn" or k=="Barracks" and "Move + attack on hire" or k=="Study" and "Save "..(site.level-1).." G per study" or k=="Palace" and "Protect this village" or "Heal "..(3+site.level).." HP nearby"
     if k=="Granary" then effect=#fullItems>0 and "Storage full" or "Upgrades raise all caps" end
     if site.owner~=s.k then effect=site.hp==0 and (town and "Move here to claim" or "Ruins") or "Strike from next tile" end
     subtitle=site.hp.."/"..F.maxHP(site).." HP · "..effect
    end
    if site.owner==s.k then
     local tech=F.upgradeNeed(site)
     local cost,need=payment(s,site.level)
     local locked=tech and not s.tech[tech]
     local function improve()
      if locked then a.tech(tech)
      elseif need then h.message="Short "..need.." · Check your producers" h.page="Tasks" a.draw()
      else a.act("Upgrade",selected) end
     end
     if site.hp==0 then
      row("Upgrade","Upgrade unavailable",town and "Defend the ruins" or "Rebuild for 3 gold",nil,model(site))
      if not town then row("Repair","Rebuild",s.gold<3 and "Short "..(3-s.gold).." gold" or "3 gold",mine and s.gold>=3 and function() a.act("Repair",selected) end or nil,model(site)) end
     elseif not canRaise(site) then row("Upgrade","Upgrade · Max level","Level 3 reached",nil,model(site))
     else
      row("Upgrade","Upgrade "..name.." · "..(site.level+1),locked and "Research "..F.tech[tech][2].." ›" or need and "Short "..need or cost,mine and improve or nil,model(site),not locked and not need)
     end
     if site.hp>0 and resource then
      local full=s[resource]>=F.capacity(resource,s.count,s.extra)
      if full and storage and storage~=selected then row("Storage","Storage full · Upgrade",resource.." · "..site.stock.." waiting",function() show(storage) end,"Granary") end
      row("Collect",site.stock>0 and "Claim "..site.stock.." "..resource or s.autoCollect and "Auto-collect on" or "Empty",full and "Free up "..resource.." storage" or "+"..amount.." "..resource.." per turn",
       mine and site.stock>0 and not full and function() a.act("Collect",selected) end or nil,model(site))
     end
     if k=="Study" or k=="Palace" then row("Tech","Research",s.gold.." gold available",a.tech,"Waylight") end
     if k=="Barracks" and site.hp>0 then
      for _,kind in F.roster do
       local troop=F.types[kind] local price=troop[5] local tier=troop[7]
       local hit=F.stats({kind=kind},s.tech) local hp=troop[1]+(s.tech.Mail and 3 or 0)
       local lock=site.level<tier local paid=s.gold>=price or s.diamonds>=1
       local why=lock and "Locked · Upgrade base to Lv. "..tier or not site.exit and "Clear a tile next to the base" or s.gold>=price and price.." gold" or paid and "1 diamond" or "Short "..(price-s.gold).." gold or 1 diamond"
       local fn=not lock and site.exit and paid and function() a.act("Recruit",selected,kind) end or nil
       row(kind,kind.." · "..hp.." HP · "..hit.." ATK",why,mine and fn or nil,troop[6],h.train==kind and fn~=nil)
      end
     end
    end
   end
  end
  if heading~="" then
   h.train=nil
   local pw=math.min(302,w-18)
   local maxH=narrow and math.min(H*.42,H-y-132) or H-y-115
   local ph=math.min(352,math.max(120,maxH),81+61*#rows)
   local p=plate(base,"Card",narrow and (w-pw)/2 or w-pw-9,narrow and by-ph-9 or y+53+(maxH-ph)*.5,pw,ph)
   p.Active=true
   local inset=portrait and 63 or 15
   if portrait then W.portrait(p,portrait,11,11,44) end
   label(p,"Heading",heading,inset,9,pw-inset-54,25,18,gold,true)
   label(p,"Detail",subtitle,inset,35,pw-inset-50,23,13,muted,true)
   btn(p,"Close","Close",pw-47,10,37,37,function() h.page="" a.draw() end,false,nil,true)
   local list=box(p,"Feed",8,64,pw-16,math.max(1,ph-72),nil,nil,"ScrollingFrame")
   list.CanvasSize=off(0,#rows*61+3) list.ScrollBarThickness=4 list.ScrollBarImageColor3=hex(mint)
   list.ScrollingDirection=Enum.ScrollingDirection.Y
   for j,t in rows do
    local b=btn(list,t[1],t[2],3,2+61*(j-1),pw-26,54,t[4],t[6],t[5])
    local cap=b.Caption local x=cap.Position.X.Offset
    cap.Position=off(x,4) cap.Size=off(pw-39-x,24) cap.UITextSizeConstraint.MaxTextSize=15
    label(b,"Detail",t[3],x,27,pw-39-x,21,13,t[6] and "5C3214" or muted,true)
   end
  end
  return timer
 end
 function h.isGuided() return guided end
 function h.pendingDrill() return guided and pos==10 end
 return h
end
