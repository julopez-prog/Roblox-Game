local rs=script.Parent
local rpc=rs:WaitForChild("VillageOrders")
local W=require(rs.VillageWorld)
local B=require(rs.VillageBook)
local T=require(rs.Reach)
local Island=require(rs.Islands)
local Actions=require(rs.Orders)
local Audio=require(rs.CloudAudio)
local input=game:GetService("UserInputService")
local hex,off,xy=Color3.fromHex,UDim2.fromOffset,Vector2.new
local ink,card,tile,line,gold,white,mint,muted="102137","172E44","244159","426075","FFCF68","FFF7E6","8BDFC3","BDD0DB"
local function bounds(o,x,y,w,h)
 o.Position=off(math.round(x),math.round(y)) o.Size=off(math.round(w),math.round(h))
end
local function make(p,k,id,bg,r)
 local o=Instance.new(k) o.Name=id
 if o:IsA("GuiObject") then
  o.BorderSizePixel=0 o.BackgroundTransparency=bg and 0 or 1
  if bg then o.BackgroundColor3=hex(bg) end
  if r then local corner=Instance.new("UICorner",o) corner.CornerRadius=UDim.new(0,r) end
 end
 o.Parent=p return o
end
local function outline(o,col)
 local s=make(o,"UIStroke","Edge") s.Color=hex(col) s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
end
local function gradient(o,a,b,angle)
 local g=make(o,"UIGradient","Wash") g.Color=ColorSequence.new(hex(a),hex(b)) g.Rotation=angle or 90
end
local function text(p,id,str,sz,color,left,medium)
 local o=make(p,"TextLabel",id)
 o.TextWrapped=true o.Text=str o.TextColor3=hex(color) o.TextSize=sz
 o.Font=medium and Enum.Font.GothamMedium or Enum.Font.GothamBold
 if left then o.TextXAlignment=Enum.TextXAlignment.Left end
 return o
