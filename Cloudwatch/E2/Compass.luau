local rs=script.Parent
local Sky=require(rs.Skyline)
local F=require(rs.Fronts)
local W=require(rs.Wayfinder)
local L=require(rs.League)
local Audio=require(rs.CloudAudio)
local run=game:GetService("RunService")
local gs=game:GetService("GuiService")
local input=game:GetService("UserInputService")
local tween=game:GetService("TweenService")
local off,hex=UDim2.fromOffset,Color3.fromHex
local ink="0D2031" local cream="FFF4D9" local gold="FFCF7C" local mint="86EDDD" local faint="B3CDDB"
local function box(parent,id,x,y,w,h,c,r,kind)
 local f=Instance.new(kind or "Frame")
 f.Name=id f.Position=off(x,y) f.Size=off(w,h)
 f.BorderSizePixel=0 f.BackgroundTransparency=c and 0 or 1 f.BackgroundColor3=hex(c or ink)
 if r then Instance.new("UICorner",f).CornerRadius=UDim.new(0,r) end
 f.Parent=parent return f
end
local function label(parent,id,str,x,y,w,h,sz,color,left)
 local l=box(parent,id,x,y,w,h,nil,nil,"TextLabel")
 l.Font=Enum.Font.GothamBold l.TextColor3=hex(color or cream) l.Text=str l.TextScaled=true
 l.TextXAlignment=left and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center
 local lim=Instance.new("UITextSizeConstraint",l) lim.MaxTextSize=sz lim.MinTextSize=8
 return l
end
local function edge(f,col,thick)
 local s=Instance.new("UIStroke",f) s.Thickness=thick or 1 s.Color=hex(col) s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
 return s
end
local function fade(f,c1,c2,angle)
 local d=Instance.new("UIGradient",f) d.Color=ColorSequence.new(hex(c1),hex(c2)) d.Rotation=angle or 90 return d
end
local function plate(parent,id,x,y,w,h)
 local b=box(parent,id,x,y,w,h,"FFFFFF",9)
 b.BackgroundTransparency=.06 edge(b,"B88A50",1.4) fade(b,"1D3B49","091828")
 for _,dx in {6,w-11} do for _,dy in {6,h-11} do box(b,"Stud",dx,dy,5,5,"F2BF76",1).Rotation=45 end end
 return b
end
local function move(o,d,props)
 local t=tween:Create(o,TweenInfo.new(d,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),props) t:Play()
