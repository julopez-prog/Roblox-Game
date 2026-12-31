-- Cosmetic effects consume committed changes only. The camera and mesh lifetimes stay local.
local rs=script.Parent
local V=require(rs.Highlands)
local Audio=require(rs.CloudAudio)
local B=require(rs.VillageBook)
local Star=require(rs.Starfield)
local run=game:GetService("RunService")
local tween=game:GetService("TweenService")
local cf,v,rad=CFrame.new,Vector3.new,math.rad
local curve=game:GetService("HttpService"):JSONDecode([==[[[0.0, 0.0], [-0.0281, 0.0109], [-0.09, 0.035], [-0.1519, 0.0591], [-0.18, 0.07], [-0.1718, 0.0675], [-0.1473, 0.0596], [-0.1065, 0.0457], [-0.0495, 0.0255], [0.0237, -0.0017], [0.1131, -0.0363], [0.2185, -0.0789], [0.34, -0.13], [0.4765, -0.1895], [0.6233, -0.2551], [0.7744, -0.3239], [0.9242, -0.393], [1.0669, -0.4594], [1.1966, -0.5202], [1.3075, -0.5726], [1.3939, -0.6137], [1.45, -0.6404], [1.47, -0.65], [1.4534, -0.6417], [1.4137, -0.6218], [1.3663, -0.5982], [1.3266, -0.5783], [1.31, -0.57], [1.3158, -0.5731], [1.3315, -0.5814], [1.3541, -0.5933], [1.3809, -0.6075], [1.4091, -0.6225], [1.4359, -0.6367], [1.4585, -0.6486], [1.4742, -0.6569], [1.48, -0.66]] ]==])
local function ease(t,style)
 return tween:GetValue(math.clamp(t,0,1),style or Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
end
local function animate(duration,fn)
 local t=0
 local conn
 conn=run.PreRender:Connect(function(dt)
  t+=dt
  if t>=duration then conn:Disconnect() end
  if fn(math.min(t/duration,1))==false then conn:Disconnect() end
 end)
end
local function springPopStructure(model)
 if not model or not model.Parent then return end
 local size=model:GetScale()
 animate(.53,function(t)
  if not model.Parent then return false end
  model:ScaleTo(size*math.max(.018,ease(t,Enum.EasingStyle.Back)))
 end)
end
local F={}
function F.bind(gui,ui,board,bind,refresh)
 local self={}
 local pool,objects={},{}
 local received,pending={},{}
 local root=Instance.new("Folder",board.scene) root.Name="Transient"
 local clip=script:GetAttribute("GuardFall")
 local animation
 if clip then
  animation=Instance.new("Animation") animation.AnimationId="rbxassetid://"..clip
  task.spawn(function() pcall(function() game:GetService("ContentProvider"):PreloadAsync({animation}) end) end)
 end
 for i=1,36 do
  local o=V.box(root,v(),v(.1,.1,.1),"FFF2C8")
  o.Transparency=1 o.CastShadow=false pool[i]=o
 end
 local phase=0
 local function burst(pos,c,high,count)
  for j=1,math.min(count or 12,#pool,ui.pref.simple and 5 or 24) do
   local o=table.remove(pool)
   local off=v(math.sin(j*5.94+phase),0,math.cos(j*5.94+phase))*(1.4+j%3*.32)
   local d=high and .135 or .19
   o.Color=Color3.fromHex(c) o.Size=v(d,.085,d*.55) o.Material=high and Enum.Material.Neon or Enum.Material.Slate
   animate(.41+(j%4)*.085,function(t)
    if not o.Parent then return false end
    o.CFrame=cf(pos+off*t+v(0,.3+math.sin(t*math.pi)*(high and 3.8 or 1.45),0))*CFrame.Angles(4*t,j,8*t)
    o.Transparency=t*t
    if t==1 then table.insert(pool,o) end
   end)
  end
 end
 local function ring(pos,col)
  for j=1,4 do
   local o=table.remove(pool) if not o then return end
   o.Material=Enum.Material.Neon o.Color=Color3.fromHex(col)
   animate(.57,function(t)
    if not o.Parent then return false end
    local r=1.86*ease(t)
    o.Size=v(.06,.049,math.max(.1,r*2))
    o.CFrame=cf(pos+v(0,.29,0))*CFrame.Angles(0,math.pi*j/2,0)*cf(r,0,0)
    o.Transparency=t*t
    if t==1 then table.insert(pool,o) end
   end)
  end
 end
 local function label(msg,color,point,life)
  local a=Instance.new("TextLabel",gui) a.Name="EventBanner" a.ZIndex=20 a.BackgroundTransparency=.07
  a.BackgroundColor3=Color3.fromHex("172933") a.TextColor3=Color3.fromHex(color)
  a.Text=msg a.Font=Enum.Font.GothamBold a.TextSize=point and 17 or 16
  local w=math.min(gui.AbsoluteSize.X-24,point and 72 or 326)
  a.Size=UDim2.fromOffset(w,point and 28 or 42)
  a.AnchorPoint=Vector2.new(.5,.5)
  local edge=Instance.new("UIStroke",a) edge.ApplyStrokeMode=Enum.ApplyStrokeMode.Border edge.Color=Color3.fromHex("D6AD6A")
  local p=point and board:screen(point)+board.view.AbsolutePosition-gui.AbsolutePosition or gui.AbsoluteSize*Vector2.new(.5,.33)
  a.Position=UDim2.fromOffset(p.X,p.Y)
  if not ui.pref.still then tween:Create(a,TweenInfo.new(life,Enum.EasingStyle.Quad),{Position=UDim2.fromOffset(p.X,p.Y-36)}):Play() end
  task.delay(life,function() a:Destroy() end)
 end
 local function toss(u,n,b,base)
  local kind=u.k==1 and (u.unit=="Warrior" and "SunwardGuard" or u.unit=="Archer" and "Longbow" or u.unit) or n==2 and require(rs.Reach).bosses[ui.s.era] or u.unit
  local m=V.place(root,kind,base+v(0,.36,0),"FF813A",.14,"Focus")
  local boss=n==2 local mounted=u.unit=="Rider" or u.unit=="Knight"
  local delayTime=boss and .12 or mounted and .075 or .046
  local origin=m:GetPivot()
  local animator=m:FindFirstChildWhichIsA("Animator",true)
  if animator and animation then
   local track=animator:LoadAnimation(animation) track.Priority=Enum.AnimationPriority.Action track:Play(.12)
  end
  Audio.cue(boss and "Ruin" or mounted and "Hoof" or "Gravel")
  if boss then ring(base,"FF9967") end
  animate(boss and .96 or mounted and .79 or .65,function(t)
   if not m.Parent then return false end
   local d=delayTime/(boss and .96 or mounted and .79 or .65)
   local k=math.max(0,t-d)/(1-d)
   local row=curve[1+math.floor(k*36+.0001)] or curve[37]
   m:PivotTo(origin*cf(0,row[2]*.49,-k*.99)*CFrame.Angles(row[1],.39*k,0))
   if k>.72 then m:ScaleTo(math.max(.012,(1-k)/.28)) end
   if t==1 then m:Destroy() end
  end)
 end
 local function play(old,s,op)
  if not root.Parent or ui.s.revision~=s.revision then return end
  gui:SetAttribute("LastWorldFX",s.revision)
  local a,b=old.battle,s.battle
  if not b or not b.keep then return end
  local keep=Star.point(b,b.keep)
  local win=a.result=="" and b.result=="Victory"
  if b.result~="" and a.result~="" then return end
  if win then label(s.village.."   •   "..(s.era==5 and "Crownfall" or "Island "..s.era).." secured","FFD888",nil,2.1)
  elseif b.result=="Defeat" then label("Keep breached   •   Village safe","FFAA80",nil,2)
  elseif s.attempts>old.attempts then label((s.searchResult or "Prospecting").."   •   "..math.min(s.attempts,3).." / 3","A5EEE3",nil,1.65)
  elseif s.era>old.era then label(require(rs.Reach).eras[s.era][1].."   •   "..require(rs.Reach).allies[s.era],"FFDE98",nil,1.7) end
  if ui.pref.still then return end
  phase=((b.seed or b.keep)*37+s.revision*17)%101*.062
  local tile=tonumber(op:match("^Harvest:(%d+)"))
  if tile then
   local chips=s.wood>old.wood and "EBBF7F" or s.stone>old.stone and "D1DCE5" or s.diamonds>old.diamonds and "74F3F8" or "F5D576"
   burst(Star.point(b,tile),chips,false,9)
  elseif op=="Collect" or op=="Reap" then
   local at=Star.point(b,require(rs.Reach).site(b,op=="Collect" and 1 or 6))
   burst(at,op=="Collect" and "FFD57A" or "BFE294",false,8)
  elseif op=="End" and s.metal>old.metal then
   burst(keep,"FFBC78",true,10)
  end
  if op=="Restart" or op=="Ascend" then springPopStructure(board.fx:FindFirstChild("Fort")) return end
  local function flash(model)
   if not model then return end
   local h=Instance.new("Highlight",model) h.Adornee=model h.FillColor=Color3.fromHex("FF805A") h.OutlineTransparency=1 h.FillTransparency=.28
   tween:Create(h,TweenInfo.new(.22),{FillTransparency=1}):Play() task.delay(.25,function() h:Destroy() end)
  end
  if a and b.standard and not a.standard then
   local at=Star.point(b,b.flag) ring(at,"FFDC76") burst(at,"FFDF86",true) Audio.cue("Latch")
   for i,r in board.cache or {} do
    local dist=(Star.point(b,i)-at).Magnitude
    if dist>1 and dist<6 then task.delay(.17,function() if root.Parent then ring(Star.point(b,i),"B1D8C2") end end) end
   end
  end
  local porter=board.fx:FindFirstChild("Builder")
  if porter and (old.worker~=s.worker or (old.tasks.wood~=nil)~=(s.tasks.wood~=nil)) then
   local target=porter:GetPivot()
   local delta=Star.point(b,b.sites[2])-keep
   local from=old.worker=="" and -.37 or s.tasks.wood and -.396 or .396
   animate(.66,function(t)
    if not porter.Parent then return false end
    porter:PivotTo(target+delta*(from*(1-ease(t)))+v(0,.17*math.abs(math.sin(t*math.pi*4)),0))
   end)
  end
  local hit=false
  for n,u in b.army do
   local past=a.army[n]
   if u.hidden or not past or past.hidden or u.hp>=past.hp then continue end
   local pos=Star.point(b,u.i)
   hit=true
   label("−"..(past.hp-u.hp).." HP","FFC0A2",pos+v(0,3.1,0),.86)
   burst(pos,"DCB995",false,8)
   if u.hp==0 then toss(past,n,b,pos)
   else for _,o in board.fx:GetChildren() do if o:GetAttribute("ArmyIndex")==n then flash(o) end end end
  end
  for j=1,3 do
   local id=tostring(j)
   if b.posts and b.posts[id]==0 and (not a.posts or a.posts[id]~=0) then
    Audio.cue("Ruin") burst(Star.point(b,b.sites[5-j]),"FF894D",false,8)
   end
  end
  if b.hp<a.hp and b.hp>0 then hit=true flash(board.fx:FindFirstChild("Fort")) burst(keep,"CA8962",false) end
  if hit then animate(.24,function(t)
   if not root.Parent then return false end
   board.kick=.12*math.sin(t*19)*(1-t) refresh()
  end) end
  if a.result=="" and b.result~="" then
   local m=board.fx:FindFirstChild("Fort")
   if not win and m then Audio.cue("Ruin") end
   burst(keep,win and "FFE37B" or "E3985E",win,20)
   ring(keep,"F3AA5B")
  end
  local changed=#s.plots>#old.plots or s.seam>old.seam or s.hall>old.hall
  local at=keep
  if #s.plots>#old.plots then
   local lot=board.fx:FindFirstChild("Lot"..s.plots[#s.plots].slot)
   if lot then at=lot:GetPivot().Position springPopStructure(lot) end
  end
  for j,name in B.works do
   if B.tier(s,j)~=B.tier(old,j) then
    local site=board.fx:FindFirstChild("Works"..j)
    if site then at=site:GetPivot().Position springPopStructure(site) end
    changed=true Audio.cue(name..B.tier(s,j))
   end
  end
  if changed or s.population>old.population or s.found and not old.found then
   if changed then Audio.cue("Gravel") end
   if at==keep then springPopStructure(board.fx:FindFirstChild("Fort")) end
   burst(at,"FFDC7D",true,18) ring(at,"FFDF75")
   if s.population>old.population or s.found and not old.found then Audio.cue("Reveal") end
  end
 end
 -- Events may arrive either side of the RemoteFunction response. Consume each revision once.
 local function join(id)
  local record=pending[id]
  if not record or not received[id] then return end
  pending[id]=nil received[id]=nil
  play(record[1],record[2],record[3])
 end
 bind(rs:WaitForChild("PlayWorldFX").OnClientEvent,function(id,action)
  received[id]=action join(id)
  received[id-12]=nil
 end)
 function self.accept(old,s,op)
  pending[s.revision]={old,s,op}
  pending[s.revision-4]=nil
  join(s.revision)
 end
 function self.start()
  if ui.pref.still or ui.pref.skip or ui.s.revision~=0 or not board.full then return end
  local skip=Instance.new("TextButton",gui) skip.Name="SkipIntro" skip.Text="Skip intro"
  skip.BackgroundColor3=Color3.fromHex("182936") skip.TextColor3=Color3.fromHex("FFCE7C")
  skip.TextSize=15 skip.Font=Enum.Font.GothamBold skip.ZIndex=12
  skip.Size=UDim2.fromOffset(110,45) skip.Position=UDim2.new(1,-118,0,3)
  local tiles={}
  for _,x in board.cache do
   local o=x.model local cf0=o:GetPivot()
   table.insert(tiles,{o,cf0,math.clamp((cf0.Z+cf0.X+32)/72,0,1)})
  end
  local function settle()
   if not ui.skipIntro then return end
   skip:Destroy() ui.skipIntro=nil board.intro=nil
   for _,x in tiles do if x[1].Parent then x[1]:PivotTo(x[2]) end end
   board.tone.Brightness=0 refresh()
   Audio.cue("Reveal",.6)
   gui:SetAttribute("IntroSettled",true)
  end
  ui.skipIntro=settle
  skip.Activated:Connect(settle)
  Audio.cue("Gust") Audio.cue("Bloom",.31)
  local last=0
  animate(6,function(t)
   if not ui.skipIntro or not root.Parent then return false end
   local time=t*6
   board.intro=(1-ease(t))*.98
   board.tone.Brightness=.095*math.exp(-((time-4.8)^2)*5)
   for _,x in tiles do
    local u=math.clamp((time-1.38-x[3]*1.47)/.67,0,1)
    if x[1].Parent and not x[4] then x[1]:PivotTo(x[2]+v(0,-1.16*(1-ease(u,Enum.EasingStyle.Back)),0)) x[4]=u>=1 end
   end
   if time>1.55+last*.57 and last<4 then Audio.cue("Step",.37) last+=1 end
   if time>=3.5 and last==4 then
    last=5
    for j,name in {"Fort","Works3","Works2","Works1"} do
     local model=board.fx:FindFirstChild(name)
     task.delay((j-1)*.24,function() if ui.skipIntro then springPopStructure(model) end end)
    end
   end
   refresh()
   if t==1 then settle() end
  end)
 end
 return self
end
return F
