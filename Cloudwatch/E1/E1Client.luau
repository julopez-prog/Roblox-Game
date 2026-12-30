-- E1 | Sunward, Saffron. Figma's Production card uses dark surfaces, an amber primary and 48px controls.
local rs=game:GetService("ReplicatedStorage")
local players=game:GetService("Players")
local input=game:GetService("UserInputService")
local remote=rs:WaitForChild("SaffronOrders")
local Rules=require(rs:WaitForChild("Settlement"))
local Audio=require(rs:WaitForChild("CloudAudio"))
local View=require(rs:WaitForChild("SaffronView"))
local T=require(rs:WaitForChild("Tokens"))
local off,hex,vec=UDim2.fromOffset,Color3.fromHex,Vector2.new
local navy,card,tile,white,muted,yellow,sun,ink,mint=T.Surface,T.Panel,T.Tile,T.Text,T.Muted,T.Stars,T.Sun,T.Ink,"79E4CB"
local function make(k,p,name)
 local a=Instance.new(k) a.Name=name
 if a:IsA("GuiObject") then a.BorderSizePixel=0 a.BackgroundTransparency=1 end
 a.Parent=p return a
end
local function bounds(o,x,y,w,h)
 o.Position=off(math.round(x),math.round(y)) o.Size=off(math.round(w),math.round(h))
end
local function skin(o,c,r)
 o.BackgroundColor3=hex(c) o.BackgroundTransparency=0
 if r then make("UICorner",o,"Radius").CornerRadius=UDim.new(0,r) end
 return o
end
local function txt(p,name,t,sz,c,left,kind)
 local o=make(kind or "TextLabel",p,name)
 o.Text=t o.TextColor3=hex(c) o.TextSize=sz o.Font=Enum.Font.GothamBold o.TextWrapped=true
 if left then o.TextXAlignment=Enum.TextXAlignment.Left end
 return o
end
local function stroke(o,c,n)
 local l=make("UIStroke",o,"Edge") l.Color=hex(c) l.Thickness=n l.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
 return l
