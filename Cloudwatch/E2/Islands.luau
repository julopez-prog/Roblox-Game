local rs=script.Parent
local Village=require(rs.SaffronView)
local V=require(rs.Highlands)
local atlas=require(rs.Atlas)
for k,v in require(rs.LanternAtlas) do atlas[k]=v end
for k,v in require(rs.AsterAtlas) do atlas[k]=v end
local Star=require(rs.Starfield)
local B=require(rs.VillageBook)
local T=require(rs.Reach)
local M={}
local v,c,hex=Vector3.new,CFrame.new,Color3.fromHex
local function put(p,key,pos,size,k,angle)
 local m=V.place(p,key,pos,T.colors[k or 1],angle or 0,"Focus")
 m:ScaleTo(size)
 return m
end
local function block(p,x,y,z,w,h,d,tint)
 return V.box(p,v(x,y,z),v(w,h,d),tint)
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
 self.home=Village.new(view)
 self.homeModel=view.Sunward
 for _,m in self.homeModel:GetChildren() do
  if m.Name=="City" then local p=m:GetPivot().Position m:Destroy() put(self.homeModel,"Aureole",p,1.08) end
 end
 for i=-2,2 do put(self.homeModel,"Opal",v(i*3.73,-.48,-5.88),1.19+i*.073,1,i) end
 self.board=Instance.new("Model")
 self.board.Name="Lantern Reach"
 self.yard=Instance.new("Model")
 self.yard.Name="Building plots"
 self.fx=Instance.new("Model",view) self.fx.Name="Pieces"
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
  if i==13 then put(self.yard,"City",p,.74) end
 end
 for _,sx in {-1,1} do block(self.yard,8.61*sx,-.16,0,.54,.39,13.33,"DFB881") end
 return self
end
local types={Store="Storehouse",Mill="Sawmill",Farm="Farm",Hut="Lumber Hut",Ore="Mine",Workshop="Foundry",Forge="Foundry",Skyglass="Skyglass",Windmill="Windmill"}
local function building(parent,b)
 local p=site(b.slot)
 if b.frame then
  for _,x in {-1,1} do for _,z in {-1,1} do block(parent,p.X+x,.687,p.Z+z,.21,1.37,.21,"914324") end end
  block(parent,p.X,1.22,p.Z,2.38,.125,2.38,"E89B5A")
 else put(parent,types[b.kind],p+v(0,0,-.18),.764,1,(b.rot or 0)*math.pi*.5) end
end
function M:render(s,mode,opts)
 local vport=self.view
 local home=mode=="Village"
 local tactical=mode=="Battle"
 if self.mode~=mode then self.zoom=1 self.center=Vector2.zero end
 self.mode=mode
 self.homeModel.Parent=home and vport or nil self.home.changes.Parent=home and vport or nil
 self.full=tactical and s.battle.keep~=nil
 if self.land then self.land.Parent=nil end
 self.board.Parent=tactical and not self.full and vport or nil self.yard.Parent=mode=="Yard" and vport or nil
 vport.CurrentCamera=home and self.home.cam or self.cam
 self.fx:ClearAllChildren() self.targets={}
 local function tag(name,point,text,style,rad)
  self.targets[name]={point=point,text=text,style=style,rad=rad or 1.3}
 end
 if home then
  local snap=table.clone(s)
  for _,j in s.queues do if j.kind=="Store" then snap.crew="Store" end end
  snap.job=s.tasks.wood and "Gather" or ""
  self.home:refresh(snap,opts.selected or "Palace",opts.route)
  local points=Village.points
  for _,k in {"Palace","Mine","Grove","Yard","Gate","Worker"} do
   if k~="Worker" or s.worker~="" then
    local elevated=k=="Palace" and 3.29 or k=="Mine" and 2.45 or k=="Grove" and 2.38 or -.12
    tag(k,points[k]+v(0,elevated,0),k=="Mine" and "Pit "..s.pit or k=="Yard" and "District" or k=="Gate" and "Study" or k,k==opts.selected and "gold" or nil,1.73)
   end
  end
  put(self.fx,"Mira",v(-.55,.04,2.25),.704,1,.09)
  if B.count(s,"Forge")>0 then put(self.fx,"Foundry",v(.84,.04,-2.36),.78) end
  if B.count(s,"Skyglass")>0 then put(self.fx,"Skyglass",v(-7.97,0,2.21),.67) end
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
  for _,b in s.plots do building(self.fx,b) end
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
    if not b and i~=13 then building(self.fx,{slot=i,kind=opts.kind,rot=opts.rot}) end
    local a=math.pi*.5*opts.rot
    block(self.fx,p.X+math.sin(a)*1.436,.252,p.Z+math.cos(a)*1.432,.625,.22,.621,col)
   end
   tag(i,p+v(0,.23,.51),active and (blocked and "X Door" or "Place") or b and b.kind or i==13 and "Palace" or s.hall==1 and i>15 and "Lock" or tostring(i),active and (blocked and "red" or "gold") or nil,1.555)
  end
 end
 self:layout()
end
function M:layout()
 local sz=self.view.AbsoluteSize
 local cam=self.view.CurrentCamera
 if self.mode=="Village" then
  self.home.zoom=self.zoom self.home.center=self.center self.home:layout()
  self.unit=self.home.unit
 else
  local d=self.full and math.max(84,95*sz.Y/math.max(sz.X,1))/self.zoom or math.max(38,(self.mode=="Battle" and 47 or 41)*sz.Y/math.max(sz.X,1))/self.zoom
  local t=v(self.center.X,self.full and -1.12 or .42,self.center.Y)
  cam.CFrame=CFrame.lookAt(t+(self.full and v(.52,1.42,1) or v(.18,1.35,1)).Unit*d,t)
  self.unit=sz.Y/(2*d*math.tan(math.rad(14.5)))
 end
end
function M:screen(point)
 local cam=self.view.CurrentCamera
 local q=cam.CFrame:PointToObjectSpace(point)
 local sz=self.view.AbsoluteSize
 return sz*.5+Vector2.new(q.X,-q.Y)*sz.Y/(-2*q.Z*math.tan(math.rad(cam.FieldOfView*.5)))
end
function M:destroy()
 if self.land then self.land:Destroy() end self.board:Destroy() self.yard:Destroy() self.homeModel:Destroy() self.home.changes:Destroy()
end
return M
