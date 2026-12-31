local rs=script.Parent
local Village=require(rs.SaffronView)
local V=require(rs.Highlands)
local atlas=require(rs.Atlas)
for k,v in require(rs.FrontierAtlas) do atlas[k]=v end
for k,v in require(rs.LanternAtlas) do atlas[k]=v end
for k,v in require(rs.AsterAtlas) do atlas[k]=v end
for k,v in require(rs.WreckAtlas) do atlas[k]=v end
local Stage=require(rs.RangeStage)
local Star=require(rs.Starfield)
local B=require(rs.VillageBook)
local T=require(rs.Reach)
local M={}
local v,c,hex=Vector3.new,CFrame.new,Color3.fromHex
local function put(p,key,pos,size,k,angle)
 local m=V.place(p,key,pos,T.colors[k or 1],angle or 0,"Focus")
 m:ScaleTo(size)
 return Stage.finish(m,key)
end
local function block(p,x,y,z,w,h,d,tint)
 return V.box(p,v(x,y,z),v(w,h,d),tint)
end
local function mark(model,owned,selected)
 local edge=model:FindFirstChild("Sovereignty") or Instance.new("Highlight")
 edge.Name="Sovereignty" edge.Adornee=model
 edge.DepthMode=Enum.HighlightDepthMode.Occluded
 edge.FillTransparency=selected and .54 or (owned and .84 or .68)
 edge.FillColor=hex(owned and "1676FF" or "FF2525")
 edge.OutlineTransparency=0 edge.OutlineColor=hex(owned and "40AAFF" or "FF453E")
 edge.Parent=model
end
-- Use the matching Blender ruin instead of deforming the live building.
function M:structure(b,j,key,pos,scale,selected)
 local hp,max,state=T.status(b,j)
 local ruined=state=="Destroyed"
 if ruined and key=="TerraceFarm" then key="Croft" end
 local m=put(self.fx,(ruined and "Wreck" or "")..key,pos,scale)
 m.Name=j==0 and "Fort" or "Works"..j
 m:SetAttribute("State",state) m:SetAttribute("HP",hp) m:SetAttribute("MaxHP",max)
 mark(m,state=="Owned",selected)
 if ruined then
  for i,offset in {v(-.42,j==0 and 1.15 or .64,.14),v(.55,j==0 and .91 or .39,.52)} do
   local a=pos+offset*scale
   local coal=block(m,a.X,a.Y,a.Z,.45,.26,.29,"FF7A1C")
   coal.Name="Ember" coal.Material=Enum.Material.Neon
   coal.CFrame*=CFrame.Angles(i*.18,i*.77,-.38)
   if not self.motionOff then
    local flame=Instance.new("Fire")
    flame.Color=hex("FFC245") flame.SecondaryColor=hex("F5460A")
    flame.Heat=3 flame.Size=(i==1 and 2.65 or 1.85)*scale flame.Parent=coal
    if i==1 then
     local smoke=Instance.new("Smoke")
     smoke.Color=hex("413842") smoke.Opacity=.067 smoke.RiseVelocity=2.1 smoke.Size=.65*scale smoke.Parent=coal
    end
   end
  end
 end
 return m
end
local function patch(p,x,y,z,r,color)
 local a=block(p,x,y,z,.04,r,r,color)
 a.Shape=Enum.PartType.Cylinder a.CFrame*=CFrame.Angles(0,0,math.pi/2)
 return a
end
local function light(view)
 view.Ambient=hex("A4B1C6") view.LightColor=hex("FFF0CE") view.LightDirection=v(-.62,-.91,-.35)
 local cam=Instance.new("Camera",view)
 cam.FieldOfView=29 view.CurrentCamera=cam return cam
end
function M.portrait(view)
 local cam=light(view)
 cam.CFrame=CFrame.lookAt(v(1.14,1.93,3.34),v(.04,1.47,0))
 return put(view,"Mira",v(),1,1,.09)
end
local function site(i)
 local x,z=B.xy(i)
 return v((x-3)*3.4,0,(z-2.5)*3.32)