end
local function start()
 local pg=game.Players.LocalPlayer:WaitForChild("PlayerGui")
 pcall(function() game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false) end)
 game:GetService("GuiService").TouchControlsEnabled=false
 local gui=make(pg,"ScreenGui","Cloudmarch")
 gui.ScreenInsets=Enum.ScreenInsets.None gui.ResetOnSpawn=false gui.DisplayOrder=18 gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
 local bg=make(gui,"Frame","Sky","FFFFFF") bg.Size=UDim2.fromScale(1,1)
 gradient(bg,"0D223A","78ABB5",71)
 local view=make(gui,"ViewportFrame","Island") view.Size=bg.Size view.Active=true
 local marks=make(gui,"Frame","Targets") marks.ClipsDescendants=true
 local top=make(gui,"Frame","Treasury",ink,15) outline(top,line)
 local header={}
 for i,n in {"Turn","Gold","Wood","Stone","Gems","Mythos"} do
  header[i]=text(top,n,"",15,({white,gold,"FFD2A1",muted,"90DFEF","DBB1FF"})[i])
 end
 local panel=make(gui,"Frame","Card",card,20) outline(panel,"537186")
 local band=make(panel,"Frame","Ribbon",mint,2)
 local eyebrow=text(panel,"Chapter","SUNWARD    /    E2",11,mint,true)
 local title=text(panel,"Heading","Tribes of Cloudmarch",24,white,true)
 local desc=text(panel,"Instruction","Loading…",15,muted,true,true)
 local portrait=make(panel,"ViewportFrame","Captain","28526A",15)
 local grid=make(panel,"ScrollingFrame","Orders")
 grid.ScrollingDirection=Enum.ScrollingDirection.Y grid.ScrollBarThickness=4 grid.ScrollBarImageColor3=hex(mint)
 grid.ElasticBehavior=Enum.ElasticBehavior.Never
 local note=text(gui,"Receipt","",14,white)
 note.BackgroundTransparency=.08 note.BackgroundColor3=hex(ink) make(note,"UICorner","Radius").CornerRadius=UDim.new(0,11)
 local ui={s=W.open(nil,false),slot="Home",page="Load",history={},busy=true,save="",exit=Instance.new("BindableEvent"),actor=1}
 local links={}
 local function bind(sig,f) table.insert(links,sig:Connect(f)) end
 local function button(parent,id,str,f,c)
  local o=make(parent,"TextButton",id,c or tile,11)
  o.Text=str o.TextSize=14 o.Font=Enum.Font.GothamBold o.TextColor3=hex(c==gold and ink or white)
  o.Activated:Connect(function()
   if ui.busy then return end
   ui.notice=nil
   if ui.page~="Title" then Audio.cue("Select") end
   f()
  end)
  return o
 end
 local board=Island.new(view)
 local mira=Island.portrait(portrait)
 local function refresh()
  board:layout()
  local size=view.AbsoluteSize
  for key,target in board.targets do
   local o=marks:FindFirstChild("Pin"..key)
   if not o then continue end
   local p=board:screen(target.point)
   local width=target.text=="" and 22 or math.clamp(14+#target.text*(size.X<480 and 5.5 or 6.8),32,106)
   local h=target.text=="" and 22 or size.X<480 and 22 or 26
   bounds(o,p.X-width*.5,p.Y-h*.5,width,h)
   o.TextSize=size.X<480 and 10 or 12
   o.Visible=p.X>3 and p.X<size.X-3 and p.Y>3 and p.Y<size.Y-3
  end
 end
 local function home() board.center=Vector2.zero board.zoom=1 refresh() end
 local function zoom(n) board.zoom=math.clamp(board.zoom*n,.79,2.14) refresh() end
 local reset=button(gui,"Center","Home",home)
 local plus=button(gui,"Plus","+",function() zoom(1.19) end)
 local minus=button(gui,"Minus","–",function() zoom(.84) end)
 local menu=button(top,"Menu","Menu",function() if ui.page=="Menu" then ui:back() else ui:go("Menu") end end)
 local back=button(panel,"Back","Back",function() ui:back() end)
 local endTurn=button(panel,"End","End turn",function() ui:send("End") end,gold)
 local quick=button(gui,"World","",function()
  if ui.s.mini then ui:root(board.mode=="Battle" and "Village" or "Lesson") else ui:root("Village") end
 end)
 local desktop,compact
 local function layout()
  local w,h=bg.AbsoluteSize.X,bg.AbsoluteSize.Y
  if w<100 or h<100 then return end
  desktop=w>=660 and w>h*1.12
  compact=h<525
  local pad=desktop and 16 or 9
  local insetTop=game:GetService('GuiService'):GetGuiInset().Y
  local topY=math.max(compact and 49 or 58,insetTop+4)
  local th=compact and 44 or 52
  local boardY=topY+th+5
  local pw=desktop and math.min(410,math.max(310,w*.328)) or math.min(w-2*pad,590)
  local rows=math.ceil(#grid:GetChildren()/2)
  local target=math.min(499,(portrait.Visible and 174 or 146)+(back.Visible and 64 or 12)+math.max(1,rows)*74)
  local ph=desktop and math.min(target,h-boardY-2*pad) or math.clamp(math.floor(h*.435),278,389)
  local px=desktop and w-pad-pw or (w-pw)*.5
  local py=desktop and boardY+(h-boardY-ph)*.48 or h-ph-pad
  local vh=desktop and h-boardY or py-boardY
  local vw=desktop and px-10 or w
  bounds(view,0,boardY,vw,vh) marks.Size=view.Size marks.Position=view.Position
  bounds(reset,pad,boardY+2,59,42) bounds(minus,vw-pad-92,boardY+2,42,42) bounds(plus,vw-pad-45,boardY+2,42,42)
  plus.TextSize=22 minus.TextSize=22
  bounds(quick,pad+65,boardY+2,math.min(130,vw-2*pad-173),42)
  bounds(top,pad,topY,w-pad*2,th)
  local tw=w-2*pad
  local n=w>=640 and 6 or 4
  for i,label in header do label.Visible=i<=n label.TextSize=w<470 and 12 or 15 bounds(label,(i-1)*(tw-69)/n,0,(tw-69)/n,th) end
  bounds(menu,tw-67,3,63,th-6)
  bounds(panel,px,py,pw,ph)
  local face=ph<283 and 44 or ph<346 and 57 or 78
  local inset=portrait.Visible and face+24 or 17
  bounds(portrait,13,12,face,face) bounds(band,inset,13,21,3)
  bounds(eyebrow,inset+28,6,pw-inset-32,19)
  eyebrow.TextSize=ph<290 and 10 or 11
  title.TextSize=(pw-inset<261 or ph<300) and 18 or 23
  bounds(title,inset,23,pw-inset-9,ph<283 and 34 or 44)
  local dh=ph>=364 and 60 or ph>=280 and 53 or 43
  local y=portrait.Visible and face+13 or ph<274 and 53 or 64
  desc.TextSize=ph<293 and 12 or pw<370 and 13 or 15
  bounds(desc,16,y,pw-32,dh)
  local f=back.Visible and (ph<270 and 48 or 58) or 7
  local sy=y+dh+7
  local gh=math.max(52,ph-sy-f-9)
  bounds(grid,12,sy,pw-24,gh)
  local bh=math.clamp(math.floor((gh-8)/2),48,66)
  local bw=(pw-36)*.5
  local count=0
  for i,o in grid:GetChildren() do
   count=i bounds(o,((i-1)%2)*(bw+8),math.floor((i-1)/2)*(bh+8),bw,bh)
   bounds(o.Label,4,o.Detail.Text=="" and 0 or 3,bw-8,o.Detail.Text=="" and bh or bh*.49)
   bounds(o.Detail,4,bh*.48,bw-8,bh*.45)
   o.Label.TextSize=bw<152 and 13 or 15 o.Detail.TextSize=bw<152 and 10 or 12
  end
  grid.CanvasSize=off(0,math.max(0,math.ceil(count/2)*(bh+8)-8))
  bounds(back,13,ph-f,endTurn.Visible and (pw-34)*.42 or pw-26,f-8)
  bounds(endTurn,21+(pw-34)*.42,ph-f,(pw-34)*.58,f-8)
  local noteWidth=math.min(vw-18,500)
  bounds(note,(vw-noteWidth)/2,boardY+vh-43,noteWidth,38)
  note.TextSize=w<450 and 12 or 14
  refresh()
 end
 local function scenes()
  local page=ui.page
  if page=="Confirm" then page=ui.history[#ui.history] end
  if page=="Plot" or page=="Build" then return "Yard" end
  if ui.s.mini and (page=="Lesson" or page=="Tactics" or page=="Guide") then return "Battle" end
  return "Village"
 end
 function ui:draw()
  local s,p=self.s,self.page
  gui:SetAttribute("Mode",p) gui:SetAttribute("Slot",self.slot) gui:SetAttribute("Revision",s.revision) gui:SetAttribute("Save",self.save)
  grid:ClearAllChildren() grid.CanvasPosition=Vector2.zero
  local h,d,items=Actions.show(self)
  local titlePage=p=="Title" or p=="Load" or p=="Error"
  portrait.Visible=(s.mini and (p=="Lesson" or p=="Tactics" or p=="Guide")) or p=="Title"
  title.Text=h desc.Text=d
  local world=scenes()
  local alert=T.danger(s)
  local label=portrait.Visible and (p=="Title" and "E2   /   FIRST LIGHT" or "CAPTAIN MIRA") or (s.mini and "LANTERN REACH" or "SAFFRON").."   /   "..string.upper(self.save)
  eyebrow.Text=label
  eyebrow.TextColor3=hex(alert and "FFA595" or mint)
  local values={"T. "..s.turn,s.gold.." gold",s.wood.." wood",s.stone.." stone",s.diamonds.." gems",s.mythos.." Mythos"}
  if s.mini then values[4]="Keep "..s.battle.hp values[1]="T. "..math.min(8,s.turn).."/8" end
  for i,v in values do header[i].Text=v end
  local done=s.mini and s.battle.result~=""
  back.Visible=not titlePage
  endTurn.Visible=back.Visible and not done and p~="Confirm" and p~="Sound" and p~="Menu" and p~="Plot" and p~="Guide"
  back.Text=#self.history>0 and "Back" or "Main menu"
  menu.Visible=not titlePage
  quick.Visible=s.mini and not done and p~="Confirm" and p~="Error"
  quick.Text=world=="Battle" and "Village" or "Battle"
  for i,a in items do
   local bright=i==1 and p~="Log" and p~="Ledger" and p~="Sound"
   local o=button(grid,a.id,"",a.fn,bright and gold or tile)
   text(o,"Label",a.t,15,bright and ink or white)
   text(o,"Detail",a.sub,12,bright and "67421D" or muted,false,true)
  end
  note.Visible=self.notice~=nil note.Text=self.notice or ""
  local key=({Mine="Mine",Labor="Grove",Build="Yard",Research="Gate"})[p] or "Palace"
  board:render(s,world,{selected=key,kind=p=="Plot" and self.kind or nil,slot=self.plot,rot=self.rot,actor=p=="Tactics" and self.actor or nil,route=p=="Confirm" and self.quote.op=="Gather"})
  marks:ClearAllChildren()
  for name,t in board.targets do
   local o=text(marks,"Pin"..name,t.text,12,t.style=="gold" and ink or white)
   o.BackgroundColor3=hex(({gold=gold,iris="603579",rose="923A55",red="D34230",move=mint})[t.style] or ink)
   o.BackgroundTransparency=.06 make(o,"UICorner","Radius").CornerRadius=UDim.new(0,t.style=="move" and 20 or 8)
   outline(o,t.style=="move" and ink or t.style=="gold" and white or line)
  end
  if self.started then
   Audio.danger(alert) Audio.focus(world=="Battle" and 3 or p=="Mine" and 4 or p=="Labor" and 2 or 1)
  end
  layout()
 end
 function ui:root(p)
  self.history={} self.page=p self:draw()
 end
 function ui:go(p)
  if p~=self.page then table.insert(self.history,self.page) end
  self.page=p self:draw()
 end
 function ui:back()
  if #self.history==0 then self:load("Home",true) return end
  self.page=table.remove(self.history) self:draw()
 end
 function ui:call(q)
  self.busy=true
  note.Text=q=="Load" and "Opening settlement…" or "Confirming order…" note.Visible=true
  local ok,a=pcall(function() return rpc:InvokeServer(self.slot,q) end)
  if not ok or not a or not a.state then
   self.notice=nil self.busy=false self:root("Error") return
  end
  self.s=a.state self.save=a.mode self.notice=a.problem
  if a.problem then self.busy=false self:draw() return end
  return a
 end
 function ui:load(slot,opening)
  self.slot=slot self.notice=nil
  local a=self:call("Load")
  if not a then return end
  if not opening and not self.started then self.started=true Audio.board(true) end
  self.actor=1
  self:root(opening and "Title" or self.s.mini and "Lesson" or "Village")
  home() self.busy=false
 end
 function ui:send(op)
  if self.busy then return end
  local old=self.s
  local a=self:call({op=op,id=game:GetService("HttpService"):GenerateGUID(false),rev=old.revision})
  if not a then return end
  local s=self.s
  if not a.duplicate then
   local event="Reward"
   if op=="End" then
    if board.mode=="Village" and old.tasks.wood then Audio.cue("Step") board.home:deliver(true) end
    if old.battle and s.battle.result=="Victory" then event="Bloom"
    elseif old.battle and (s.battle.hp<old.battle.hp or s.battle.army[1].hp<old.battle.army[1].hp) then event="Impact"
    elseif old.tasks.wood then event="Step"
    elseif s.mythos>old.mythos then event="Reveal" end
   elseif op:match("^Act:") then event=a.receipt.msg:find("Advanced") and "Step" or "Impact"
   elseif op:match("^Build:") then event="Gravel"
   elseif op=="Recruit" then event="Hoof"
   elseif op=="Gather" then event="Step" end
   Audio.cue(event)
  end
  self.notice=a.receipt.msg
  if op=="End" and old.attempts<s.attempts then self.notice="Search "..s.attempts.."   /   "..s.searchResult end
  if s.mini and op=="End" and s.log[1] then
   self.notice=s.log[1].text
   if s.battle.hp<old.battle.hp then self.notice="Keep hit for "..(old.battle.hp-s.battle.hp).."  /  "..s.battle.hp.." HP" end
  end
  self:root(s.mini and "Lesson" or op=="End" and "Report" or "Village")
  self.busy=false
 end
 function ui:select(k)
  if self.page=="Title" or self.page=="Confirm" or self.page=="Error" or self.page=="Load" then return end
  self.notice=nil
  if board.mode=="Battle" then
   local b=self.s.battle
   if b.result~="" then return end
   local u,n=T.at(b,k)
   if u and u.k==1 then
    if u.used then self.notice="This unit has already acted." self:draw() return end
    self.actor=n self:go("Tactics")
   elseif self.page=="Tactics" then
    self.quote={op="Act:"..self.actor..":"..k,label=u and ("Strike "..T.names[u.k]) or "Advance",desc=u and ("Deal "..T.hit(self.s).." damage. Rivals respond at turn end.") or "Use this turn’s action to move."}
    self:go("Confirm")
   else
    self.notice="Select a ready gold unit first." self:draw()
   end
  elseif board.mode=="Yard" then
   if self.page=="Plot" then self.plot=k self:draw() else
    local lot=B.at(self.s,k)
    self.notice=lot and ("Plot "..k.."  /  "..lot.kind) or "Select a project, then choose its plot." self:draw()
   end
  else self:go(({Palace="Labor",Grove="Labor",Worker="Labor",Yard="Build",Gate="Research",Mine="Mine"})[k] or "Village") end
 end
 local pointer,origin,last,moved,scale
 local function point(o) return xy(o.Position.X,o.Position.Y) end
 local function inside(z)
  local q=z-view.AbsolutePosition local size=view.AbsoluteSize
  if q.X<0 or q.Y<0 or q.X>size.X or q.Y>size.Y then return false end
  for _,a in {reset,plus,minus,quick} do
   local d=z-a.AbsolutePosition
   if a.Visible and d.X>=0 and d.Y>=0 and d.X<=a.AbsoluteSize.X and d.Y<=a.AbsoluteSize.Y then return false end
  end
  return true
 end
 local touch,mouse=Enum.UserInputType.Touch,Enum.UserInputType.MouseButton1
 bind(input.InputBegan,function(o)
  if ui.busy or (o.UserInputType~=touch and o.UserInputType~=mouse) or not inside(point(o)) then return end
  if pointer then moved=true return end
  pointer=o origin=point(o) last=origin moved=false
 end)
 bind(input.InputChanged,function(o)
  if o.UserInputType==Enum.UserInputType.MouseWheel and inside(point(o)) then zoom(1.12^o.Position.Z) return end
  if not pointer or scale or not (o==pointer or pointer.UserInputType==mouse and o.UserInputType==Enum.UserInputType.MouseMovement) then return end
  local z=point(o)
  if (z-origin).Magnitude>7 then moved=true end
  if moved then
   local delta=(z-last)/math.max(1,board.unit)
   board.center=xy(math.clamp(board.center.X-delta.X,-9,9),math.clamp(board.center.Y-delta.Y*1.24,-7,7))
   last=z refresh()
  end
 end)
 bind(input.TouchPinch,function(_,factor,_,state)
  if state==Enum.UserInputState.End or state==Enum.UserInputState.Cancel then scale=nil return end
  if pointer then moved=true scale=scale or board.zoom zoom(factor*scale/board.zoom) end
 end)
 bind(input.InputEnded,function(o)
  if pointer~=o then return end
  pointer=nil
  if ui.busy or moved or (point(o)-origin).Magnitude>7 or not inside(point(o)) then return end
  local tap=point(o)-view.AbsolutePosition
  local best,bestD=nil,math.huge
  for k,t in board.targets do
   local px=board:screen(t.point)
   local d=(tap-px).Magnitude
   if board.mode=="Village" then d=math.min(d,(tap-board:screen(Vector3.new(t.point.X,1,t.point.Z))).Magnitude) end
   if board.mode=="Battle" and t.point.Y>1 then d=math.min(d,(tap-board:screen(t.point-Vector3.new(0,1.53,0))).Magnitude) end
   if d<=math.max(25,t.rad*board.unit) and d<bestD then best=k bestD=d end
  end
  if best then Audio.cue("Select") ui:select(best) end
 end)
 local elapsed,t=0,0
 bind(game:GetService("RunService").Heartbeat,function(dt)
  elapsed+=dt
  if not ui.started or elapsed<.062 then return end
  t+=elapsed elapsed=0
  if board.mode=="Village" then board.home:drift(t) end
  if portrait.Visible then mira:PivotTo(CFrame.new(0,.021*math.sin(t*2),0)*CFrame.Angles(0,.12+.105*math.sin(t),0)) end
 end)
 bind(bg:GetPropertyChangedSignal("AbsoluteSize"),layout)
 bind(game:GetService('GuiService'):GetPropertyChangedSignal('TopbarInset'),layout)
 ui:load("Home",true)
 ui.exit.Event:Wait()
 for _,l in links do l:Disconnect() end
 board:destroy() gui:Destroy() ui.exit:Destroy() Audio.board(false)
end
return start