end
return function(ui,resume)
 local pref=ui.pref
 local gui=Instance.new("ScreenGui")
 gui.Name="Skyport" gui.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets gui.ResetOnSpawn=false
 gui.DisplayOrder=52 gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
 gui.Parent=game.Players.LocalPlayer.PlayerGui
 local base=box(gui,"Canvas",0,0,1,1)
 local scale=Instance.new("UIScale",base)
 local size=gui.AbsoluteSize
 local ctx={owner=ui,pref=pref,gui=gui,base=base,box=box,label=label,edge=edge,plate=plate}
 local links,buttons={},{}
 local function bind(s,f) table.insert(links,s:Connect(f)) end
 ctx.bind=bind
 local rpc=rs:WaitForChild("SkyHarbour",12)
 local function request(op,param)
  if not rpc then return {error="Server unavailable."} end
  for _=1,4 do
   local ok,v=pcall(function() return rpc:InvokeServer(op,param) end)
   if not ok or not v then break end
   if not v.retry then return v end
   task.wait(.14)
  end
  return {error="Connection interrupted. Retry."}
 end
 ctx.request=request
 local function btn(parent,id,str,x,y,w,h,fn,hot,picture,iconOnly)
  local b=box(parent,id,x,y,w,h,"FFFFFF",6,"TextButton")
  b.Text="" b.AutoButtonColor=false b.Selectable=fn~=nil
  local rim=edge(b,hot and "FFE3A4" or "637E85",1.25)
  local gl=fade(b,hot and "FFE19A" or "315164",hot and "D88B38" or "142838")
  local cap=label(b,"Caption",str,8,2,w-16,h-4,math.min(18,math.floor(h*.43)),hot and "261D1A" or cream)
  W.button(b,id,w,h,hot,fn~=nil,picture,iconOnly)
  if not fn then cap.TextColor3=hex("8B9FA6") return b end
  local z=Instance.new("UIScale",b)
  local function focus(on,pressed)
   rim.Color=hex(on and mint or hot and "FFE3A4" or "637E85") rim.Thickness=on and 2.5 or 1.25
   if not pref.still then
    move(z,.14,{Scale=pressed and .972 or on and (id=="Continue" and 1.04 or 1.015) or 1})
    move(gl,.17,{Offset=Vector2.new(0,on and .22 or 0)})
   end
  end
  b.MouseEnter:Connect(function() focus(true) end)
  b.SelectionGained:Connect(function() focus(true) end)
  b.SelectionLost:Connect(function() focus(false) end)
  b.MouseLeave:Connect(function() focus(false) end)
  b.MouseButton1Down:Connect(function() focus(true,true) end)
  b.MouseButton1Up:Connect(function() focus(true) end)
  b.Activated:Connect(function()
   if ctx.busy or not b.Parent then return end
   if ctx.guard and not ctx.guard(b) then return end
   Audio.cue(hot and "Latch" or "Select",hot and .86 or .72)
   fn()
  end)
  table.insert(buttons,b)
  return b
 end
 ctx.btn=btn
 local function clear()
  buttons={} gs.SelectedObject=nil
  for _,child in base:GetChildren() do if child~=scale then child:Destroy() end end
 end
 ctx.clear=clear
 local function focus(id)
  if input.PreferredInput~=Enum.PreferredInput.Gamepad and not ctx.keys then return end
  local item=id and base:FindFirstChild(id,true)
  gs.SelectedObject=item and item:IsA("GuiButton") and item or buttons[1]
 end
 ctx.focus=focus
 local function measure()
  size=gui.AbsoluteSize
  local s=math.min(size.X/374,size.Y/518,1.55)
  if pref.large then s=math.min(size.X/374,size.Y/518,s*1.16) end
  scale.Scale=math.max(.35,math.min(s,(pref.large and 1.24 or 1)*math.max(.88,size.Y/790)))
  ctx.w=math.floor(size.X/scale.Scale) ctx.h=math.floor(size.Y/scale.Scale)
 end
 measure()
 local lastInput=os.clock()
 local idleNudge=false
 local page="Home" local rules={} local season local message="" local mode,tab="Dominion",1
 local scene,draw,open,exit
 local function active() return gui.Parent~=nil end
 local function reveal(f,delay)
  if pref.still or pref.static or ctx.introDone then return end
  local pos=f.Position f.Position=pos-off(28,0)
  local t=f.BackgroundTransparency f.BackgroundTransparency=1
  local labels={}
  for _,c in f:GetDescendants() do if c:IsA("TextLabel") then labels[c]=true c.TextTransparency=1 end end
  f.Visible=false
  task.delay(delay,function()
   if not f.Parent then return end
   f.Visible=true move(f,.44,{Position=pos,BackgroundTransparency=t})
   for c in labels do if c.Parent then move(c,.32,{TextTransparency=0}) end end
  end)
 end
 local function skip()
  ctx.introDone=true scene.skip() draw()
 end
 exit=function(where)
  if ctx.busy then return end
  ctx.busy=true
  if not pref.still and not pref.static and where~="Lesson" then
   local w=box(base,"Veil",0,0,ctx.w,ctx.h,ink) w.BackgroundTransparency=1
   move(w,.26,{BackgroundTransparency=.15})
   for j=1,13 do scene.exit=j/13 task.wait(.016) end
  end
  for _,c in links do c:Disconnect() end
  gs.SelectedObject=nil scene.destroy() gui:Destroy()
  Audio.modal(false) Audio.ceremony(false)
  resume(where)
 end
 local function fetch()
  task.spawn(function()
   local data=request("League")
   if not active() then return end
   if data.tier then
    local stamp=table.concat({data.score,data.rank or 0,data.crates or 0,data.laurels or 0},"/")
    if ui.lastStandings and ui.lastStandings~=stamp and page~="League" then ui.newStanding=true end
    ui.lastStandings=stamp
    season=data
    scene.reward(data.peak)
    if page=="Home" and base:FindFirstChild("Rank") then ctx.rank() elseif page=="League" then draw() end
   else message=data.error or "Standings unavailable." if page=="League" then draw() end end
  end)
 end
 local function begin()
  ctx.busy=true message=""
  rules.lesson=ctx.practice or (not ui.dominionSeen and not pref.skip and not pref.paused)
  local a=request("Start",rules)
  ctx.busy=false
  if a.error or a.closed then message=a.error or "Match closed" draw() return end
  page="Battle" gui:SetAttribute("Page",page)
  scene.battle=true scene.root.Parent=nil
  Audio.modal(false) Audio.ceremony(false)
  ctx.battle=require(rs.AtlasDesk)(ctx,a,function()
   ctx.battle=nil scene.root.Parent=workspace scene.battle=false
   Audio.ceremony(true) Audio.danger(false)
   open("Home") fetch()
  end)
 end
 local function preset(m)
  mode=m tab=1 ctx.practice=false
  rules=F.rules(mode,{Size=15,Turns=m=="Sandbox" and 100 or 75,Bots=2})
  open("Rules")
 end
 local function back()
  if ctx.busy then return end
  if page=="Battle" then if ctx.battle then ctx.battle.back() end return end
  if page=="Home" then skip() else open(page=="Rules" and "Play" or "Home") end
 end
 local previous
 open=function(where)
  ctx.introDone=true scene.skip()
  previous=page page=where tab=1 message="" draw()
 end
 draw=function(item)
  if not active() then return end
  measure()
  if page=="Battle" then if ctx.battle then ctx.battle.draw(item) end return end
  clear()
  local w,h=ctx.w,ctx.h
  local tall=w<h
  local x=tall and math.floor((w-332)/2) or math.floor(math.clamp(w*.055,22,112))
  local cw=tall and 332 or math.clamp(w*.32,304,418)
  local deep=page~="Home"
  gui:SetAttribute("Page",page) scene.deep=deep Audio.modal(deep)
  local pad=game.GuiService:GetGuiInset().Y/scale.Scale
  local scrim=box(base,"Scrim",0,-pad,w,h+pad,"071827")
  scrim.BackgroundTransparency=deep and .46 or .09
  if not deep then
   local grad=Instance.new("UIGradient",scrim) grad.Rotation=tall and 90 or 0
   grad.Transparency=tall and NumberSequence.new({NumberSequenceKeypoint.new(0,.24),NumberSequenceKeypoint.new(.3,.99),NumberSequenceKeypoint.new(1,.12)})
    or NumberSequence.new({NumberSequenceKeypoint.new(0,.02),NumberSequenceKeypoint.new(.25,.21),NumberSequenceKeypoint.new(.55,1),NumberSequenceKeypoint.new(1,1)})
   local y=tall and 10 or math.max(20,math.floor((h-458)*.44))
   local title=box(base,"Masthead",x,y,cw,102)
   label(title,"Overline","T R I B E S    O F",0,0,cw,24,14,gold)
   local name=label(title,"Name","CLOUDMARCH",0,22,cw,55,52,cream) name.Font=Enum.Font.Bodoni
   for j=0,1 do box(title,"Rule",j*(cw*.5+19),83,cw*.5-19,1,"C29155") end
   box(title,"Jewel",cw/2-6,77,12,12,gold,1).Rotation=45
   reveal(title,.12)
   local complete=ui.s.era==2 and ui.s.battle.result=="Victory"
   local sy=tall and h-280 or y+112
   local rail=plate(base,"Navigation",x,sy,cw,198)
   local function link(id,caption,dy,height,action,hot,n)
    local button=btn(rail,id,caption,14,dy,cw-28,height,action,hot)
    reveal(button,.17+.08*n)
    return button
   end
   local island=complete and 3 or ui.s.era or 1
   local turn=complete and 1 or ui.s.turn
   local main=link("Continue","Continue · Island "..island,14,59,function() exit("Lesson") end,true,1)
   main.Caption.Size-=off(70,0)
   local badge=box(main,"Checkpoint",cw-114,15,74,29,"69431E",6)
   label(badge,"Turn","Turn "..turn,3,0,68,29,14,cream)
   link("Play","New game",82,46,function() open("Play") end,false,2)
   link("Campaign","Campaign",137,46,function() open("Campaign") end,false,3)
   local fx=tall and x+(cw-108)/2 or 24
   for j,id in {"Settings","Credits"} do
    local b=btn(base,id,id,fx+58*(j-1),h-64,50,48,function() open(id) end,false,nil,true)
    local tip=label(b,"Tooltip",id,-12,-28,78,23,13,cream)
    tip.BackgroundColor3=hex(ink) tip.BackgroundTransparency=.08 tip.Visible=false
    b.MouseEnter:Connect(function() tip.Visible=true end)
    b.MouseLeave:Connect(function() tip.Visible=false end)
    b.SelectionGained:Connect(function() tip.Visible=true end)
    b.SelectionLost:Connect(function() tip.Visible=false end)
    reveal(b,.46)
   end
   local rank=btn(base,"Rank","",tall and (w-282)/2 or w-305,tall and 107 or 20,282,81,function()
    ui.newStanding=false open("League") fetch()
   end)
   function ctx.rank()
    if not rank.Parent then return end
    for _,v in rank:GetChildren() do if v:IsA("GuiObject") then v:Destroy() end end
    local tier=season and season.tier or 1
    local name=season and L.tiers[tier][1].."  "..season.division or "Leagues"
    Sky.emblem(box(rank,"Medallion",4,4,70,70),tier)
    label(rank,"League",name,76,6,192,26,18,gold,true)
    local hint="View standings" local progress=0
    if season then
     local score=season.score
     hint=score.." rating  ·  Top 500" progress=1
     if tier<8 and score<4000 then
      local low=L.tiers[tier][2] local span=L.tiers[tier+1][2]-low
      local j=math.floor(3*(score-low)/span)
      local nextScore=low+math.ceil((j+1)*span/3)
      local start=low+math.ceil(j*span/3)
      local nextRank=j==2 and L.tiers[tier+1][1] or L.tiers[tier][1]..(j==0 and " II" or " I")
      hint=score.." / "..nextScore.."   ·   "..nextRank
      progress=(score-start)/(nextScore-start)
     elseif tier==7 then hint=score.."  ·  Reach top 500" end
    end
    label(rank,"Rating",hint,76,32,192,24,14,cream,true)
    local track=box(rank,"Progress",76,61,187,6,"091827",4)
    if progress>0 then box(track,"Fill",0,0,187*progress,6,mint,4) end
    if ui.newStanding then box(rank,"Update",258,11,10,10,mint,6) end
   end
   ctx.rank()
   lastInput=os.clock() idleNudge=false
   if not ctx.introDone and not pref.still and not pref.static then
    local sk=btn(base,"Skip","Skip intro",w-134,h-49,119,38,skip)
    task.delay(2.3,function() if sk.Parent then sk:Destroy() ctx.introDone=true end end)
   end

  else
   local width=math.min(w-24,(page=="Rules" or page=="League") and 660 or 490)
   local height=page=="Credits" and 156 or math.min(h-18,592)
   local p=plate(base,"Sheet",(w-width)/2,(h-height)/2,width,height)
   label(p,"Section",({Rules=mode,League="Season leagues",Play="Choose a mode",Campaign="Island campaign",Credits="",Settings="Settings"})[page],14,11,width-28,38,27,gold)
   local function row(n,id,name,fn,hot)
    local bh=(height-144)/6
    return btn(p,id,name,23,60+bh*(n-1),width-46,bh-7,fn,hot)
   end
   if page=="Play" then
    local entries={{"Dominion","Dominion","Explore, research and conquer · AI or ranked duel",function() preset("Dominion") end},{"Sandbox","Sandbox","15–60 tiles across · conquest or defense",function() preset("Sandbox") end}}
    for j,t in entries do
     local z=row(j*2-1,t[1],t[2],t[4],j==1)
     label(p,"Guide",t[3],10,z.Position.Y.Offset+z.Size.Y.Offset+5,width-20,28,15,faint)
    end
    local b=row(5,"Lesson","Dominion practice",function()
     preset("Dominion") ctx.practice=true rules.Clock=0 begin()
    end)
    label(p,"Guide","Guided AI match · Your island stays saved",8,b.Position.Y.Offset+b.Size.Y.Offset+5,width-16,28,15,faint)
   elseif page=="Campaign" then
    for j,s in {{"Lesson","Return to island"},{"More","Orders"},{"Overview","Map"},{"Research","Research"},{"Eras","Island route"},{"Legacy","Classic expedition"}} do
     row(j,s[1],s[2],function() exit(s[1]) end,j==1)
    end
   elseif page=="Settings" then
    for j,opt in {{"still","Reduced motion"},{"static","Static backdrop"},{"simple","Low graphics"},{"large","Larger type"},{"musicOff","Music",true},{"sfxOff","Effects",true}} do
     local id=opt[1] local yes=(pref[id]==true)~=(opt[3]==true)
     row(j,id,opt[2].."    ·    "..(yes and "On" or "Off"),function()
      pref[id]=not pref[id] ui:settings() draw(id)
     end,yes)
    end
   elseif page=="Credits" then
    label(p,"Attribution","UNKN0WN_7964",12,22,width-24,60,31,gold)
   elseif page=="Rules" then
    local custom=mode=="Sandbox"
    local duel=rules.Opponents=="PvP" and not custom
    local pages=custom and 3 or 1
    local bh=(height-194)/6
    for i=(tab-1)*6+1,math.min(tab*6,custom and 16 or 8) do
     local o=F.options[i] local key=o[1] local k=(i-1)%6
     local enabled=not (not custom and i==3 or duel and key~="Opponents" and key~="Size" or rules.Opponents=="PvP" and (i==5 or i==6))
     local value=rules[key]
     local display=i==8 and (value==0 and "Unlimited" or value.." sec") or i==16 and value==0 and "Random" or i==2 and F.presets[value].name.."  ·  "..value.." × "..value or value
     local function cycle()
      local j=table.find(o,value) or 1
      j=j==#o and 2 or j+1
      rules[key]=o[j]
      if key=="Opponents" and o[j]=="AI" then rules.Bots=1 end
      rules=F.rules(mode,rules) draw(key)
     end
     label(p,"Key"..key,key,23,56+k*bh,width*.38,bh-6,16,faint,true)
     btn(p,key,tostring(display),width*.43,56+k*bh,width*.57-23,bh-6,enabled and cycle or nil)
    end
    if custom then btn(p,"Next","Rules   "..tab.." / 3     ›",23,height-132,width-46,38,function() tab=tab%pages+1 draw("Next") end)
    else
     local function clock(key,o,title)
      local function cycle() local j=table.find(o,rules[key]) rules[key]=o[j==#o and 2 or j+1] draw(key) end
      local a=key=="Turns"
      btn(p,key,title, a and 23 or width*.5+3,height-132,width*.5-26,38,not duel and cycle or nil)
     end
     clock("Turns",F.options[7],rules.Turns.." turns")
     clock("Clock",F.options[8],rules.Clock==0 and "No timer" or rules.Clock.."s / turn")
    end
    label(p,"Hint",message~="" and message or duel and "Ranked duel · Match the same size in this server" or rules.Opponents=="PvP" and "Unranked · match the same rules in this server" or rules.Objective.."   ·   "..F.presets[rules.Size].villages.." villages   ·   "..rules.Turns.." turns   ·   Unranked",10,height-92,width-20,25,13,mint)
    btn(p,"Start",rules.Opponents=="PvP" and "Find player" or "Start match",width*.42,height-61,width*.58-19,45,begin,true)
   elseif page=="League" then
    for j,t in {"Ranks","Top 10","Rewards"} do btn(p,"Tab"..j,t,17+(j-1)*(width-29)/3,53,(width-29)/3-5,37,function() tab=j draw("Tab"..j) end,j==tab) end
    local a=season
    local line=a and (a.score.." rating  ·  "..a.wins.." wins  ·  "..(a.rank and "#"..a.rank.." global" or "Outside top 500")) or message~="" and message or "Checking ratings…"
    label(p,"You",line,14,93,width-28,25,15,mint)
    local ht=(height-194)/(tab==2 and 10 or 8)
    if tab==2 then
     local rows=a and a.top
     if not rows or #rows==0 then label(p,"Empty",rows and "No ranked duels yet." or "Standings unavailable.",15,175,width-30,42,17,cream) end
     for i,r in rows or {} do label(p,"Row"..i,"#"..i.."     "..r[2].."      "..r[3],20,118+(i-1)*ht,width-40,ht,16,gold) end
    else
     for i,d in L.tiers do
      local y=119+(i-1)*ht
      Sky.emblem(box(p,"Seal"..i,17,y,ht,ht),i)
      label(p,"Tier"..i,d[1],ht+22,y,width*.26,ht,16,d[3],true)
      local term=tab==3 and d[4] or i==8 and "4,000+  ·  Top 500" or d[2].." – "..(L.tiers[i+1][2]-1).."    III / II / I"
      label(p,"Info"..i,term,ht+22+width*.27,y,width*.73-ht-39,ht,14,a and a.peak>=i and cream or faint)
     end
    end
    if a then label(p,"Earnings",a.gold.." gold · "..a.wood.." wood · "..a.crates.." crates · "..a.laurels.." laurels",width*.39,height-58,width*.58,39,13,faint) end
   end
   btn(p,"Back","Back",19,height-61,width*.35,45,back)
  end
  focus(item)
 end
 bind(run.Heartbeat,function()
  if page~="Home" or pref.still or pref.static then return end
  local rail=base:FindFirstChild("Navigation") local b=rail and rail:FindFirstChild("Continue")
  if not b or not b.Visible then return end
  local t=os.clock()-lastInput
  b.UIStroke.Transparency=.22+.18*math.sin(t*2.2)
  if t>9 and not idleNudge then
   idleNudge=true
   move(b.UIScale,.18,{Scale=1.035})
   task.delay(.2,function() if b.Parent then move(b.UIScale,.37,{Scale=1}) end end)
  end
 end)
 bind(input.InputBegan,function(i,consumed)
  lastInput=os.clock()
  if not scene or input:GetFocusedTextBox() or ctx.busy then return end
  local k=i.KeyCode.Name
  if k=="ButtonB" or k=="Backspace" then back() return end
  if consumed then return end
  if k=="Space" and page=="Home" and not ctx.introDone then skip() return end
  if k=="Up" or k=="Down" or k=="Tab" then
   ctx.keys=true
   local live={} for _,b in buttons do if b.Parent and b.Visible and b:IsDescendantOf(gui) then table.insert(live,b) end end
   if #live>0 then gs.SelectedObject=live[((table.find(live,gs.SelectedObject) or 0)+(k=="Up" and -2 or 0))%#live+1] end
  end
 end)
 bind(input:GetPropertyChangedSignal("PreferredInput"),function() if active() then focus() end end)
 bind(gui:GetPropertyChangedSignal("AbsoluteSize"),function()
  if not scene or ctx.busy then return end
  task.defer(function() if active() then draw() end end)
 end)
 Audio.industry(nil,nil,0,1) Audio.focus(3) Audio.ceremony(true) Audio.danger(false)
 scene=Sky.open(ui)
 if not active() then scene.destroy() return end
 draw() fetch()
end
