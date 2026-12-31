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
local WIcons=require(rs.Wayfinder)
local FieldArmy=require(rs.FieldArmy)
local Siege=require(rs.Siege)
local Region=require(rs.Marchlands)
local Chart=require(rs.MarchChart)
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
 pcall(function() game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Health,false) end)
 pcall(function() game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false) end)
 game:GetService("GuiService").TouchControlsEnabled=false
 local gui=make(pg,"ScreenGui","Cloudmarch")
 gui.ScreenInsets=Enum.ScreenInsets.DeviceSafeInsets gui.ResetOnSpawn=false gui.DisplayOrder=18 gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
 local bg=make(gui,"Frame","Sky","FFFFFF") bg.Size=UDim2.fromScale(1,1)
 bg.BackgroundTransparency=1 bg.Visible=false
 local view=make(gui,"ViewportFrame","Island") view.Size=bg.Size view.Active=true
 local marks=make(gui,"Frame","Targets") marks.ClipsDescendants=true
 local top=make(gui,"Frame","Treasury",ink,5) outline(top,line) top.Edge.Thickness=1.6
 local header={}
 for i,n in {"Turn","Gold","Wood","Stone","Diamonds","Mythos","Food"} do
  header[i]=text(top,n,"",15,({white,gold,"FFD2A1",muted,"90DFEF","FFB5D7","FFD0A3"})[i])
 end
 local panel=make(gui,"Frame","Card",card,6) outline(panel,line)
 local band=make(panel,"Frame","Ribbon",mint,2)
 local eyebrow=text(panel,"Chapter","SUNWARD    /    E2",11,mint,true)
 local title=text(panel,"Heading","Tribes of Cloudmarch",24,white,true)
 local desc=text(panel,"Instruction","Loading…",15,muted,true,true)
 local portrait=make(panel,"ViewportFrame","Captain","28526A",15)
 local specimen=make(panel,"ViewportFrame","Subject","15293B",10)
 specimen.Ambient=hex("D7DCE8") specimen.LightColor=hex("FFEDC4")
 local function preview(board,ui,id)
  specimen:ClearAllChildren() specimen.Visible=false
  if not id or not ui.s.battle.sites then return end
  local j=T.address(ui.s.battle,id)
  local _,n=T.at(ui.s.battle,id)
  local src=ui.page=="Crew" and board.fx:FindFirstChild("Crew"..ui.job) or j and board.fx:FindFirstChild(j==0 and "Fort" or "Works"..j)
  for _,o in board.fx:GetChildren() do
   if ui.page=="Crew" then break end
   if o:GetAttribute("Wildlife")==id or o:GetAttribute("Deposit")==id or n and o:GetAttribute("ArmyIndex")==n and not ui.pinSite then src=o break end
  end
  if not src or not src:IsA("Model") then return end
  local model=src:Clone()
  for _,obj in model:GetDescendants() do if obj:IsA("Highlight") or obj:IsA("Fire") or obj:IsA("Smoke") then obj:Destroy() end end
  local cam=Instance.new("Camera",specimen)
  local cf,sz=model:GetBoundingBox()
  cam.FieldOfView=36
  cam.CFrame=CFrame.lookAt(cf.Position+Vector3.new(.43,.54,1).Unit*sz.Magnitude*1.38,cf.Position)
  model.Parent=specimen specimen.CurrentCamera=cam specimen.Visible=true
 end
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
 -- Reject off-path input before changing selection, navigation or a server order.
 -- This preserves the current interaction and cannot undo an acknowledged save.
 function ui:mistake(reason)
  if self.step then
   self.correction=reason.." "..self.step.msg
   self:draw()
  end
 end
 function ui:allow(id)
  local step=self.step
  if not step then return true end
  if id=="SkipGuide" or id==step.id or id=="Plus" or id=="Minus" or id=="Back" or id=="Close" or id=="Menu" or id=="Tasks" or ((self.page=="Tasks" or self.page=="Menu") and id=="Pause") then
   self.correction=nil return true
  end
  local wrong=id:match("^Study_(.+)")
  local reason=wrong and ((B.tech[wrong] and B.tech[wrong][2] or wrong).." won’t unlock cutting.") or
   id=="End" and "Ending now skips your task." or id=="NextPad" and "That puts the worker farther away." or
   id:match("^Act_") and (step.n==2 and "That move misses the beacon." or "That is the wrong target.") or id:match("^Walk_") and "Moving would leave the trees." or
   id:match("^Claim") and "That’s a different harvest." or id=="World" and "Orders would leave this lesson." or "Choose the marked action."
  self:mistake(reason)
  return false
 end
 local function button(parent,id,str,f,c)
  local o=make(parent,"TextButton",id,c or tile,4)
  gradient(o,"FFFFFF",c==gold and "D79647" or "909996")
  o.Text=str o.TextSize=14 o.Font=Enum.Font.GothamBold o.TextColor3=hex(c==gold and ink or white)
  o.TextWrapped=true outline(o,c==gold and white or line)
  ui.handlers[o]=function()
   if ui.skipIntro then ui.skipIntro() end
   if ui.busy or not o.Parent or not o.Visible then return end
   if not ui:allow(id) then return end
   ui.notice=nil
   if not gui:GetAttribute("FirstChoiceMs") and gui:GetAttribute("ControlReady") then gui:SetAttribute("FirstChoiceMs",math.floor((os.clock()-boot)*1000)-gui:GetAttribute("ControlReady")) end
   audioStart()
   if id~="Drawer" then ui.folded=false end
   if id~="Confirm" and id~="End" then Audio.cue("Select") end
   f()
  end
  o.Activated:Connect(ui.handlers[o])
  o.MouseButton1Down:Connect(function()
   if ui.pref.still then return end
   local scale=o:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",o)
   scale.Scale=.966
   game:GetService("TweenService"):Create(scale,TweenInfo.new(.19,Enum.EasingStyle.Back),{Scale=1}):Play()
  end)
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
 local function refresh()
  if not ui.chartZoom then labels(board,marks,view,ui,bounds) end
  if board.listening and board.camera then
   local source=board.fx:FindFirstChild("Works"..board.listening)
   if source then Audio.distance((source:GetPivot().Position-board.camera.CFrame.Position).Magnitude) end
  end
 end
 local events=require(rs.EventFXService).bind(gui,ui,board,bind,refresh)
 local function home() board.center=Vector2.zero board.zoom=1 refresh() end
 local function zoom(n) if ui.chartZoom then ui.chartZoom(n) return end board.zoom=math.clamp(board.zoom*n,.75,2.25) refresh() end

 local plus=button(gui,"Plus","+",function() zoom(1.19) end)
 local minus=button(gui,"Minus","–",function() zoom(.84) end)
 local menu=button(top,"Menu","Menu",function() if ui.page=="Menu" then ui:back() else ui:go("Menu") end end)
 local back=button(panel,"Back","Back",function() ui:back() end)
 local endTurn=button(panel,"End","End turn",function() ui:send("End") end,tile)
 local quick=button(gui,"World","",function()
  if ui.page=="More" then ui:back() else ui.landSlot=nil ui:go("More") end
 end)
 local tasks=button(gui,"Tasks","Tasks",function()
  if ui.page=="Tasks" then ui:back() else ui.pages.Tasks=1 ui:go("Tasks") end
 end)
 local automation=button(gui,"Automation","Auto",function()
  if ui.page=="Automation" then ui:back() else ui:go("Automation") end
 end)
 local skipButton=button(gui,"SkipGuide","Skip",function()
  ui.pref.skip=true ui.correction=nil ui:settings() ui:root("Lesson")
 end)
 skipButton.Visible=false skipButton.ZIndex=9
 local count=text(tasks,"Count","",12,ink)
 count.BackgroundColor3=hex(mint) count.BackgroundTransparency=0 count.ZIndex=6
 make(count,"UICorner","Radius").CornerRadius=UDim.new(0,10)
 bounds(count,69,-4,23,21)
 local overview=button(gui,"Overview","Map",function() if ui.page=="Overview" then ui:back() else ui:go("Overview") end end)
 local journal=button(gui,"Journal","Journal",function() ui.pref.last=ui.s.revision ui:settings() ui:go("Log") end)
 local objective=text(gui,"Objective","",14,gold)
 local hardware=require(rs.Instruments)
 hardware.setup(top,panel,objective,header)

 -- Tapping a counter opens a quote. Only the server can accept it.
 local shortcuts={}
 local function offerOrder(q)
  if not q or ui.busy then return end
  if W.instant(ui.s,q.op) then ui:send(q.op) return end
  ui.quote=q ui:go("Confirm")
 end
 for _,i in {2,3,4,5,7} do
  local o=make(top,"TextButton","Claim"..header[i].Name)
  o.Text="" o.AutoButtonColor=false o.ZIndex=4 o.Visible=false
  shortcuts[i]=o
  local function open()
   if not o.Visible or ui.busy then return end
   if ui.skipIntro then ui.skipIntro() end
   if not ui:allow(o.Name) then return end
   ui.folded=false ui.notice=nil
   audioStart() Audio.cue("Select")
   if o:GetAttribute("Full") then ui:go("Ledger") else offerOrder(ui.shortcuts[i]) end
  end
  o.Activated:Connect(open) ui.handlers[o]=open
 end
 local status=text(gui,"Status","",13,mint)
 local items={} local allItems={}
 local gs=game:GetService("GuiService")
 local layout
 local function fit(o,minimum)
  local limit=o:FindFirstChild("TypeLimit") or make(o,"UITextSizeConstraint","TypeLimit")
  limit.MinTextSize=minimum limit.MaxTextSize=math.max(minimum,o.TextSize)
  o.TextScaled=true
 end
 local drawer=button(gui,"Drawer","Hide",function()
  ui.folded=not ui.folded ui:draw()
 end)
 drawer.ZIndex=7
 local function travel(p) return p=="Eras" or p=="Crests" or p=="Record" end
 layout=function()
  local w,h=bg.AbsoluteSize.X,bg.AbsoluteSize.Y
  if w<100 or h<100 then return end
  local short=h<515 and w>=545
  local desktop=h>=515 and (w>=784 or w>=590 and w>=h*.88)
  local side=short or desktop
  local pad=w<784 and 6 or 12
  local large=ui.pref.large and 1.5 or 1
  local topY=math.max(49,gs:GetGuiInset().Y+2)
  local th=short and 48 or 54
  local boardY=topY+th+4
  local tw=math.min(862,w-pad*2)
  bounds(top,(w-tw)/2,topY,tw,th)
  local n=7
  local cw=(tw-67)/n
  for i,o in header do
   o.Visible=i<=n o.TextSize=math.min(cw<84 and 13 or 20,(cw<85 and 12 or 15)*large)
   bounds(o,(i-1)*cw,0,cw,th)
   hardware.gauge(o,cw,th,i,large) fit(o,10)
   if shortcuts[i] then bounds(shortcuts[i],(i-1)*cw,0,cw,th) end
  end
  bounds(menu,tw-68,4,64,th-8)
  local pw=side and math.min(288,math.floor(w*((short or w<784) and .374 or .34))) or math.min(w-2*pad,540)
  local space=h-boardY-pad
  local face=short and 0 or 50
  portrait.Parent=panel
  portrait.Visible=ui.face and face>0 and not ui.pref.skip and not ui.pref.paused
  local f=(back.Visible or endTurn.Visible) and 62 or 4
  local headerH=short and 36 or 64
  local dh=short and 35 or math.ceil((ui.blocked and 74 or 52)*large)
  local row=math.ceil(54*(short and math.min(large,1.1) or large))
  local primary=ui.page=="Lesson" and ui.s.battle and ui.s.battle.result==""
  local cols=(ui.page=="Tasks" or #items==1 or ui.page=="Confirm" or ui.page=="Log" or ui.pref.large) and 1 or 2
  local rows=math.ceil(#items/cols)
  if primary and #items==3 and cols==2 then rows=2 end
  local target=headerH+dh+f+rows*(row+7)+10
  local ph=side and math.min(space,math.max(231,target)) or math.min(space-76,math.min(math.max(target,225),math.max(228,h*.425)))
  if ph<285 and not short and not specimen.Visible then headerH=46 dh=39 face=36 end
  if not ui.pref.large and rows<=2 and ph<285 and not specimen.Visible then
   headerH=math.min(headerH,36) dh=math.min(dh,34) face=math.min(face,30)
   row=math.clamp(math.floor((ph-headerH-dh-f-10)/math.max(1,rows))-7,44,row)
  end
  if ph<206 then headerH=26 dh=math.max(18,ph-150) end
  if rows==3 and ph<target and not ui.pref.large and not short then
   headerH=42 dh=38 face=34 row=math.clamp(math.floor((ph-headerH-dh-f-8)/3)-7,43,54)
  end
  if (ui.blocked or ui.page=="Troop" or ui.page=="Queue") and ph>=215 then
   headerH=math.min(headerH,48) dh=math.min(ph-headerH-f-62,math.max(dh,64))
  end
  local px=side and w-pad-pw or (w-pw)/2
  local py=side and boardY+(space-ph)*.5 or h-ph-pad
  if ui.folded then px=w+6 py=h end
  drawer.Visible=ui.page=="Lesson" and not ui.busy or ui.folded
  drawer.Text=ui.folded and "Orders" or "Hide"
  panel.Visible=not ui.folded
  local vw=side and px-6 or w local vh=side and h-boardY or py-boardY
  if primary or ui.page=="Research" then vw=w vh=h-boardY end
  if ui.page=="Research" then panel.Visible=false end
  bounds(view,0,boardY,vw,vh)
  marks.Size=view.Size marks.Position=view.Position
  local compact=vh<173
  bounds(quick,pad,boardY,86,compact and 39 or 48)
  bounds(tasks,pad,boardY+(compact and 42 or 54),86,compact and 39 or 48)
  tasks.Visible=quick.Visible and ui.s.battle and ui.s.battle.field~=nil and vh>=138
  bounds(automation,pad,boardY+(compact and 84 or 108),86,compact and 39 or 48)
  automation.Visible=tasks.Visible and not ui.step
  local width=vw-pad
  bounds(plus,width-48,boardY,48,48) bounds(minus,width-101,boardY,48,48)
  bounds(overview,width-158,boardY,52,48)
  plus.TextSize=22 minus.TextSize=22
  bounds(help,pad+82,boardY+vh-53,math.min(168,vw-pad*2-168),48)
  local gauge=math.min(376,math.max(1,vw-2*pad-264))
  bounds(objective,math.min((vw-gauge)/2,vw-pad-164-gauge),boardY+4,gauge,37)
  hardware.objective(objective,ui.s,gauge)
  objective.Visible=vw>547 and ui.s.battle~=nil
  bounds(journal,pad,boardY+vh-53,76,48)
  bounds(status,vw-pad-84,boardY+vh-53,84,48)
  bounds(drawer,vw-pad-80,boardY+vh-53,80,48)
  drawer.Visible=ui.page=="Lesson" and ui.s.battle.result==""
  if ui.step then
   journal.Visible=false status.Visible=false
   bounds(note,pad,boardY+vh-53,math.max(100,vw-pad*2),48)
  else bounds(note,pad+81,boardY+vh-53,math.max(100,vw-pad*2-169),48) end
  note.TextSize=math.min(17,(vw<480 and 11 or 14)*large)
  if ui.step then fit(note,9) else note.TextScaled=false end
  bounds(panel,px,py,pw,ph)
  local tileSize=math.min(54,headerH-4)
  bounds(specimen,9,3,tileSize,tileSize)
  local inset=specimen.Visible and tileSize+18 or portrait.Visible and face+21 or 12
  bounds(portrait,10,7,face,face) bounds(band,inset,12,15,3)
  eyebrow.Visible=headerH>40 band.Visible=eyebrow.Visible
  bounds(eyebrow,inset+21,4,pw-inset-24,19)
  eyebrow.TextSize=10
  title.TextSize=math.min(short and 16 or 22,(short and 15 or 18)*large)
  bounds(title,inset,eyebrow.Visible and 20 or 0,pw-inset-8,headerH-(eyebrow.Visible and 18 or 0))
  desc.TextSize=math.min(short and 12 or 18,(short and 11 or 13)*large)
  bounds(desc,12,headerH,pw-24,dh)
  fit(desc,10) fit(title,11) fit(note,10)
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
   local reserve=not side and (full or bw>=177) and o.Name==ui.cue and not ui.pref.skip and not ui.pref.paused and 52 or 0
   bw-=reserve
   bounds(o,2+x+reserve,2+y,bw,row)
   local no=o.Detail.Text==""
   local medal=o:FindFirstChild("Medal")
   if medal then medal.Visible=bw>=116 medal.Position=off(4,(row-34)/2) end
   local shift=medal and medal.Visible and 39 or 4
   bounds(o.Label,shift,no and 0 or 1,bw-shift-4,no and row or row*.54)
   bounds(o.Detail,shift,row*.5,bw-shift-4,row*.48)
   o.Label.TextSize=(bw<145 and 13 or 15)*large o.Detail.TextSize=(bw<145 and 11 or 12)*large
   if ui.page=="Tasks" then
    local px=shift+9
    bounds(o.Label,px,3,bw-px-24,row*.48)
    bounds(o.Detail,px,row*.49,bw-px-24,row*.45)
    o.Label.TextXAlignment=Enum.TextXAlignment.Left o.Detail.TextXAlignment=Enum.TextXAlignment.Left
   end
   fit(o.Label,10) fit(o.Detail,9)
   last=y+row+4
  end
  grid.CanvasSize=off(0,last+2)
  bounds(back,10,ph-f+5,endTurn.Visible and (pw-27)*.43 or pw-20,48)
  bounds(endTurn,back.Visible and 17+(pw-27)*.43 or 10,ph-f+5,back.Visible and (pw-27)*.57 or pw-20,48)
  if not side and ui.cue=="End" and not back.Visible then bounds(endTurn,62,ph-f+5,pw-72,48) end
  grid.ScrollingEnabled=not ui.step or ui.page=="Tasks"
  grid.Visible=not primary title.Visible=not primary desc.Visible=not primary
  drawer.Visible=false
  if primary then
   eyebrow.Visible=false band.Visible=false back.Visible=false
   portrait.Parent=gui
   portrait.Visible=not ui.pref.skip and not ui.pref.paused and w>=570
   if portrait.Visible then bounds(portrait,pad,h-55,48,48) end
   local ew=math.min(145,w*.29)
   bounds(panel,w-pad-ew,h-56,ew,50)
   bounds(endTurn,2,2,ew-4,46)
   journal.Visible=false
   local x0=portrait.Visible and 54 or 0
   bounds(note,pad+x0,h-56,w-pad*2-ew-8-x0,50)
   bounds(help,pad,h-56,math.min(184,w-pad*2-ew-8),50)
  end
  if ui.step then status.Visible=false end
  skipButton.Visible=ui.step~=nil and not ui.busy
  if ui.page=="Research" then bounds(skipButton,pad,boardY,75,39)
  else bounds(skipButton,pad,boardY+(tasks.Visible and (compact and 84 or 108) or (compact and 42 or 54)),75,39) end
  refresh()
  lens:overlay(view,allItems)
  if travel(ui.page) or ui.page=="Codex" or ui.page=="Research" or ui.page=="Invest" or ui.page=="Stats" or ui.page=="Overview" then
   for _,o in {marks,plus,minus,overview,quick,tasks,automation,status,journal,objective,note} do o.Visible=false end
  else
   marks.Visible=true plus.Visible=true minus.Visible=true status.Visible=not primary
   if Region.views[ui.page] then overview.Visible=false end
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
 function ui:postcard(share)
  local cs=game:GetService("CaptureService")
  local function errorMessage()
   note.Text="Capture unavailable here. Use your device screenshot to keep this view."
   note.Visible=true
  end
  local ok=pcall(function()
   cs:TakeScreenshotCaptureAsync(function(result,capture)
    if result~=Enum.ScreenshotCaptureResult.Success or not capture then errorMessage() return end
    gui:SetAttribute("PostcardReady",true)
    if game:GetService("RunService"):IsStudio() then
     note.Text="Preview ready · gallery prompts run on supported Roblox devices."
     note.Visible=true return
    end
    local opened=pcall(function()
     if share then cs:PromptShareCapture(Content.fromObject(capture),"",function() end,function() end)
     else cs:PromptSaveCapturesToGallery({capture},function() end) end
    end)
    if not opened then errorMessage() end
   end,{UICaptureMode=Enum.UICaptureMode.All})
  end)
  if not ok then errorMessage() end
 end
 function ui:scores()
  if self.busy then return end
  self.busy=true
  local ok,q=pcall(function() return rs:WaitForChild("SkyScores",5):InvokeServer() end)
  self.busy=false self.rankings=ok and q or {offline=true}
  self:go("Scores")
 end
 local function scenes()
  if ui.s.mini then return "Battle" end
  return "Village"
 end
 function ui:draw()
  help.Visible=false
  local s,p=self.s,self.page
  if p~="Lesson" or (s.battle and s.battle.result~="") then self.folded=false end
  self.chartZoom=nil
  local previousChart=board.chart
  board.chart=nil board.chartFocus=nil
  local regional=s.route and (Region.views[p] or p=="Confirm" and self.quote and Region.pages[self.quote.op:split(":")[1]])
  Audio.ceremony(regional or travel(p) or p=="Research" or (s.battle and s.battle.result=="Victory"))
  gui:SetAttribute("Mode",p) gui:SetAttribute("Slot",self.slot) gui:SetAttribute("Revision",s.revision) gui:SetAttribute("Save",self.save)
  grid:ClearAllChildren() grid.CanvasPosition=Vector2.zero
  local h,d
  h,d,items=Actions.show(self)
  local field=s.battle and s.battle.field
  local inPath=({Lesson=true,Tactics=true,Inspect=true,SitePlan=true,Crew=true,Research=true,Confirm=true,Tasks=true,Menu=true,Defense=true,Train=true,Troop=true})[p]
  self.step=inPath and Actions.timeline(self) or nil
  if field then self.cue=nil self.mapCue=nil end
  if field and not self.step and p~="Tasks" then
   local previewUI=setmetatable({page="Tasks"},{__index=self})
   Actions.show(previewUI)
   self.readyCount=previewUI.readyCount
  end
  count.Visible=not self.step and (self.readyCount or 0)>0
  count.Text=tostring(self.readyCount or 0)
  if self.step then
   if self.correction then lens:remind() end
   self.folded=false
   local step=self.step
   self.cue=step.id
   self.mapCue=step.tile
   if p~="Confirm" and p~="Lesson" then d=self.correction or step.msg end
   -- Only the required action and safe navigation stay in the card.
   if step.id and step.id~="Back" and p~="Research" and p~="Tasks" and step.id~="End" then
    local chosen
    for _,it in items do if it.id==step.id then chosen=it break end end
    if chosen then items={chosen} end
   end
  else self.correction=nil end
  gui:SetAttribute("LessonStep",self.step and self.step.n or nil)
  gui:SetAttribute("LessonTarget",self.step and self.step.target or nil)
  gui:SetAttribute("LessonIsland",self.step and s.era or nil)
  gui:SetAttribute("Correction",self.correction)
  if self.cue and (p=="Tactics" or p=="Crew") then table.sort(items,function(a,b) return a.id==self.cue and b.id~=self.cue end) end
  local titlePage=p=="Title" or p=="Load" or p=="Error"
  self.face=(s.mini and (p=="Lesson" or p=="Tactics" or p=="Guide")) or p=="Title"
  allItems=items
  -- The overlays keep the complete list when the tray is paged.
  if p=="Research" then items={}
  elseif #allItems>6 and p~="Tasks" then
   self.pages=self.pages or {}
   local count=math.ceil(#allItems/4)
   local page=math.clamp(self.pages[p] or 1,1,count)
   items={}
   for i=4*page-3,4*page do
    if allItems[i] then table.insert(items,allItems[i]) end
   end
   for _,dir in {-1,1} do
    local target=page+dir
    if target>=1 and target<=count then
     table.insert(items,{id=dir==1 and "NextPage" or "PrevPage",t=dir==1 and "Next ›" or "‹ Previous",sub=page.." / "..count,fn=function()
      self.pages[p]=target self:draw()
     end})
    end
   end
  end
  title.Text=h desc.Text=d
  local world=scenes()
  local b=s.battle
  if b and b.keep then
   local biome=T.eras[s.era or 1][1]
   if p=="Lesson" and not self.notice and b.result=="" then self.notice=biome.."  ·  "..(s.worker=="" and "Stock the keep" or "Hold through turn 8") end
  end
  local alert=T.danger(s) or (s.siege~=nil and s.siege.live~=nil) or (s.corps~=nil and s.corps.foe~=nil)
  local label=p=="Inspect" and "FIELD REPORT" or p=="Confirm" and (self.blocked and "WHAT YOU NEED" or "CONFIRM ACTION") or self.face and (p=="Title" and "E5   /   EAST GATE" or (self.pref.skip and "SUNWARD" or "CAPTAIN MIRA")) or (s.mini and "LANTERN REACH" or string.upper(s.village)).."   /   "..string.upper(self.save)
  eyebrow.Text=regional and ("WORLD TURN   /   "..s.turn) or label
  eyebrow.TextColor3=hex(alert and "FFA595" or mint)
  local values={s.mini and math.min(8,T.round(s)).."/8" or s.turn,s.gold,s.wood.."/"..B.limit(s,"wood"),s.stone.."/"..B.limit(s,"stone"),s.diamonds,s.mythos,s.food}
  for i,value in values do
   local cell=header[i]
   cell.Text=tostring(value)
   local resource=i==3 and "wood" or i==4 and "stone"
   if resource then
    cell.BackgroundColor3=hex("962438")
    cell.BackgroundTransparency=s[resource]>=B.limit(s,resource) and .05 or 1
   end
  end
  self.offers={} self.shortcuts={}
  if ({Inspect=true,Lesson=true,More=true,Village=true,Supplies=true,Labor=true,Mine=true,Seam=true,Works=true,Ledger=true})[p] then
   for _,siteId in {1,2,3,5,6,9,14} do
    local q=W.offer(s,siteId)
    if q then self.offers[siteId]=q self.shortcuts[q.index]=self.shortcuts[q.index] or q end
   end
  end
  for i,hit in shortcuts do
   local q=self.shortcuts[i]
   local res=i==3 and "wood" or i==4 and "stone"
   local full=res and not self.step and p~="Confirm" and s[res]>=B.limit(s,res)
   hit:SetAttribute("Full",full or false)
   hit.Visible=q~=nil or full==true header[i].Ready.Visible=q~=nil
   hit:SetAttribute("Amount",q and q.amount or nil)
  end
  local done=s.mini and s.battle.result~=""
  back.Visible=not titlePage and #self.history>0 and p~="Reconcile"
  endTurn.Visible=p~="Postcard" and not titlePage and not done and p~="Reconcile" and not travel(p) and p~="Scores" and p~="Codex" and p~="Overview" and p~="Access" and p~="Listening" and p~="Display" and p~="Guidance" and p~="Privacy" and p~="Stats" and p~="Invest" and p~="Research" and p~="Confirm" and p~="Sound" and p~="Menu" and p~="Plot" and p~="Guide"
  if p=="Tasks" and Actions.timeline(self) then endTurn.Visible=false end
  if p=="Chronicle" then endTurn.Visible=false end
  endTurn.Text=s.siege and s.siege.live and (p=="ReviewWall" and "Resolve turn" or "Review siege") or "End turn"
  back.Text=#self.history>0 and "Back" or "Main menu"
  menu.Visible=not titlePage
  quick.Visible=s.mini and not done and p~="Confirm" and p~="Error"
  quick.Text="Orders"
  overview.Visible=world=="Battle" and s.battle.keep~=nil and p~="Confirm" and p~="Reconcile"
  journal.Visible=not titlePage and p~="Confirm" and p~="Reconcile"
  menu.Visible=menu.Visible and p~="Reconcile" quick.Visible=quick.Visible and p~="Reconcile"
  objective.Text=s.era and ("Island "..s.era.." · "..(b.standard and "Hold through 8" or "Beacon by "..(s.era==2 and 4 or 5).." or −5 HP/turn")) or "Grow Saffron"
  local ready=0
  if s.mini then for _,u in s.battle.army do if u.k==1 and u.hp>0 and not u.used then ready+=1 end end end
  status.Text=s.mini and not done and ("Ready  "..ready) or ""
  if done then objective.Text="Island "..(s.era or 1).." · "..(b.result=="Victory" and "Secured" or "Keep lost") end
  if p=="Lesson" and not done and self.cue=="Defense" and not b.standard then
   local readyUnit=false
   for _,u in b.army do if u.k==1 and u.hp>0 and not u.used then readyUnit=true break end end
   if not readyUnit then self.cue="End" d="Your troops have acted. End turn to ready them." end
  end
  local cue=not self.folded and not self.pref.paused and not self.pref.skip and self.cue
  endTurn.BackgroundColor3=hex(cue=="End" and gold or tile)
  endTurn.TextColor3=hex(cue=="End" and ink or white)
  panel.Edge.Color=hex(self.pref.contrast and white or line)
  desc.TextColor3=hex(self.pref.contrast and white or muted)
  for i,a in items do
   local bright=(p=="More" and a.id=="Research") or cue==a.id or (p=="Confirm" and a.id=="Confirm")
   local o=button(grid,a.id,"",a.fn,bright and gold or tile)
   if a.icon then lens:portrait(o,a.icon,a.locked) else WIcons.small(o,a.id) end
   if p=="Tasks" then
    o:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(0,11)
    o.Edge.Color=hex("658893")
    local dot=make(o,"Frame","Available",mint,4) dot.Position=UDim2.new(1,-16,.5,-3) dot.Size=off(6,6)
   end
   text(o,"Label",a.t,15,bright and ink or white)
   text(o,"Detail",a.sub,12,bright and "67421D" or muted,false,true)
  end
  if self.pref.skip or self.pref.paused then if p=="Lesson" and not done then title.Text="Lantern Reach" desc.Text="Hold for eight turns or defeat both attackers." end end
  lens:aim(cue and (cue=="End" and endTurn or cue=="Back" and back or grid:FindFirstChild(cue)))
  note.Visible=self.notice~=nil or s.mini
  note.Text=self.notice or (done and (b.result=="Victory" and "Island secured" or "Keep lost") or s.mini and (alert and "Rivals approaching" or "Hold through turn 8") or "")
  if p=="Postcard" then
   note.Visible=true note.Text=s.village.."  /  "..T.eras[s.era][1].."   ·   "..s.crowns..(s.crowns==1 and " crown" or " crowns").."   ·   "..W.points(s).." points"
  end
  if p=="Trade" or p=="Works" then
   local site=self.trade or 1
   status.Text="Level "..B.tier(s,site)
  end
  local key=({Mine="Mine",Labor="Grove",Build="Yard",Research="Gate"})[p] or "Palace"
  local site=p=="Trade" and self.trade or p=="Mine" and 1 or p=="Seam" and 2 or p=="Labor" and 3 or nil
  Audio.industry(site,site and B.tier(s,site) or 1,B.industry(s),board.zoom)
  board.listening=site
  board.motionOff=self.pref.still
  if board.halo then board.halo.Enabled=not self.pref.simple and not self.pref.contrast end
  if self.step and p~="Lesson" then
   journal.Visible=false status.Visible=false
  end
  if self.blocked then note.Text="No resources spent" elseif field and self.step then
   note.Text="Mira  ·  "..(self.correction or self.step.msg)
  elseif field and p=="Lesson" and not done then
   note.Text=self.notice or d
  elseif p=="Lesson" and not done and not self.pref.skip and not self.pref.paused then
   local hint=({Hire="Tap the woodcutters to hire a worker.",Gather="Tap the log symbol to gather wood.",Collect="Tap the gold cart to bring gold home.",Invest="Tap the palace to compare investments.",Salvage="Tap the palace to salvage wood.",Defense=b.standard and "Select the palace to shield your people." or "Select a soldier and take the beacon.",End=d})[cue]
   note.Text=(self.notice and self.notice:find("·") and "" or self.notice and self.notice.."   " or "").."Mira  ·  "..(hint or d)
  end
  if not self.step and s.siege and s.siege.live and p=="Lesson" then
   note.Text="East gate · "..s.siege.hp.." HP · Review siege before ending turn"
  end
  if not self.step and p=="Lesson" and s.corps and not done then
   local warning=FieldArmy.warning(s)
   if warning then note.Text=warning.." · Orders → Field army" end
  end
  local focus=p=="Walls" and self.edge or p=="SitePlan" and self.pad or p=="Crew" and b.field.crew[tostring(self.job)].i or (p=="Inspect" or p=="Confirm" and self.history[#self.history]=="Inspect") and self.focusId or p=="Tactics" and b.army[self.actor].i or nil
  board:render(s,world,{focus=focus,cue=not self.pref.skip and not self.pref.paused and self.mapCue or nil,worker=p=="Crew" and self.job or nil,pads=self.padList,pad=self.pad,plan=self.job,offers=self.offers,trade=p=="Trade" and self.trade or nil,simple=self.pref.simple,selected=key,kind=p=="Plot" and self.kind or nil,slot=self.plot,rot=self.rot,actor=p=="Tactics" and self.actor or nil,route=p=="Confirm" and self.quote.op=="Gather"})
  marks:ClearAllChildren()
  local guideId=not self.pref.skip and not self.pref.paused and self.mapCue or nil
  if p=="Lesson" and not self.step and not guideId and cue and b and b.sites then
   if cue=="Gather" or cue=="Hire" then guideId=b.sites[2]
   elseif cue=="Collect" then guideId=b.sites[4]
   elseif cue=="Invest" or cue=="Salvage" or cue=="Defense" then
    guideId=b.keep
    if cue=="Defense" and not b.standard then
     for _,u in b.army do if u.k==1 and not u.used and u.hp>0 then guideId=u.i break end end
    end
   end
  elseif p=="Tactics" and not b.field and cue then guideId=tonumber(cue:match("_(%d+)$")) end
  if regional then Chart.draw(marks,self,button,board) end
  if previousChart then previousChart:Destroy() end
  for name,t in board.targets do
   if self.chartZoom then break end
   if t.raw then continue end
   local o=text(marks,"Pin"..name,t.text,12,t.style=="gold" and ink or white)
   o.BackgroundColor3=hex(({owned="103868",lost="87272C",gold=gold,friend="185457",iris="603579",rose="923A55",red="165EAE",move="4BB6FF"})[t.style] or ink)
   o.BackgroundTransparency=.06 make(o,"UICorner","Radius").CornerRadius=UDim.new(0,t.style=="move" and 20 or 3)
   if t.offer then o.BackgroundColor3=hex("15283C") o.Radius.CornerRadius=UDim.new(0,9) end
   hardware.pin(o,t)
   outline(o,t.offer and "FFCE74" or t.style=="owned" and "48B1FF" or t.style=="lost" and "FF6654" or t.style=="friend" and gold or t.style=="move" and ink or t.style=="gold" and white or line)
  end
  preview(board,self,focus)
  if guideId and marks:FindFirstChild("Pin"..guideId) then lens:aim(marks["Pin"..guideId]) end
  if self.started then
   Audio.danger(alert) Audio.focus(world=="Battle" and 3 or p=="Mine" and 4 or p=="Labor" and 2 or 1)
  end
  layout()
 end
 function ui:root(p)
  self.focusId=nil self.landSlot=nil self.history={} self.pages={} self.page=p self:draw()
 end
 function ui:go(p)
  if p~=self.page then table.insert(self.history,self.page) end
  if p=="Tasks" then self.pages.Tasks=1 end
  self.page=p self:draw()
 end
 function ui:back()
  if #self.history==0 then self:load("Reach",true) return end
  self.correction=nil self.page=table.remove(self.history) self:draw()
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
  if not self.step and self.pref.restore and board.full and self.pref.x then
   board.zoom=math.clamp(self.pref.zoom or 1,.75,2.25)
   board.center=xy(math.clamp(self.pref.x,-22,22),math.clamp(self.pref.z or 0,-22,22)) refresh()
  end
  self.busy=false
  if not opening then self:settings() end
  audioStart() Audio.danger(T.danger(self.s) or (self.s.siege~=nil and self.s.siege.live~=nil) or (self.s.corps~=nil and self.s.corps.foe~=nil))
  if not gui:GetAttribute("ControlReady") then gui:SetAttribute("ControlReady",math.floor((os.clock()-boot)*1000)) end
 end
 function ui:send(op,retry)
  if self.busy or self.harbour then return end
  if not retry and op=="End" and self.s.siege and self.s.siege.live and self.page~="ReviewWall" then self:go("ReviewWall") return end
  if not retry and not (op=="Restart" and self.s.era==2 and self.s.battle.result=="Victory") then
   if self.step and (self.step.op~=op or (self.step.id~="Confirm" and not W.instant(self.s,op) and self.step.id~="End")) then self:mistake("That would skip a step.") return end
   if not self.step and Actions.timeline(self) then
    self:root("Lesson") self:mistake("Finish this step or pause in Tasks.") return
   end
  end
  self.correction=nil
  local old=self.s
  if not retry then self.pending={op=op,id=game:GetService("HttpService"):GenerateGUID(false),rev=old.revision} end
  local a=self:call(self.pending)
  if not a then return end
  self.pending=nil
  if not gui:GetAttribute("FirstOrderMs") then gui:SetAttribute("FirstOrderMs",math.floor((os.clock()-boot)*1000)-gui:GetAttribute("ControlReady")) end
  local s=self.s
  if op=="End" and old.study~="" and s.tech[old.study] then
   self.newTrade=nil
   for j,v in T.jobs do if v[1]==old.study then self.newTrade=j break end end
  elseif op:match("^Place:") or op=="Ascend" or op=="Restart" then self.newTrade=nil end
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
   elseif Siege.ops[op:split(":")[1]] then
    event=({Arm="Latch",Battery="Gravel",StoneWall="Gravel",Works="Gravel",Assault="Hoof",Screen="Aegis",Fuse="Reveal"})[op:split(":")[1]] or "Select"
   elseif FieldArmy.ops[op:split(":")[1]] then
    local key=op:split(":")[1]
    event=({Fight="Impact",Sortie="Impact",MarchUnit="Step",Deploy="Hoof",Ward="Gravel",AimRail="Aegis",Medicine="Reveal",Book="Latch"})[key] or "Reward"
   elseif op:match("^Act:") then event=a.receipt.msg:find("Advanced") and "Step" or "Impact"
   elseif op:match("^Walk:") then event="Step"
   elseif op:match("^Train:") then event="Hoof"
   elseif op:match("^Build:") or op:match("^Place:") or op:match("^Wall:") then event="Gravel"
   elseif op=="Recruit" or op:match("^Levy:") then event="Hoof"
   elseif op=="CloseRoad" or op=="Volley" then event="Impact"
   elseif op:match("^MoveScout:") then event="Step"
   elseif op:match("^Deposit:") or op:match("^Withdraw:") or op=="ToggleGate" then event="Latch"
   elseif op=="Sail" or op=="Light" then event="Reveal"
   elseif op=="SendTimber" or op=="UsePort" then event="Latch"
   elseif op=="MendRoad" or op=="CharterIris" then event="Bloom"
   elseif op=="Shield" then event="Aegis"
   elseif op=="Gather" or op=="Collect" then event="Latch"
   elseif op=="Hire" then event="Select" end
   if op=="End" and old.siege and old.siege.live then
    self.gateHit=s.siege.impact
    local urgent=s.corps and FieldArmy.warning(s)
    event=urgent and "Aegis" or self.gateHit and "Impact" or not s.siege.live and "Bloom" or "Step"
   end
   if op=="End" and old.siege and old.siege.live then Audio.siegeCue(event) else Audio.cue(event) end
  end
  self.notice=a.receipt.msg
  if s.corps and old.corps and s.corps.victories>old.corps.victories and not a.duplicate then Audio.cue("Bloom") end
  if s.corps and old.corps and old.corps.broken and not s.corps.broken and not a.duplicate then Audio.cue("Latch") end
  if s.mini and op=="End" and s.log[1] then
   self.notice=a.receipt.msg.."   ·   Pit "..s.pit
   if not self.pref.captionsOff and T.danger(s) then self.notice..="   ·   Rival near" end
   if s.battle.hp<old.battle.hp then self.notice="Keep hit for "..(old.battle.hp-s.battle.hp).."  /  "..s.battle.hp.." HP" end
  end
  if op=="End" and old.tasks.wood and old.tasks.wood.left==1 then
   self.notice="Delivery · "..old.wood.." → "..s.wood.." wood  ·  "..s.pit.." at pit"
  end
  if op=="End" and old.attempts<s.attempts then self.notice="Search "..s.attempts.."   /   "..s.searchResult end
  if op=="End" and s.battle and not self.step then
   for _,entry in s.log do
    if type(entry)~="table" or not entry.turn or not entry.text or entry.turn<old.turn then break end
    if entry.text:find("hit your") then self.notice=entry.text break end
   end
   for _,resource in {"wood","stone"} do
    if s[resource]>=B.limit(s,resource) and old[resource]<B.limit(old,resource) then
     self.notice="Storage full · Tap "..resource.." to expand"
     break
    end
   end
  end
  if op=="End" and s.battle and s.battle.result~="" then self.notice=s.battle.result.."  ·  "..s.village.."  ·  "..s.crowns..(s.crowns==1 and " crown" or " crowns") end
  local siteId=tonumber(op:match("^Place:(%d+):"))
  local jid=tonumber(op:match("^HireJob:(%d+)") or op:match("^Walk:(%d+):"))
  if self.step and not self.pref.skip and not self.pref.paused then
   -- Reenter at the next legal target after every accepted order.
   self:root("Lesson")
  elseif op=="AssistCollect" or op=="AssistStudy" then self:draw()
  elseif op:match("^Train:") then
   self.actor=#s.battle.army self.history={"Lesson"} self.page="Tactics" self:draw()
  elseif siteId then
   self.history={"Lesson"} self.page="Inspect" self.focusId=T.site(s.battle,siteId) self.pinSite=true self:draw()
  elseif jid then self.history={"Lesson"} self.job=jid self.page="Crew" self:draw()
  elseif Siege.ops[op:split(":")[1]] or op=="End" and (Siege.views[self.page] or old.siege and old.siege.live) then
   local key=op:split(":")[1]
   self.frame=nil self.awayLog=false
   self.page=key=="End" and (self.page=="Repairs" and "Repairs" or "Bastion") or Siege.ops[key][2]
   if key=="End" and s.siege then
    local d=s.siege
    self.notice=s.corps and FieldArmy.warning(s) or d.completed==s.turn and d.receipt or d.outcome.." · "..d.hp.." gate HP"
   end
   self.pages={} self.history={"Lesson","More"}
   if self.page~="Bastion" then table.insert(self.history,"Bastion") end
   if s.battle.result~="" and key=="End" then self:root("Lesson") else self:draw() end
  elseif FieldArmy.ops[op:split(":")[1]] or op=="End" and FieldArmy.views[self.page] then
   local action,id=table.unpack(op:split(":"))
   local page=action=="End" and "Command" or FieldArmy.ops[action][2]
   if action=="Deploy" then self.soldier=id end
   if s.battle.result~="" and action=="End" then self:root("Lesson")
   else
    self.pages={} self.page=page self.history={"Lesson","More"}
    if page~="Command" then table.insert(self.history,"Command") end
    self:draw()
   end
  elseif op=="CharterIris" or Region.pages[op:split(":")[1]] then
   self.page=Region.pages[op:split(":")[1]] or "Crossing"
   self.history={"Lesson","More"}
   if self.page~="Crossing" then table.insert(self.history,"Crossing") end
   if self.page=="Vaults" or self.page=="Lines" or self.page=="Schedule" then table.insert(self.history,"Region") end
   self:draw()
  elseif op:match("^Wall:") then self.history={"Lesson","Defense"} self.page="Walls" self:draw()
  else self:root(s.mini and "Lesson" or op=="End" and "Report" or "Village") end
  if not a.duplicate then events.accept(old,s,op) end
  if not self.pref.still and not a.duplicate then
   if s.battle and old.battle and op~="Restart" and op~="Ascend" then
    for _,unit in board.fx:GetChildren() do
     local index=unit:GetAttribute("ArmyIndex")
     local job=unit:GetAttribute("WorkerId")
     if not index and not job then continue end
     local u=job and s.battle.field.crew[tostring(job)] or s.battle.army[index]
     local past=job and old.battle.field.crew[tostring(job)] or old.battle.army[index]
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
   for i,k in {[2]="gold",[3]="wood",[4]="stone",[5]="diamonds",[6]="mythos",[7]="food"} do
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
       node.Text=tostring(math.round(old[k]+(s[k]-old[k])*a/7))
       task.wait(.04)
      end
      if self.s==s and node.Parent then node.Text=final end
     end)
    end
   end
  end
  self.busy=false self:settings()
  if s.era==2 and s.battle.result=="Victory" then self:openHarbour() end
 end
 function ui:select(k,onPin)
  if ui.skipIntro then ui.skipIntro() end
  self.folded=false
  if self.page=="Title" or self.page=="Reconcile" or self.page=="Error" or self.page=="Load" then return end
  self.notice=nil
  local target=board.targets[k]
  if self.page=="Tasks" and self.step then self:mistake("Use Resume to return.") return end
  if self.step then
   local step=self.step
   if not step.tile or k~=step.tile then
    local here=target and target.text or ""
    if #here>18 or here=="" then here="That tile" end
    self:mistake(here..(step.n==2 and " misses the beacon." or (step.n==3 or step.n==6) and " isn’t the marked forest." or " isn’t the target."))
    return
   end
   self.correction=nil
   if step.kind=="claim" then offerOrder(self.offers[step.op=="Collect" and 1 or 6]) return end
   if self.page=="SitePlan" then
    local o=grid:FindFirstChild(step.id) if o then self.handlers[o]() end return
   end
  end
  if self.page=="Confirm" or self.page=="Postcard" then return end
  if not self.step and target and target.offer and onPin and self.page~="Walls" and self.page~="Crew" and self.page~="SitePlan" then offerOrder(target.offer) return end
  if board.mode=="Battle" then
   local b=self.s.battle
   if b.result~="" then return end
   if not target then return end
   local id=target.facility and T.site(b,target.facility) or k
   if type(id)~="number" then return end
   if b.field and self.page=="Walls" then self.edge=id self:draw() return end
   if self.page=="SitePlan" then
    if table.find(self.padList,id) then self.pad=id else self.notice="Select a mint foundation." end
    self:draw() return
   end
   if self.page=="Crew" and table.find(T.steps(self.s,self.job),id) then
    self.quote={op="Walk:"..self.job..":"..id,label="Move worker",desc="One move. Work is separate and free."} self:go("Confirm") return
   end
   if self.page=="Plot" then
    local slot=table.find(T.lots(b),id)
    if slot then self.plot=slot else self.notice="Choose a numbered plot." end
    self:draw() return
   end
   local u,n=T.at(b,id)
   if self.page~="Tactics" or u and u.k==1 then
    self.history={"Lesson"} self.pages={} self.focusId=id self.pinSite=target.facility~=nil self.landSlot=nil
    if self.step then self.pinSite=self.step.kind=="shield" or self.step.kind=="base" or self.step.kind=="hire" or self.step.kind=="train" end
    local job=b.field and T.job(T.land(self.s,id))
    local worker=b.field and T.worker(b,id)
    if self.step and self.pinSite then self.page="Inspect"
    elseif worker and not u and T.available(b,worker) then
     self.job=worker self.deposit=nil self.page="Crew"
    elseif job and not u then
     self.job=job self.deposit=id self.pad=nil
     local tech=T.jobs[job][1]
     if not self.s.tech[tech] then self.studyFocus=tech self.page="Research"
     elseif not T.site(b,job) then self.page="SitePlan"
     elseif b.field.crew[tostring(job)] and T.available(b,job) then self.page="Crew"
     else self.focusId=T.site(b,job) self.pinSite=true self.page="Inspect" end
    elseif u and u.k==1 and not u.used and not self.pinSite then
     self.actor=n self.page="Tactics"
    else self.page="Inspect" end
    self:draw()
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
  else self:go(({Palace="Labor",Quarry="Labor",Seam="Seam",Grove="Labor",Worker="Labor",Yard="Build",Gate="Research",Mine="Mine"})[k] or "Village") end
 end
 local pointer=require(rs.Gestures)(ui,gui,view,board,zoom,refresh,bind,{plus,minus,quick,tasks,automation,skipButton,overview,journal,help,drawer,panel,note,objective},audioStart)
 local elapsed,t=0,0
 bind(game:GetService("RunService").Heartbeat,function(dt)
  if ui.harbour then return end
  elapsed+=dt
  lens:tick(dt,pointer() or ui.folded or ui.skipIntro~=nil)
  if ui.pref.still or not ui.started or elapsed<.062 then return end
  t+=elapsed elapsed=0
  for _,spark in header[6].Symbol:GetChildren() do
   if spark.Name:sub(1,5)=="Spark" then spark.BackgroundTransparency=.42+.41*math.sin(t*3.6+tonumber(spark.Name:sub(-1))*3) end
  end
  if board.mode=="Village" then board.home:drift(t) end
  if board.full and not ui.pref.simple then star.drift(board,t) end
  if portrait.Visible then mira:PivotTo(CFrame.new(0,.021*math.sin(t*2),0)*CFrame.Angles(0,.12+.105*math.sin(t),0)) end
 end)
 bind(bg:GetPropertyChangedSignal("AbsoluteSize"),layout)
 bind(game:GetService('GuiService'):GetPropertyChangedSignal('TopbarInset'),layout)
 require(rs.Helm)(ui,gui,grid,bind,board,refresh,zoom,home,audioStart)
 function ui:openHarbour()
  if self.busy or self.harbour then return end
  self.harbour=true board.inHarbour=true gui.Enabled=false
  local function resume(dest)
   self.harbour=false board.inHarbour=false gui.Enabled=true
   if dest=="Legacy" then self.exit:Fire() return end
   if self.s.era==2 and self.s.battle.result=="Victory" then
    self:send("Restart")
    if self.page=="Error" or self.page=="Reconcile" or self.s.era==2 then return end
   end
   self:root("Lesson")
   if dest and dest~="Lesson" and not self.step then self:go(dest) end
   home()
   Audio.danger(T.danger(self.s) or (self.s.siege~=nil and self.s.siege.live~=nil))
  end
  local ok,err=pcall(function() require(rs.Compass)(self,resume) end)
  if not ok then
   warn("Harbour could not open",err)
   self.harbour=false board.inHarbour=false gui.Enabled=true self:root("Menu")
  end
 end
 ui:load("Resume")
 events.start()
 if ui.s and ui.s.era and (ui.s.era>=3 or ui.s.era==2 and ui.s.battle.result=="Victory") then ui:openHarbour() end
 ui.exit.Event:Wait()
 for _,l in links do l:Disconnect() end
 board:destroy() gui:Destroy() ui.exit:Destroy() Audio.board(false)
end
return start
