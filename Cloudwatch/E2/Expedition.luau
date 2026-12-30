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
local palette=require(rs.Astrolabe).design.palette
local ink,card,tile,line,gold,white,mint,muted=palette.ink,palette.card,palette.tile,palette.line,palette.gold,palette.paper,palette.mint,"C5DAE8"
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
 local boot=os.clock()
 local pg=game.Players.LocalPlayer:WaitForChild("PlayerGui")
 pcall(function() game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false) end)
 game:GetService("GuiService").TouchControlsEnabled=false
 local gui=make(pg,"ScreenGui","Cloudmarch")
 gui.ScreenInsets=Enum.ScreenInsets.DeviceSafeInsets gui.ResetOnSpawn=false gui.DisplayOrder=18 gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
 local bg=make(gui,"Frame","Sky","FFFFFF") bg.Size=UDim2.fromScale(1,1)
 gradient(bg,"081531","2D2962",68)
 local view=make(gui,"ViewportFrame","Island") view.Size=bg.Size view.Active=true
 local marks=make(gui,"Frame","Targets") marks.ClipsDescendants=true
 local top=make(gui,"Frame","Treasury",ink,15) outline(top,line) top.Edge.Thickness=1.6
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
 local ui={handlers=setmetatable({},{__mode='k'}),pref={},s=W.open(nil,false),slot="Home",page="Load",history={},busy=true,save="",exit=Instance.new("BindableEvent"),actor=1}
 local links={}
 local function bind(sig,f) table.insert(links,sig:Connect(f)) end
 local function audioStart()
  if not ui.started then ui.started=true Audio.board(true) Audio.focus(3) end
 end
 local function button(parent,id,str,f,c)
  local o=make(parent,"TextButton",id,c or tile,10)
  gradient(o,"FFFFFF",c==gold and "FFC57C" or "A1BAD6")
  o.Text=str o.TextSize=14 o.Font=Enum.Font.GothamBold o.TextColor3=hex(c==gold and ink or white)
  o.TextWrapped=true outline(o,c==gold and white or "5886A7")
  ui.handlers[o]=function()
   if ui.busy or not o.Parent or not o.Visible then return end
   ui.notice=nil
   if not gui:GetAttribute("FirstChoiceMs") and gui:GetAttribute("ControlReady") then gui:SetAttribute("FirstChoiceMs",math.floor((os.clock()-boot)*1000)-gui:GetAttribute("ControlReady")) end
   audioStart()
   if id~="Drawer" then ui.folded=false end
   if id~="Confirm" and id~="End" then Audio.cue("Select") end
   f()
  end
  o.Activated:Connect(ui.handlers[o])
  return o
 end
 local board=Island.new(view)
 local help=button(gui,"Explain","Need a hand?",function() ui:go("Guide") end)
 help.Visible=false help.ZIndex=5
 local mira=Island.portrait(portrait)
 gradient(panel,"FFFFFF","B7BED9") gradient(top,"FFFFFF","A2C6E5")
 local lens=require(rs.Astrolabe).bind(gui,make,text,button,outline,bounds,gradient,ui)
 local star=require(rs.Starfield)
 local labels=require(rs.Labels)
 local function refresh() labels(board,marks,view,ui,bounds) end
 local function home() board.center=Vector2.zero board.zoom=1 refresh() end
 local function zoom(n) board.zoom=math.clamp(board.zoom*n,.75,2.25) refresh() end
 local reset=button(gui,"Center","Center",home)
 local plus=button(gui,"Plus","+",function() zoom(1.19) end)
 local minus=button(gui,"Minus","–",function() zoom(.84) end)
 local menu=button(top,"Menu","Menu",function() if ui.page=="Menu" then ui:back() else ui:go("Menu") end end)
 local back=button(panel,"Back","Back",function() ui:back() end)
 local endTurn=button(panel,"End","End turn",function() ui:send("End") end,tile)
 local quick=button(gui,"World","",function()
  if ui.s.mini then ui:root(board.mode=="Battle" and "Village" or "Lesson") else ui:root("Village") end
 end)
 local overview=button(gui,"Overview","Map",function() if ui.page=="Overview" then ui:back() else ui:go("Overview") end end)
 local journal=button(gui,"Journal","Journal",function() ui.pref.last=ui.s.revision ui:settings() ui:go("Log") end)
 local objective=text(gui,"Objective","",14,gold)
 local status=text(gui,"Status","",13,mint)
 local items={}
 local gs=game:GetService("GuiService")
 local layout
 local drawer=button(gui,"Drawer","Hide",function()
  ui.folded=not ui.folded ui:draw()
 end)
 drawer.ZIndex=7
 local function travel(p) return p=="Eras" or p=="Crests" or p=="Record" end
 layout=function()
  local w,h=bg.AbsoluteSize.X,bg.AbsoluteSize.Y
  if w<100 or h<100 then return end
  local short=h<515 and w>=545
  local desktop=w>=784 and h>=515
  local side=short or desktop
  local pad=w<600 and 6 or 12
  local large=ui.pref.large and 1.5 or 1
  local topY=math.max(49,gs:GetGuiInset().Y+2)
  local th=short and 48 or 54
  local boardY=topY+th+4
  local tw=math.min(970,w-pad*2)
  bounds(top,(w-tw)/2,topY,tw,th)
  local n=w>=780 and 6 or 4
  local cw=(tw-67)/n
  for i,o in header do
   o.Visible=i<=n o.TextSize=math.min(cw<84 and 13 or 20,(cw<85 and 12 or 15)*large)
   bounds(o,(i-1)*cw,0,cw,th)
  end
  bounds(menu,tw-64,0,62,th)
  local pw=side and math.min(288,math.floor(w*(short and .374 or .34))) or math.min(w-2*pad,540)
  local space=h-boardY-pad
  local face=short and 0 or 50
  portrait.Visible=ui.face and face>0 and not ui.pref.skip and not ui.pref.paused
  local f=(back.Visible or endTurn.Visible) and 62 or 4
  local headerH=short and 36 or 64
  local dh=short and 35 or math.ceil(52*large)
  local row=math.ceil(54*(short and math.min(large,1.1) or large))
  local primary=ui.page=="Lesson" and ui.s.battle and ui.s.battle.result==""
  local cols=(ui.page=="Confirm" or ui.page=="Log" or ui.pref.large) and 1 or 2
  local rows=math.ceil(#items/cols)
  if primary and #items==3 and cols==2 then rows=2 end
  local target=headerH+dh+f+rows*(row+7)+10
  local ph=side and math.min(space,math.max(231,target)) or math.min(space-76,math.min(math.max(target,225),math.max(228,h*.425)))
  if ph<285 and not short then headerH=46 dh=39 face=36 end
  if ph<206 then headerH=26 dh=math.max(18,ph-150) end
  local px=side and w-pad-pw or (w-pw)/2
  local py=side and boardY+(space-ph)*.5 or h-ph-pad
  if ui.folded then px=w+6 py=h end
  drawer.Visible=ui.page=="Lesson" and not ui.busy or ui.folded
  drawer.Text=ui.folded and "Orders" or "Hide"
  panel.Visible=not ui.folded
  local vw=side and px-6 or w local vh=side and h-boardY or py-boardY
  bounds(view,0,boardY,vw,vh)
  marks.Size=view.Size marks.Position=view.Position
  bounds(reset,pad,boardY,60,48)
  bounds(quick,pad+65,boardY,69,48)
  local width=vw-pad
  bounds(plus,width-48,boardY,48,48) bounds(minus,width-101,boardY,48,48)
  bounds(overview,width-158,boardY,52,48)
  plus.TextSize=22 minus.TextSize=22
  bounds(help,pad+82,boardY+vh-53,math.min(168,vw-pad*2-168),48)
  bounds(objective,pad+139,boardY,math.max(1,vw-2*pad-300),48)
  objective.Visible=vw>547
  bounds(journal,pad,boardY+vh-53,76,48)
  bounds(status,vw-pad-84,boardY+vh-53,84,48)
  bounds(drawer,vw-pad-80,boardY+vh-53,80,48)
  drawer.Visible=ui.page=="Lesson" and ui.s.battle.result==""
  bounds(note,pad+81,boardY+vh-53,math.max(100,vw-pad*2-169),48)
  note.TextSize=math.min(17,(vw<480 and 11 or 14)*large)
  bounds(panel,px,py,pw,ph)
  local inset=portrait.Visible and face+21 or 12
  bounds(portrait,10,7,face,face) bounds(band,inset,12,15,3)
  eyebrow.Visible=headerH>40 band.Visible=eyebrow.Visible
  bounds(eyebrow,inset+21,4,pw-inset-24,19)
  eyebrow.TextSize=10
  title.TextSize=math.min(short and 16 or 22,(short and 15 or 18)*large)
  bounds(title,inset,eyebrow.Visible and 20 or 0,pw-inset-8,headerH-(eyebrow.Visible and 18 or 0))
  desc.TextSize=math.min(short and 12 or 18,(short and 11 or 13)*large)
  bounds(desc,12,headerH,pw-24,dh)
  local sy=headerH+dh+4
  local gh=math.max(48,ph-sy-f-4)
  bounds(grid,10,sy,pw-20,gh)
  local z,last=0,0
  for i,o in grid:GetChildren() do
   local full=cols==1 or (primary and #items==3 and i==1)
   local idx=i-(primary and #items==3 and cols==2 and 2 or 1)
   local x=full and 0 or idx%2*(pw-17)/2
   local y=full and (i-1)*(row+7) or (math.floor(idx/2)+(primary and #items==3 and 1 or 0))*(row+7)
   local bw=full and pw-24 or (pw-31)/2
   local reserve=not side and o.Name==ui.cue and not ui.pref.skip and not ui.pref.paused and 52 or 0
   bw-=reserve
   bounds(o,2+x+reserve,2+y,bw,row)
   local no=o.Detail.Text==""
   bounds(o.Label,4,no and 0 or 1,bw-8,no and row or row*.54)
   bounds(o.Detail,4,row*.5,bw-8,row*.48)
   o.Label.TextSize=(bw<145 and 13 or 15)*large o.Detail.TextSize=(bw<145 and 11 or 12)*large
   last=y+row+4
  end
  grid.CanvasSize=off(0,last+2)
  bounds(back,10,ph-f+5,endTurn.Visible and (pw-27)*.43 or pw-20,48)
  bounds(endTurn,back.Visible and 17+(pw-27)*.43 or 10,ph-f+5,back.Visible and (pw-27)*.57 or pw-20,48)
  if not side and ui.cue=="End" and not back.Visible then bounds(endTurn,62,ph-f+5,pw-72,48) end
  refresh()
  lens:overlay(view,items)
  if travel(ui.page) or ui.page=="Research" or ui.page=="Invest" or ui.page=="Stats" or ui.page=="Overview" then
   for _,o in {marks,reset,plus,minus,overview,quick,status,journal,objective,note} do o.Visible=false end
  else
   marks.Visible=true reset.Visible=true plus.Visible=true minus.Visible=true status.Visible=not drawer.Visible
  end
 end
 local prefs=rs:WaitForChild("SkyPreferences")
 function ui:settings()
  local q=self.pref
  q.slot=self.slot q.actor=self.actor
  if board.full then q.x=board.center.X q.z=board.center.Y q.zoom=board.zoom end
  Audio.quiet(q.quiet)
  for name,key in {SFX="sfxOff",Music="musicOff",Ambience="ambientOff"} do
   if Audio.isOn(name)==(q[key]==true) then Audio.toggle(name) end
  end
  prefs:FireServer(q)
 end
 function ui:focusCell(i)
  local pos=star.point(self.s.battle,i)
  self:back() board.center=xy(pos.X,pos.Z) refresh()
 end
 function ui:timings()
  local function stamp(n) local v=gui:GetAttribute(n) return v and string.format("%.1fs",v/1000) or "—" end
  return "Ready "..stamp("ControlReady").." · Order "..stamp("FirstOrderMs").." · End "..stamp("FirstEndMs").." · Win "..stamp("FirstWinMs")
 end
 function ui:scores()
  if self.busy then return end
  self.busy=true
  local ok,q=pcall(function() return rs:WaitForChild("SkyScores",5):InvokeServer() end)
  self.busy=false self.rankings=ok and q or {offline=true}
  self:go("Scores")
 end
 local function scenes()
  local page=ui.page
  if page=="Confirm" then page=ui.history[#ui.history] end
  if page=="Plot" or page=="Build" then return "Yard" end
  if ui.s.mini and (travel(page) or page=="Scores" or page=="Codex" or page=="Lesson" or page=="Tactics" or page=="Guide" or page=="Defense" or page=="More" or page=="Overview" or page=="Invest" or page=="Stats" or page=="Reconcile" or page=="Research" or page=="Menu" or page=="Access" or page=="Sound" or page=="Log") then return "Battle" end
  return "Village"
 end
 function ui:draw()
  help.Visible=false
  local s,p=self.s,self.page
  if p~="Lesson" or (s.battle and s.battle.result~="") then self.folded=false end
  Audio.ceremony(travel(p) or p=="Research" or (s.battle and s.battle.result=="Victory"))
  gui:SetAttribute("Mode",p) gui:SetAttribute("Slot",self.slot) gui:SetAttribute("Revision",s.revision) gui:SetAttribute("Save",self.save)
  grid:ClearAllChildren() grid.CanvasPosition=Vector2.zero
  local h,d
  h,d,items=Actions.show(self)
  if self.cue and p=="Tactics" then table.sort(items,function(a,b) return a.id==self.cue and b.id~=self.cue end) end
  local titlePage=p=="Title" or p=="Load" or p=="Error"
  self.face=(s.mini and (p=="Lesson" or p=="Tactics" or p=="Guide")) or p=="Title"
  title.Text=h desc.Text=d
  local world=scenes()
  local b=s.battle
  if b and b.keep then
   local biome=T.eras[s.era or 1][1]
   if p=="Lesson" and not self.notice and b.result=="" then self.notice=biome.."  ·  "..(s.worker=="" and "Stock the keep" or "Hold through turn 8") end
  end
  local alert=T.danger(s)
  local label=self.face and (p=="Title" and "E2   /   FIRST LIGHT" or (self.pref.skip and "SUNWARD" or "CAPTAIN MIRA")) or (s.mini and "LANTERN REACH" or "SAFFRON").."   /   "..string.upper(self.save)
  eyebrow.Text=label
  eyebrow.TextColor3=hex(alert and "FFA595" or mint)
  local values={"T. "..s.turn,s.gold.." gold","Wood "..s.wood.."/"..B.limit(s,"wood")..(s.tasks.wood and "\n+"..s.tasks.wood.qty.." due" or ""),s.stone.." stone",s.diamonds.." gems",s.mythos.." Mythos"}
  if s.mini then values[4]="Keep "..s.battle.hp.." HP" values[1]="T. "..math.min(8,T.round(s)).."/8" end
  for i,v in values do header[i].Text=v end
  local done=s.mini and s.battle.result~=""
  back.Visible=not titlePage and #self.history>0 and p~="Reconcile"
  endTurn.Visible=not titlePage and not done and p~="Reconcile" and not travel(p) and p~="Scores" and p~="Codex" and p~="Overview" and p~="Access" and p~="Stats" and p~="Invest" and p~="Research" and p~="Confirm" and p~="Sound" and p~="Menu" and p~="Plot" and p~="Guide"
  back.Text=#self.history>0 and "Back" or "Main menu"
  menu.Visible=not titlePage
  quick.Visible=s.mini and not done and p~="Confirm" and p~="Error"
  quick.Text=world=="Battle" and "Village" or "Battle"
  overview.Visible=world=="Battle" and s.battle.keep~=nil and p~="Confirm" and p~="Reconcile"
  journal.Visible=not titlePage and p~="Confirm" and p~="Reconcile"
  menu.Visible=menu.Visible and p~="Reconcile" quick.Visible=quick.Visible and p~="Reconcile"
  objective.Text=s.era and ("Island "..s.era.." · "..(b.standard and "Hold through 8" or "Beacon by "..(s.era==2 and 4 or 5).." or −5 HP/turn")) or "Grow Saffron"
  local ready=0
  if s.mini then for _,u in s.battle.army do if u.k==1 and u.hp>0 and not u.used then ready+=1 end end end
  status.Text=s.mini and ("Ready  "..ready) or ""
  local cue=not self.folded and not self.pref.paused and not self.pref.skip and self.cue
  endTurn.BackgroundColor3=hex(cue=="End" and gold or tile)
  endTurn.TextColor3=hex(cue=="End" and ink or white)
  panel.Edge.Color=hex(self.pref.contrast and white or line)
  desc.TextColor3=hex(self.pref.contrast and white or muted)
  for i,a in items do
   local bright=cue==a.id or (p=="Confirm" and a.id=="Confirm")
   local o=button(grid,a.id,"",a.fn,bright and gold or tile)
   text(o,"Label",a.t,15,bright and ink or white)
   text(o,"Detail",a.sub,12,bright and "67421D" or muted,false,true)
  end
  if self.pref.skip or self.pref.paused then if p=="Lesson" and not done then title.Text="Lantern Reach" desc.Text="Hold for eight turns or defeat both attackers." end end
  lens:aim(cue and (cue=="End" and endTurn or grid:FindFirstChild(cue)))
  note.Visible=self.notice~=nil or s.mini
  note.Text=self.notice or (s.mini and (alert and "Rivals approaching" or "Hold through turn 8") or "")
  local key=({Mine="Mine",Labor="Grove",Build="Yard",Research="Gate"})[p] or "Palace"
  board:render(s,world,{simple=self.pref.simple,selected=key,kind=p=="Plot" and self.kind or nil,slot=self.plot,rot=self.rot,actor=p=="Tactics" and self.actor or nil,route=p=="Confirm" and self.quote.op=="Gather"})
  marks:ClearAllChildren()
  for name,t in board.targets do
   local o=text(marks,"Pin"..name,t.text,12,t.style=="gold" and ink or white)
   o.BackgroundColor3=hex(({gold=gold,friend="185457",iris="603579",rose="923A55",red="D34230",move=mint})[t.style] or ink)
   o.BackgroundTransparency=.06 make(o,"UICorner","Radius").CornerRadius=UDim.new(0,t.style=="move" and 20 or 8)
   outline(o,t.style=="friend" and gold or t.style=="move" and ink or t.style=="gold" and white or line)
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
  if #self.history==0 then self:load("Reach",true) return end
  self.page=table.remove(self.history) self:draw()
 end
 function ui:call(q)
  self.busy=true
  note.Text=q=="Load" and "Opening settlement…" or "Confirming order…" note.Visible=true
  local ok,a=pcall(function() return rpc:InvokeServer(self.slot,q) end)
  if not ok or not a or not a.state then
   self.notice=nil self.busy=false self:root(self.pending and "Reconcile" or "Error") return
  end
  self.s=a.state self.save=a.mode self.notice=a.problem
  if a.problem then self.pending=nil self.busy=false self:root(self.s.mini and "Lesson" or "Village") return end
  return a
 end
 function ui:load(slot,opening)
  self.slot=slot self.notice=nil self.pending=nil self.passed=false
  local a=self:call("Load")
  if not a then return end
  self.notice=self.s.caravan
  self.slot=self.s.mini and "Reach" or "Home"
  if a.preferences then self.pref=a.preferences end
  self.actor=1
  if self.pref.restore and self.pref.actor and self.s.mini then
   local u=self.s.battle.army[self.pref.actor]
   if u and u.k==1 and u.hp>0 and not u.used then self.actor=self.pref.actor end
  end
  self:root(opening and "Title" or self.s.mini and "Lesson" or "Village")
  home()
  if self.pref.restore and board.full and self.pref.x then
   board.zoom=math.clamp(self.pref.zoom or 1,.75,2.25)
   board.center=xy(math.clamp(self.pref.x,-22,22),math.clamp(self.pref.z or 0,-22,22)) refresh()
  end
  self.busy=false
  if not opening then self:settings() end
  audioStart() Audio.danger(T.danger(self.s))
  if not gui:GetAttribute("ControlReady") then gui:SetAttribute("ControlReady",math.floor((os.clock()-boot)*1000)) end
 end
 function ui:send(op,retry)
  if self.busy then return end
  local old=self.s
  if not retry then self.pending={op=op,id=game:GetService("HttpService"):GenerateGUID(false),rev=old.revision} end
  local a=self:call(self.pending)
  if not a then return end
  self.pending=nil
  if not gui:GetAttribute("FirstOrderMs") then gui:SetAttribute("FirstOrderMs",math.floor((os.clock()-boot)*1000)-gui:GetAttribute("ControlReady")) end
  local s=self.s
  if op=="Restart" or op=="Ascend" then self.passed=false home() end
  if op=="End" then
   local ms=math.floor((os.clock()-boot)*1000)-gui:GetAttribute("ControlReady")
   if not gui:GetAttribute("FirstEndMs") then gui:SetAttribute("FirstEndMs",ms) end
   if s.battle.result=="Victory" and not gui:GetAttribute("FirstWinMs") then gui:SetAttribute("FirstWinMs",ms) end
  end
  if not a.duplicate then
   local event="Reward"
   if op=="End" then
    if board.mode=="Village" and old.tasks.wood and not self.pref.still then board.home:deliver(true) end
    if old.battle and s.battle.result=="Victory" then event="Bloom"
    elseif old.battle and (s.battle.hp<old.battle.hp or s.battle.army[1].hp<old.battle.army[1].hp) then event="Impact"
    elseif old.tasks.wood then event="Reward"
    elseif s.mythos>old.mythos then event="Reveal" end
   elseif op:match("^Act:") then event=a.receipt.msg:find("Advanced") and "Step" or "Impact"
   elseif op:match("^Build:") then event="Gravel"
   elseif op=="Recruit" or op:match("^Levy:") then event="Hoof"
   elseif op=="Shield" then event="Aegis"
   elseif op=="Gather" or op=="Collect" then event="Latch"
   elseif op=="Hire" then event="Select" end
   Audio.cue(event)
  end
  self.notice=a.receipt.msg
  if op=="End" and old.attempts<s.attempts then self.notice="Search "..s.attempts.."   /   "..s.searchResult end
  if s.mini and op=="End" and s.log[1] then
   self.notice=a.receipt.msg.."   ·   Pit "..s.pit
   if not self.pref.captionsOff and T.danger(s) then self.notice..="   ·   Rival near" end
   if s.battle.hp<old.battle.hp then self.notice="Keep hit for "..(old.battle.hp-s.battle.hp).."  /  "..s.battle.hp.." HP" end
  end
  if op=="End" and old.tasks.wood and old.tasks.wood.left==1 then
   self.notice="Delivery · "..old.wood.." → "..s.wood.." wood  ·  "..s.pit.." at pit"
  end
  self:root(s.mini and "Lesson" or op=="End" and "Report" or "Village")
  if not self.pref.still and not a.duplicate then
   if s.battle and old.battle and op~="Restart" and op~="Ascend" then
    for _,unit in board.fx:GetChildren() do
     local index=unit:GetAttribute("ArmyIndex")
     if not index then continue end
     local u=s.battle.army[index] local past=old.battle.army[index]
     if past and past.i and u and u.i and past.i~=u.i and board.full then
      local target=unit:GetPivot()
      local diff=star.point(old.battle,past.i)-star.point(s.battle,u.i)
      task.spawn(function()
       for j=0,10 do
        if not unit.Parent then return end
        unit:PivotTo(target+diff*(1-j/10)+Vector3.new(0,math.sin(j*math.pi*.1)*.34,0))
        task.wait(.025)
       end
      end)
     end
    end
   end
   for i,k in {[2]="gold",[3]="wood"} do
    if old[k]~=s[k] then
     local node=header[i] local final=node.Text
     local delta=s[k]-old[k]
     local tag=text(top,"Change",string.format("%+d",delta),17,delta>0 and mint or "FFAA98")
     tag.BackgroundColor3=hex(ink) tag.BackgroundTransparency=.08 tag.ZIndex=5
     local x=node.Position.X.Offset+node.AbsoluteSize.X/2-23
     bounds(tag,x,32,46,25)
     task.spawn(function()
      for j=1,14 do
       if not tag.Parent then return end
       tag.Position=off(x,32-j*2) task.wait(.035)
      end
      tag:Destroy()
     end)
     task.spawn(function()
      for a=1,7 do
       if self.s~=s or not node.Parent then return end
       node.Text=math.round(old[k]+(s[k]-old[k])*a/7).." "..k
       task.wait(.04)
      end
      if self.s==s and node.Parent then node.Text=final end
     end)
    end
   end
  end
  self.busy=false self:settings()
 end
 function ui:select(k)
  self.folded=false
  if self.page=="Title" or self.page=="Reconcile" or self.page=="Error" or self.page=="Load" then return end
  self.notice=nil
  if board.mode=="Battle" then
   local b=self.s.battle
   if b.result~="" then return end
   if self.page~="Tactics" and b.sites then
    if k==b.sites[2] then
     if W.preview(self.s,"Gather") then self.quote={op="Gather",label="Gather wood"} self:go("Confirm") else self:go("Labor") end return
    elseif k==b.sites[4] then self:go("Mine") return
    elseif k==b.keep then self:go("Defense") return end
   end
   local u,n=T.at(b,k)
   if u and u.k==1 then
    if u.used then self.notice="This unit has already acted." self:draw() return end
    self.actor=n self:go("Tactics")
   elseif self.page=="Tactics" then
    self.quote={op="Act:"..self.actor..":"..k,label=u and ("Strike "..T.names[u.k]) or k==T.beacon(b) and not b.standard and "Move to beacon" or "Advance",desc=u and ("Deal "..T.hit(self.s,b.army[self.actor]).." damage. Rivals respond at turn end.") or k==T.beacon(b) and not b.standard and "First capture pays 4 gold per island." or "Use this turn’s action to move."}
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
 local pointer=require(rs.Gestures)(ui,gui,view,board,zoom,refresh,bind,{reset,plus,minus,quick,overview,journal,help,drawer},audioStart)
 local elapsed,t=0,0
 bind(game:GetService("RunService").Heartbeat,function(dt)
  elapsed+=dt
  lens:tick(dt,pointer() or ui.folded)
  if ui.pref.still or not ui.started or elapsed<.062 then return end
  t+=elapsed elapsed=0
  if board.mode=="Village" then board.home:drift(t) end
  if board.full and not ui.pref.simple then star.drift(board,t) end
  if portrait.Visible then mira:PivotTo(CFrame.new(0,.021*math.sin(t*2),0)*CFrame.Angles(0,.12+.105*math.sin(t),0)) end
 end)
 bind(bg:GetPropertyChangedSignal("AbsoluteSize"),layout)
 bind(game:GetService('GuiService'):GetPropertyChangedSignal('TopbarInset'),layout)
 require(rs.Helm)(ui,gui,grid,bind,board,refresh,zoom,home,audioStart)
 ui:load("Resume")
 ui.exit.Event:Wait()
 for _,l in links do l:Disconnect() end
 board:destroy() gui:Destroy() ui.exit:Destroy() Audio.board(false)
end
return start