end
local function start()
 local pg=players.LocalPlayer:WaitForChild("PlayerGui")
 game:GetService("GuiService").TouchControlsEnabled=false
 pcall(function() game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false) end)
 local gui=make("ScreenGui",pg,"Saffron")
 gui.ScreenInsets=Enum.ScreenInsets.None gui.DisplayOrder=18 gui.ResetOnSpawn=false gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
 local bg=skin(make("Frame",gui,"Sky"),"FFFFFF")
 bg.Size=UDim2.fromScale(1,1)
 local grad=make("UIGradient",bg,"Dawn")
 grad.Rotation=76 grad.Color=ColorSequence.new(hex("162941"),hex("6793AA"))
 local view=make("ViewportFrame",gui,"Village")
 view.Size=UDim2.fromScale(1,1) view.Active=true view.ClipsDescendants=true
 local pins=make("Frame",gui,"Places") pins.ClipsDescendants=true
 local mask=skin(make("Frame",gui,"Treasury"),navy,14)
 local turn=txt(mask,"Turn","",15,white)
 local gold=txt(mask,"Gold","",15,yellow)
 local wood=txt(mask,"Wood","",15,"FFC48C")
 local stone=txt(mask,"Stone","",15,muted)
 local panel=skin(make("Frame",gui,"Orders"),card,18)
 stroke(panel,"445777",1)
 local status=txt(panel,"Eyebrow","",12,mint,true)
 local title=txt(panel,"Title","",25,white,true)
 local body=txt(panel,"Details","",15,muted,true) body.Font=Enum.Font.GothamMedium
 local grid=make("Frame",panel,"Actions")
 local scene=View.new(view)
 local mode,selected,s,saveMode,busy,warning="Load",nil,Rules.new(),"",true,nil
 local historyIndex,previous=1,"Home"
 local classic=Instance.new("BindableEvent")
 local layout,show,order,selectSite,locate,redraw,placePins
 local links={}
 local function connect(signal,f) table.insert(links,signal:Connect(f)) end
 local function button(p,id,t,f,primary)
  local b=skin(txt(p,id,t,15,primary and ink or white,false,"TextButton"),primary and yellow or tile,11)
  b.Activated:Connect(function()
   if busy or (mode=="Error" and p~=grid) or (mode=="Resume" and p==mask) then return end
   Audio.cue("Select") f()
  end)
  return b
 end
 local function center()
  scene.center=Vector2.zero scene.zoom=1 scene:layout() placePins()
 end
 local function zoom(d)
  scene.zoom=math.clamp(scene.zoom*d,.78,2.1) scene:layout() placePins()
 end
 local home=button(gui,"Home","Home",center)
 local plus=button(gui,"ZoomIn","+",function() zoom(1.2) end)
 local minus=button(gui,"ZoomOut","–",function() zoom(1/1.2) end)
 local menu=button(mask,"Menu","Menu",function()
  if mode=="Menu" then show(previous) else previous=mode show("Menu") end
 end)
 local tags={}
 local function pinName(k)
  if k=="Palace" then return "Palace"
  elseif k=="Worker" then return "Worker"
  elseif k=="Gate" then return s.tracks and "! Gate" or "Gate"
  elseif k=="Yard" then return s.store and "Store" or "Build"
  elseif k=="Mine" then return "Pit  "..s.pit end
  return k
 end
 for _,k in {"Palace","Grove","Gate","Mine","Yard","Worker"} do
  local t=skin(txt(pins,k,"",12,white),navy,8)
  stroke(t,"58768B",1.4) t.BackgroundTransparency=.08
  tags[k]=t
 end
 local desktop,small,w,h,cw,ch=false,false,0,0,0,0
 function placePins()
  local sz=view.AbsoluteSize
  local used={}
  for _,k in {"Palace","Grove","Mine","Worker","Yard","Gate"} do
   local t=tags[k] local point=scene:screen(k)
   local active=k==(selected or "Palace")
   local width=k=="Worker" and 66 or k=="Palace" and 64 or 56
   local x=math.clamp(point.X-width/2,2,math.max(2,sz.X-width-2))
   local y=point.Y+((k=="Worker" or k=="Yard" or k=="Gate") and 16 or -40)
   t.Visible=(k~="Worker" or s.worker~="") and point.X>=0 and point.X<=sz.X and point.Y>=0 and point.Y<=sz.Y
   if not t.Visible then continue end
   y=math.clamp(y,2,math.max(2,sz.Y-29))
   for _,r in used do
    if x<r[1]+r[3]+2 and x+width>r[1]-2 and math.abs(y-r[2])<29 then y=r[2]+30 end
   end
   table.insert(used,{x,y,width})
   bounds(t,x,y,width,26)
   t.Text=pinName(k)
   t.BackgroundColor3=hex(active and yellow or navy) t.TextColor3=hex(active and ink or k=="Gate" and s.tracks and sun or white)
   t.Edge.Color=hex(active and yellow or "7093A5")
  end
 end
 local function positionButtons()
  local count=#grid:GetChildren()
  local rows=math.max(2,math.ceil(count/2))
  local bh=math.min(54,math.floor((ch-(rows==3 and 91 or 131)-8*(rows-1))/rows))
  bh=math.max(40,bh)
  local bw=(cw-40)/2
  local y=ch-15-rows*bh-(rows-1)*8
  bounds(grid,16,y,cw-32,ch-y)
  bounds(status,18,10,cw-36,18)
  bounds(title,18,29,cw-36,31)
  bounds(body,18,61,cw-36,math.max(1,y-66))
  body.Visible=y>=94
  for i,b in grid:GetChildren() do
   bounds(b,((i-1)%2)*(bw+8),math.floor((i-1)/2)*(bh+8),bw,bh)
   b.TextSize=bw<155 and 13 or 15
  end
 end
 function layout()
  w,h=bg.AbsoluteSize.X,bg.AbsoluteSize.Y
  if w<50 or h<50 then return end
  desktop=w>=650 and w>h*1.16
  small=h<490
  local pad=w<440 and 9 or 16
  local top=small and (h<350 and 42 or 53) or 60
  local header=small and 46 or 52
  cw=desktop and math.min(380,math.max(288,math.floor(w*.385))) or math.min(570,w-2*pad)
  ch=desktop and math.min(315,math.max(209,h-top-header-19)) or math.clamp(math.floor(h*.338),245,300)
  local pw=desktop and w-cw-3*pad or w
  local ph=desktop and h-top-header-5 or h-top-header-ch-pad
  local py=top+header
  bounds(mask,pad,top,w-2*pad,header)
  local aw=(w-2*pad-72)/4.45
  local x=0
  for i,t in {turn,gold,wood,stone} do
   local span=aw*({.9,1,1.5,1.05})[i]
   bounds(t,x,0,span,header) t.TextSize=w<465 and 12 or 15 x+=span
  end
  bounds(menu,w-2*pad-70,3,66,header-6) menu.TextSize=13
  bounds(panel,desktop and w-cw-pad or (w-cw)/2,desktop and py+(ph-ch)/2 or h-ch-pad,cw,ch)
  bounds(view,desktop and pad or 0,py,pw,ph)
  pins.Position=view.Position pins.Size=view.Size
  bounds(home,pad,py+5,70,44)
  bounds(minus,pw+(desktop and pad or -pad)-96,py+5,44,44)
  bounds(plus,pw+(desktop and pad or -pad)-46,py+5,44,44)
  plus.TextSize=23 minus.TextSize=24
  title.TextSize=cw<340 and 21 or 25
  body.TextSize=(cw<355 or ch<268) and 13 or 15
  scene:layout() placePins() positionButtons()
 end
 function locate(k)
  local p=View.points[k]
  if p then scene.center=vec(p.X,p.Z) scene.zoom=1.4 scene:layout() end
  selectSite(k)
 end
 function show(m,k)
  mode=m selected=k or selected warning=nil
  Audio.danger(mode=="Forecast" or (s.tracks and mode=="Gate"))
  Audio.focus(selected=="Mine" and 4 or selected=="Grove" and 2 or selected=="Gate" and 3 or 1)
  redraw()
 end
 function selectSite(k)
  if mode=="Resume" or mode=="Error" then return end
  if k=="Grove" and s.worker~="" then show("Gather",k)
  elseif k=="Yard" and not s.store then show("Build",k)
  else show(k,k) end
 end
 function order(op)
  if busy and op~="Load" then return end
  busy=true
  local req=op=="Load" and "Load" or {op=op,rev=s.revision,id=game:GetService("HttpService"):GenerateGUID(false)}
  status.Text=op=="Load" and "OPENING SAFFRON" or "CONFIRMING ORDER"
  local ok,r=pcall(function() return remote:InvokeServer(req) end)
  if not ok or not r or not r.state then
   busy=false mode="Error" warning=ok and r and r.problem or "Connection interrupted. Reload to verify." redraw() return
  end
  if not r.problem and not r.duplicate and op=="End" then
   if s.job=="Gather" then Audio.cue("Step") scene:deliver(true) end
   if s.crew=="Collect" then Audio.cue("Hoof") scene:deliver(false) end
   Audio.cue(s.crew=="Store" and "Bloom" or "Reward")
  elseif not r.problem and not r.duplicate and op~="Load" then
   Audio.cue(({Hire="Reward",Gather="Step",Store="Gravel",Upgrade="Gravel",Collect="Hoof",Salvage="Step"})[op])
  end
  s=r.state saveMode=r.mode busy=false
  if r.problem then warning=r.problem redraw() return end
  if op=="Load" then show(s.revision>0 and "Resume" or "Home","Palace")
  elseif op=="End" then show("Report",s.tracks and "Gate" or "Mine")
  elseif op=="Hire" then show("Worker","Worker")
  else show("Ready",selected) end
 end
 function redraw()
  grid:ClearAllChildren()
  gui:SetAttribute("Mode",mode)
  gui:SetAttribute("Revision",s.revision)
  gui:SetAttribute("Save",saveMode)
  turn.Text="T. "..s.turn
  gold.Text=s.gold.." gold"
  wood.Text=s.wood.."/"..Rules.capacity(s).." wood"
  stone.Text=s.stone.." stone"
  status.Text="SAFFRON    /    "..(saveMode=="" and "SUNWARD" or string.upper(saveMode))
  local function content(a,b) title.Text=a body.Text=b end
  local function action(id,label,f)
   return button(grid,id,label,f,#grid:GetChildren()==0)
  end
  local function go(id,label,k)
   action(id,label,function() show(id,k) end)
  end
  local function commit(op,label)
   local issue=Rules.reason(s,op)
   local b=action(op,label,function()
    if issue then warning=issue redraw() else order(op) end
   end)
   if issue then b.TextColor3=hex("B8C3D8") b.BackgroundColor3=hex("394361") end
  end
  local function endTurn() commit("End","End turn") end
  local function palace() go("Palace","Palace","Palace") end
  local function crew() go("Crew","Crew","Palace") end
  local function build() go("Build","Build","Yard") end
  local function worker()
   if s.worker~="" then go("Worker","Worker","Worker") else go("Hire","Hire","Palace") end
  end
  local function history()
   action("History","History",function() historyIndex=1 show("History") end)
  end
  local function cancel(m,k)
   action("Back","Back",function() show(m,k) end)
  end
  local function resume()
   action("Resume","Resume",function()
    if s.tracks then show("Report","Gate")
    elseif s.crew~="" or s.job~="" then show("Ready","Palace")
    else show("Palace","Palace") end
   end)
  end
  local receipt=s.log[1] and s.log[1].text or ""
  local free=Rules.capacity(s)-s.wood
  local pit="Pit "..s.pit.."/"..Rules.bin(s).." gold. +"..Rules.output(s).." each turn."
  local summary=s.gold.." gold home, "..s.pit.." at pit. "..s.wood.."/"..Rules.capacity(s).." wood."
  local ready="Crew   "..(s.crew=="" and "Idle" or s.crew).."     /     "..(s.worker=="" and "No hire" or s.job~="" and "Gathering" or "Worker idle")
  local gate=function() go("Gate","East gate","Gate") end
  if mode=="Load" then content("Tribes of Cloudmarch","Opening the Sunward village…")
  elseif mode=="Error" then
   content("Save unavailable",warning or "Reload your last confirmed village.")
   action("Reload","Reload",function() order("Load") end)
   action("Classic","Classic R4",function() classic:Fire() end)
  elseif mode=="Home" then
   content("Tribes of Cloudmarch","First settlement   /   Tap the amber Palace to hire a lumberjack. Drag to pan. Pinch or scroll to zoom.")
   palace() history() go("Guide","How to play") go("Sound","Sound")
  elseif mode=="Resume" then
   content("Return to Saffron",summary.."  "..(s.store and "Storehouse ready." or ready))
   resume() history() go("Guide","How to play") go("Sound","Sound")
  elseif mode=="Menu" then
   content("Tribes of Cloudmarch","Sunward   /   First settlement")
   cancel(previous) history() go("Sound","Sound") go("Guide","How to play")
   action("Reload","Reload",function() order("Load") end)
   action("Classic","Classic R4",function() classic:Fire() end)
  elseif mode=="Guide" then
   content("First settlement","1  Hire and gather. End turn.\n2  Send the crew to collect. End turn.\n3  Build, gather again and end turn.")
   palace() crew() build() endTurn()
  elseif mode=="Sound" then
   content("Sound and music","The Court ambience and the March score follow Saffron. Adjust each channel independently.")
   for _,key in {"Music","SFX","Ambience"} do
    action(key,key.."  "..(Audio.isOn(key) and "On" or "Off"),function() Audio.toggle(key) redraw() end)
   end
   cancel("Menu")
  elseif mode=="Palace" then
   content("Tribe Palace",s.worker=="" and "The Palace crew can haul supplies while your lumberjack works." or ready.."\n"..pit)
   worker() crew() build() endTurn()
  elseif mode=="Hire" then
   content("Lumberjack","Pay 4 gold. Bring wood from the grove above the Palace. The crew remains free.")
   commit("Hire","Hire for 4") cancel("Palace","Palace") go("Grove","Grove","Grove") history()
  elseif mode=="Grove" then
   content("Cedar grove","A lumberjack returns 4 wood per trip. Hire at the Palace or salvage 2 wood with your crew.")
   if s.worker=="" then worker() else go("Gather","Route","Grove") end
   palace() crew() endTurn()
  elseif mode=="Worker" then
   content("Lumberjack",s.job~="" and "Gathering 4 wood. End turn to deliver." or s.carried>0 and ("Carrying "..s.carried.." wood. Free storage to unload at turn end.") or
    (s.revision==1 and receipt.."\n" or "").."Tap the grove above the Palace to check the route.")
   if s.job=="" and s.carried==0 then go("Gather","Grove","Grove") else build() end
   palace() crew() endTurn()
  elseif mode=="Gather" then
   content("Grove route","Two legs, one turn. Return 4 wood to the Palace. "..free.." free slots."..(free<4 and " Carry excess." or ""))
   commit("Gather","Gather") cancel("Worker","Worker") worker() endTurn()
  elseif mode=="Crew" then
   content("Palace crew",s.crew~="" and ("Busy   /   "..s.crew..". End this turn to finish.") or "Bring up to 4 gold home before the next payout. Salvage brings 2 wood instead. "..pit)
   commit("Collect","Collect") commit("Salvage","Salvage") build() endTurn()
  elseif mode=="Ready" then
   content("Orders confirmed",receipt.."\n"..ready)
   endTurn() worker() crew() build()
  elseif mode=="Mine" then
   content("East mine   /   Lv. "..s.mine,pit.." Only delivered gold can pay for construction.")
   crew() build() palace() endTurn()
  elseif mode=="Build" then
   content("First investment",s.crew~="" and "The crew is already assigned. End turn before starting new work." or "One Palace crew, one turn. Preview either project before committing supplies.")
   if s.store then go("Yard","View store","Yard") else go("Store","Storehouse","Yard") end
   if s.mine==1 then go("Upgrade","Mine Lv. 2","Mine") else go("Mine","View mine","Mine") end
   palace() endTurn()
  elseif mode=="Store" or mode=="Upgrade" then
   local store=mode=="Store"
   content(store and "Storehouse" or "Mine level 2",store and "Roadside plot clear. Spend 4 gold and 6 wood. Capacity rises from 8 to 24 next turn." or "Spend 8 gold and 4 wood. Payout rises to 6 on the turn after construction.")
   commit(mode,"Confirm") cancel("Build","Yard") crew() history()
  elseif mode=="Yard" then
   content("Storehouse",free.." free slots. "..s.carried.." wood in transit. Delivery happens at turn end.")
   worker() crew() palace() endTurn()
  elseif mode=="Report" then
   local track=s.tracks and " Tracks at the eastern pass." or ""
   content("Turn "..(s.turn-1).." complete",summary.." "..(s.store and "Storehouse ready." or s.mine==2 and "Mine Lv. 2." or s.turn==2 and "Collect with the crew." or "Choose an investment.")..track)
   if s.tracks then gate() elseif s.turn==2 then crew() else build() end
   history()
   if s.store then go("Yard","Storehouse","Yard") else go("Mine","East mine","Mine") end
   palace()
  elseif mode=="Gate" then
   content("Eastern pass",s.tracks and "Tracks on the road. Inspect a possible encounter. No combat orders are sent." or "The road to the pit is open. No tracks yet.")
   if s.tracks then go("Forecast","Forecast") else crew() end
   go("Mine","East mine","Mine") palace() endTurn()
  elseif mode=="Forecast" then
   content("Stand   /   Preview","Patrol may return fire. Defender estimate 7/10 HP. Palace beds 0/1. Wounded troops leave the army.")
   go("Retreat","Retreat preview") cancel("Gate","Gate") history() palace()
  elseif mode=="Retreat" then
   content("Retreat   /   Preview","Defender 10/10 HP. No return fire. The pass is exposed. No bed used.")
   go("Forecast","Stand preview") cancel("Gate","Gate") history() palace()
  elseif mode=="History" then
   local line=s.log[historyIndex]
   content(line and "Turn "..line.turn.."   /   "..historyIndex.." of "..#s.log or "Village history",line and line.text or "Your first receipt will appear after hiring.")
   if line then
    action("Location","Show location",function() locate(line.site) end)
    action("Older","Older",function() historyIndex=historyIndex%#s.log+1 redraw() end)
    action("Newer","Newer",function() historyIndex=(historyIndex-2)%#s.log+1 redraw() end)
   end
   palace()
  end
  if mode=="Gate" or mode=="Mine" then
   status.Text="EAST PASS    /    "..(7+(s.turn+1755)%5).." KN    /    "..(s.tracks and "ALERT" or "CLEAR")
  end
  if warning and mode~="Error" then body.Text=warning end
  if mode~="Error" and mode~="Load" then
   scene:refresh(s,selected,mode=="Gather")
  end
  placePins() positionButtons()
 end
 local t,elapsed=0,0
 connect(game:GetService("RunService").Heartbeat,function(dt)
  t+=dt elapsed+=dt
  if elapsed>.06 then scene:drift(t) elapsed=0 end
 end)
 local pointer,origin,last,moved,scale
 local function xy(o) return vec(o.Position.X,o.Position.Y) end
 local function inView(v)
  local q=v-view.AbsolutePosition local z=view.AbsoluteSize
  if q.X<0 or q.Y<0 or q.X>z.X or q.Y>z.Y then return false end
  for _,b in {plus,minus,home} do
   local d=v-b.AbsolutePosition
   if d.X>=0 and d.Y>=0 and d.X<=b.AbsoluteSize.X and d.Y<=b.AbsoluteSize.Y then return false end
  end
  return true
 end
 local touch,mouse=Enum.UserInputType.Touch,Enum.UserInputType.MouseButton1
 connect(input.InputBegan,function(o)
  if busy or (o.UserInputType~=touch and o.UserInputType~=mouse) or not inView(xy(o)) then return end
  if pointer then moved=true return end
  pointer=o origin=xy(o) last=origin moved=false
 end)
 connect(input.InputChanged,function(o)
  if o.UserInputType==Enum.UserInputType.MouseWheel and inView(xy(o)) then zoom(1.12^o.Position.Z) return end
  if not pointer or scale or not (o==pointer or (pointer.UserInputType==mouse and o.UserInputType==Enum.UserInputType.MouseMovement)) then return end
  local p=xy(o)
  if (p-origin).Magnitude>7 then moved=true end
  if moved then scene:pan(p-last) scene:layout() placePins() last=p end
 end)
 connect(input.TouchPinch,function(points,factor,_,state)
  if state==Enum.UserInputState.End or state==Enum.UserInputState.Cancel then scale=nil return end
  if not pointer then return end
  moved=true scale=scale or scene.zoom zoom(factor*scale/scene.zoom)
 end)
 connect(input.InputEnded,function(o)
  if pointer~=o then return end
  pointer=nil
  if busy or moved or (xy(o)-origin).Magnitude>7 or not inView(xy(o)) then return end
  local v=xy(o)-view.AbsolutePosition
  local best,dist=nil,math.max(32,scene.unit*1.84)
  for k,t in tags do
   if not t.Visible then continue end
   local d=xy(o)-t.AbsolutePosition-t.AbsoluteSize*.5
   if math.abs(d.X)<t.AbsoluteSize.X*.5+5 and math.abs(d.Y)<21 then best=k break end
   local delta=(scene:screen(k)-v).Magnitude
   if delta<dist then best=k dist=delta end
  end
  if best then Audio.cue("Select") selectSite(best) end
 end)
 connect(bg:GetPropertyChangedSignal("AbsoluteSize"),layout)
 Audio.board(true) Audio.focus(1)
 layout() redraw() order("Load")
 classic.Event:Wait()
 for _,c in links do c:Disconnect() end
 gui:Destroy() classic:Destroy() Audio.board(false)
end
return start