end
local function battle(i)
 local x,z=T.xy(i)
 return v((x-4)*2.89,0,(z-3)*2.85)
end
local function backdrop(world,isBattle)
 for i=1,34 do
  local a=i*math.pi/17
  local factor=1/math.max(math.abs(math.cos(a)),math.abs(math.sin(a)))^.79
  local point=v(math.cos(a)*factor*(isBattle and 12.7 or 11.4),-3.33+.38*math.sin(i*4),math.sin(a)*factor*9.87)
  put(world,"Mist",point,1.22+.27*math.cos(i*7.23),1,a)
 end
 for i=-3,3 do put(world,"Peak",v(i*2.43,-.93,-7.99),.79+math.sin(i*3.53)*.21,1,i) end
end
function M.new(view)
 local self=setmetatable({view=view,zoom=1,center=Vector2.zero,targets={}}, {__index=M})
 Stage.open(self)
 self.home=Village.new(view)
 self.homeModel=view.Sunward
 for _,m in self.homeModel:GetChildren() do
  if m.Name=="City" or m.Name=="Mine" then m:Destroy()
  elseif m.Name=="Farm" or m.Name=="Eastgate" or m.Name=="Windmill" then mark(m,true)
  elseif m.Name=="Peak" then local p=m:GetPivot().Position m:Destroy() put(self.homeModel,"Alpine",p,.7,1,p.X) end
 end
 for i=-2,2 do put(self.homeModel,"Alpine",v(i*3.73,-.48,-5.88),1.19+i*.073,1,i) end
 self.board=Instance.new("Model")
 self.board.Name="Lantern Reach"
 self.yard=Instance.new("Model")
 self.yard.Name="Building plots"
 self.fx=Instance.new("Model",self.scene) self.fx.Name="Pieces"
 self.cam=light(view)
 backdrop(self.board,true)
 for i=1,35 do
  local p=battle(i) local x,z=T.xy(i)
  local wet=z==2 and x%2==0
  local tint=wet and "429498" or (x+z)%2==0 and "89AD70" or "749C65"
  if x<3 then tint=wet and "528BA2" or "8988AA" elseif x>5 then tint=wet and "6C9D95" or "BE826D" end
  block(self.board,p.X,-.948,p.Z,2.86,1.66,2.82,"3C5460")
  block(self.board,p.X,-.335,p.Z,2.867,.37,2.83,"A57353")
  block(self.board,p.X,-.093,p.Z,2.862,.184,2.819,tint)
  local rng=Random.new(3780+i)
  for j=1,4 do
   local dx,dz=rng:NextNumber(-1.13,1.13),rng:NextNumber(-1.21,1.21)
   local a=block(self.board,p.X+dx,.015,p.Z+dz,.131,.027,.09,wet and "A5D5C9" or x>5 and "D2A27B" or x<3 and "A6A6B1" or "B5C17F")
   a.CFrame*=CFrame.Angles(0,dx*2,0)
  end
  if T.blocked[i] then
   put(self.board,"Peak",p,.64,1,i)
  elseif wet then
   for j=-3,3 do block(self.board,p.X,.071,p.Z+j*.386,1.66,.14,.33,j%2==0 and "B67849" or "D3A06B") end
   for _,j in {-1,1} do block(self.board,p.X+j*.742,.206,p.Z,.1,.24,2.68,"76412B") end
  elseif i==T.keep then put(self.board,"City",p,.8)
  elseif i==18 then
   patch(self.board,p.X,.026,p.Z,2.35,"996642") patch(self.board,p.X,.08,p.Z,1.76,"F7BC50")
   block(self.board,p.X-.79,.85,p.Z-.74,.11,1.72,.11,"71402F")
   block(self.board,p.X-.3,1.55,p.Z-.74,1,.48,.11,"FFE584")
  elseif i==1 or i==7 then
   put(self.board,"City",p+v(-.26,.17,-1.42),.48,i==1 and 2 or 4)
  elseif (i%4==0 or x==1 or x==7) then
   put(self.board,"Forest",p+v(.72,.01,-.79),.31,1,i)
  else
   for n=1,3 do block(self.board,p.X+.46+n*.162,.083,p.Z-.77,.085,.16+n*.034,.12,"B7C476") end
  end
 end
 backdrop(self.yard,false)
 for i=1,20 do
  local p=site(i)
  block(self.yard,p.X,-.88,p.Z,3.39,1.51,3.31,"526171")
  block(self.yard,p.X,-.162,p.Z,3.34,.31,3.31,B.fertile(i) and "60915C" or "A8A075")
  block(self.yard,p.X,.016,p.Z+1.31,3.4,.048,.628,"DFB881")
  -- Plot 13 is placed dynamically so a lost palace cannot reappear intact.
 end
 for _,sx in {-1,1} do block(self.yard,8.61*sx,-.16,0,.54,.39,13.33,"DFB881") end
 return self
end
local types={Store="Granary",Mill="TimberMill",Farm="TerraceFarm",Hut="Lumber Hut",Ore="Mine",Workshop="Foundry",Forge="Foundry",Skyglass="Skyglass",Windmill="Windmill"}
local function building(parent,b,pos)
 local p=pos or site(b.slot)
 if b.frame then
  for _,x in {-1,1} do for _,z in {-1,1} do block(parent,p.X+x,.687,p.Z+z,.21,1.37,.21,"914324") end end
  block(parent,p.X,1.22,p.Z,2.38,.125,2.38,"E89B5A")
 else
  local m=put(parent,types[b.kind],p+v(0,0,-.18),.764,1,(b.rot or 0)*math.pi*.5)
  m.Name="Lot"..b.slot
  if not b.preview then mark(m,true) end
 end
end
function M:lot(b,pos) building(self.fx,b,pos) end
function M:render(s,mode,opts)
 local vport=self.scene
 local home=mode=="Village"
 local tactical=mode=="Battle"
 if self.mode~=mode then self.zoom=1 self.center=Vector2.zero end
 self.mode=mode
 self.homeModel.Parent=home and vport or nil self.home.changes.Parent=home and vport or nil
 self.full=tactical and s.battle.keep~=nil
 if self.land and not self.full then self.land.Parent=nil end
 self.board.Parent=tactical and not self.full and vport or nil self.yard.Parent=mode=="Yard" and vport or nil
 self.view.CurrentCamera=home and self.home.cam or self.cam
 self.deck.Color=hex(({"315970","385369","286473","3D627A","293B5D"})[s.era or 1])
 local previous=self.fx
 self.fx=Instance.new("Model") self.fx.Name="Pieces"
 self.targets={}
 local function tag(name,point,text,style,rad,maxHp,facility)
  local hp
  if facility then
   local state
   hp,maxHp,state=T.status(s.battle,facility)
   style=state=="Owned" and "owned" or "lost"
   if state~="Owned" then text=(facility==0 and "Keep" or T.facilities[facility])..(hp==0 and " · Ruins 0" or " · Taken "..hp).." HP" end
  end
  self.targets[name]={facility=facility,point=point,text=text,style=style,rad=rad or 1.3,maxHp=maxHp,health=hp,offer=opts.offers and opts.offers[facility],below=facility==0 and tactical}
 end
 if home then
  local snap=table.clone(s)
  for _,j in s.queues do if j.kind=="Store" then snap.crew="Store" end end
  snap.job=s.tasks.wood and "Gather" or ""
  self.home:refresh(snap,opts.selected or "Palace",opts.route)
  self:structure(s.battle,0,s.hall==1 and "Aureole" or "Haven"..math.min(5,s.hall),Village.points.Palace,1.1+.1*s.hall)
  for i,p in {Village.points.Mine,v(-8.3,.2,-1.2),Village.points.Grove,v(.4,.1,-2.6),v(7.83,.1,1.48)} do
   self:structure(s.battle,i,B.works[i]..B.tier(s,i),p+v(0,.13,0),.75,opts.trade==i)
   if i==5 and s.stonekeeper then tag("Quarry",p+v(0,2.05,0),"Stone",nil,1.3,nil,5) end
   if i==2 then tag("Seam",p+v(0,1.93,0),"Diamonds",nil,1.3,nil,2) end
  end
  local points=Village.points
  for _,k in {"Palace","Mine","Grove","Yard","Gate","Worker"} do
   if k~="Worker" or s.worker~="" then
    local elevated=k=="Palace" and 3.29 or k=="Mine" and 2.45 or k=="Grove" and 2.38 or -.12
    tag(k,points[k]+v(0,elevated,0),k=="Mine" and "Pit "..s.pit or k=="Yard" and "District" or k=="Gate" and "Study" or k,k==opts.selected and "gold" or nil,1.73,nil,({Palace=0,Mine=1,Grove=3})[k])
   end
  end
  put(self.fx,"Mira",v(-.55,.04,2.25),.704,1,.09)
  if B.count(s,"Skyglass")>0 then mark(put(self.fx,"Skyglass",v(-7.97,0,2.21),.67),true) end
  if s.seam==2 then
   for j=1,3 do block(self.fx,7+j*.35,.37,-.744,.241,.56,.31,"6ADDE7").CFrame*=CFrame.Angles(.3,.35,.58) end
  end
 elseif self.full then Star.render(self,s,opts,tag)
 elseif tactical then
  local b=s.battle
  for i=1,35 do
   local p=battle(i)
   local u,n=T.at(b,i)
   local chosen=b.army[opts.actor or 0]
   local move=chosen and chosen.hp>0 and not chosen.used and table.find(T.moves(b,chosen.i),i)
   if u then
    local own=u.k==1
    local legal=not own and chosen and chosen.hp>0 and not chosen.used and T.dist(chosen.i,i)<=T.range(chosen)
    patch(self.fx,p.X,.202,p.Z,1.75,n==opts.actor and "FFD357" or T.colors[u.k])
    put(self.fx,u.unit,p+v(0,.245,.12),u.unit=="Rider" and .72 or .87,u.k,own and -2.83 or .26)
    tag(i,p+v(0,2.11,0),(own and (u.used and u.unit.." · Acted" or u.unit) or T.names[u.k]).." "..u.hp.." HP",legal and "red" or own and "friend" or u.k==2 and "iris" or "rose",1.66)
   elseif i==T.keep then tag(i,p+v(0,.17,.91),"Keep "..b.hp,"gold")
   elseif move then
    patch(self.fx,p.X,.223,p.Z,.868,"214B63") patch(self.fx,p.X,.25,p.Z,.591,"7DE9CD")
    tag(i,p+v(0,.242,0),"","move",1.36)
   elseif i==18 then tag(i,p+v(0,.48,0),b.standard and "Held" or "+4 gold",nil) end
  end
 else
  self:structure(s.battle,0,s.hall==1 and "Aureole" or "Haven"..math.min(5,s.hall),site(13),.78)
  for _,b in s.plots do
   building(self.fx,b)
   if b.kind=="Farm" then
    local stage=s.tech.Granary and 3 or s.population>1 and 2 or 1
    for _,o in self.fx["Lot"..b.slot]:GetChildren() do
     if o.Name=="Crop" then o.Color=hex(({"619046","91B64D","E0B454"})[stage]) o.Size=v(.29,.19*stage,.66) o.Position+=v(0,.095*stage,0) end
    end
   end
  end
  for _,j in s.queues do if j.slot>0 and not B.at(s,j.slot) then building(self.fx,{slot=j.slot,frame=true}) end end
  for i=1,20 do
   local b=B.at(s,i)
   local p=site(i)
   local active=opts.slot==i and opts.kind
   local blocked=active and B.checkPlan(s,opts.kind,i,opts.rot)
   if active then
    local col=blocked and "FA795A" or "FFDF72"
    for _,d in {-1,1} do
     block(self.fx,p.X+d*1.536,.122,p.Z, .14,.12,2.92,col)
     block(self.fx,p.X,.122,p.Z+d*1.42,3.11,.12,.14,col)
    end
    if not b and i~=13 then building(self.fx,{slot=i,kind=opts.kind,rot=opts.rot,preview=true}) end
    local a=math.pi*.5*opts.rot
    block(self.fx,p.X+math.sin(a)*1.436,.252,p.Z+math.cos(a)*1.432,.625,.22,.621,col)
   end
   tag(i,p+v(0,.23,.51),active and (blocked and "X Door" or "Place") or b and b.kind or i==13 and "Palace" or s.hall==1 and i>15 and "Lock" or tostring(i),active and (blocked and "red" or "gold") or nil,1.555,nil,i==13 and 0 or nil)
  end
 end
 local fort=self.fx:FindFirstChild("Fort")
 if fort and mode~="Yard" and fort:GetAttribute("HP")>0 then
  local a=fort:GetPivot().Position
  local tint=({"FFD076","7AF2DF","DBABFF"})[s.crest or 1]
  block(fort,a.X+1.37,a.Y+1.43,a.Z+1,.055,2.9,.055,"C09056")
  block(fort,a.X+1.72,a.Y+2.46,a.Z+1,.69,.63,.056,tint)
  local n=B.discoveries(s)
  for j=1,math.floor(n/4) do block(fort,a.X+1.45+(j-1)*.155,a.Y+2.46,a.Z+1.04,.079,.35,.06,"263748") end
  if (s.ascents or 0)>0 then put(fort,"Lode",a+v(-1.21,.09,.9),.33) end
 end
 self.fx.Parent=self.scene
 previous:Destroy()
 self:layout()
end
function M:layout()
 local sz=self.view.AbsoluteSize
 local cam=self.view.CurrentCamera
 if not cam then return end
 if self.chartFocus then
  local t=self.chartFocus
  local d=math.max(78,78*sz.Y/math.max(1,sz.X))/self.chartScale
  cam.CFrame=CFrame.lookAt(t+v(.52,1.42,1).Unit*d,t)
  Stage.camera(self,cam)
  return
 end
 local cap=self.full and math.min(9,3.4*self.zoom) or math.min(5,2.7*self.zoom)
 if self.center.Magnitude>cap then self.center=self.center.Unit*cap end
 if self.mode=="Village" then
  self.home.zoom=self.zoom self.home.center=self.center self.home.zoom*=.89 self.home:layout()
  self.unit=self.home.unit
 else
  local d=self.full and math.max(84,102*sz.Y/math.max(sz.X,1))/self.zoom or math.max(38,(self.mode=="Battle" and 47 or 41)*sz.Y/math.max(sz.X,1))/self.zoom
  local t=v(self.center.X,self.full and -1.12 or .42,self.center.Y)
  cam.CFrame=CFrame.lookAt(t+(self.full and v(.52,1.42,1) or v(.18,1.35,1)).Unit*d,t)
  self.unit=sz.Y/(2*d*math.tan(math.rad(14.5)))
 end
 if self.intro then
  local u=self.intro
  local focus=v(self.center.X,-1.12,self.center.Y)
  local dir=cam.CFrame.Position-focus
  dir=CFrame.Angles(0,-.77*u,0):VectorToWorldSpace(dir)*(1+.56*u)
  cam.CFrame=CFrame.lookAt(focus+dir,focus)
 end
 if self.kick then cam.CFrame*=c(self.kick,0,0) end
 Stage.camera(self,cam)
end
function M:screen(point)
 local p=workspace.CurrentCamera:WorldToViewportPoint(point)
 return Vector2.new(p.X,p.Y)-self.view.AbsolutePosition+self.view.Parent.AbsolutePosition
end
function M:destroy()
 Stage.close(self)
 if self.land then self.land:Destroy() end self.board:Destroy() self.yard:Destroy() self.homeModel:Destroy() self.home.changes:Destroy()
end
return M
