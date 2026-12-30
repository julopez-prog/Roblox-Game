local rs=game:GetService("ReplicatedStorage")
local V=require(rs.Highlands)
local atlas=require(rs.Atlas)
for k,v in require(rs.E1Atlas) do atlas[k]=v end
local vec,cf,hex=Vector3.new,CFrame.new,Color3.fromHex
local S={}
S.points={Palace=vec(-2,0,0),Grove=vec(-5,0,-4),Gate=vec(3,0,0),Mine=vec(7,0,-2.1),Yard=vec(1,0,4),Worker=vec(-3.08,.06,2.75)}
local P=S.points
local function model(parent,name,pos,scale,angle)
 local m=V.place(parent,name,pos,"FF813A",angle or 0,"Focus")
 if scale then m:ScaleTo(scale) end
 return m
end
local function block(p,x,y,z,w,h,d,c,a)
 local b=V.box(p,vec(x,y,z),vec(w,h,d),c)
 if a then b.CFrame*=CFrame.Angles(0,a,0) end
 return b
end
function S.new(view)
 local self=setmetatable({view=view,zoom=1,center=Vector2.zero},{__index=S})
 local camera=Instance.new("Camera")
 camera.FieldOfView=30 camera.Parent=view view.CurrentCamera=camera self.cam=camera
 view.Ambient=hex("909BB9") view.LightColor=hex("FFF0D5") view.LightDirection=vec(-.71,-.87,-.27)
 local land=Instance.new("Model",view) land.Name="Sunward"
 local rand=Random.new(1755)
 local relief=model(land,"Relief",vec())
 if relief:GetAttribute("Geometry")=="Blender" then
  for i=-4,4 do
   local z=-6.82+.54*math.sin(i*4.22)
   if i~=-3 then model(land,"Peak",vec(i*2,.87,z),rand:NextNumber(.52,1.14),i*.57) end
  end
  for _,xz in {{-8.8,2},{-8.3,-2.5},{-7.8,4},{-5.9,6.5},{-4.3,6.5},{-6.1,-3.56},{-4.9,-5.6},{-2.8,-5.44},{1,-4.1},{2,-4.7},{3,-5.2},{5.7,-4.52},{8.9,-4.2},{8.1,1.66},{7.88,3.22},{6.7,5.16},{3.74,6.6},{2.04,6.6},{-8.8,-4.5}} do
   model(land,"Forest",vec(xz[1],0,xz[2]),rand:NextNumber(.36,.66),xz[2])
  end
  for i=1,34 do
   local z=rand:NextNumber(-5,7.35)
   local x=-6.32+.42*math.cos(z*1.22)+.93*math.sin(z*.63)+math.max(0,z-2)*.51
   block(land,x+rand:NextNumber(-.45,.45),-.191,z,rand:NextNumber(.12,.46),.015,.035,"91D5CA",.17)
  end
 else
 for i=-5,5 do for j=-4,4 do
  local x,z=i*2,j*2
  if math.abs(i)+math.abs(j)>7 or (x==10 and z==4) then continue end
  local water=(x<=-6 and z>=0 and x>=-8 or z>=6 and x<0 or x==-4 and z==4)
  local hill=(j==-4 or (j==-3 and (i>=0 or i<=-4)) or (x>=8 and z>=2))
  local h=hill and rand:NextNumber(.35,1.14) or water and -.34 or 0
  local tint=water and (j%2==0 and "269CA4" or "21859B") or hill and "597867" or (x>4 and "D89E5D" or (i+j)%3==0 and "99B763" or "A9C56B")
  block(land,x,(h-2.15)*.5,z,1.995,2.15+h,1.995,"485263")
  block(land,x,h-.42,z,2,.78,2,water and "1A6074" or "AD734C")
  block(land,x,h-.122,z,2.002,.245,2.002,tint)
  if water then
   for n=1,3 do block(land,x+rand:NextNumber(-.6,.6),h+.01,z+rand:NextNumber(-.8,.8),rand:NextNumber(.23,.69),.018,.045,"7CD9D0") end
   if z==8 then
    for n=-1,1 do block(land,x+n*.58,-1.21,z+1,.57,1.81,.092,n==0 and "79DDE0" or "33A4B7") end
   end
  elseif hill then
   model(land,(i+j)%3==0 and "Forest" or "Peak",vec(x,h,z),rand:NextNumber(.52,.88),i)
  elseif z<=-3 or (z>=4 and x>=4) or (x<-7 and z<0) then
   if rand:NextNumber()>.49 then model(land,"Forest",vec(x,0,z),rand:NextNumber(.28,.57),i) end
  end
 end end
 end
 self.clouds={}
 for i=1,32 do
  local a=i*math.pi/16
  local r=12.4+math.sin(i*14)*1.3
  local p=vec(math.sin(a)*r*1.16,-3.12+math.cos(i*9)*.64,math.cos(a)*r*.87)
  local m=model(land,"Mist",p,1.15+math.sin(i*17)*.28,a)
  if i%3==0 then table.insert(self.clouds,{m,m:GetPivot()}) end
 end
 for _,r in {{2,.035,0,12,.06,1.08},{7,.036,-1,1.06,.06,2.92},{-2,.04,-2,1.05,.07,4},{-3.5,.04,-4,4,.068,1},{-2,.03,2.05,1,.06,4},{-.5,.03,4,3,.06,1}} do
  table.insert(r,"DBB372") block(land,unpack(r))
 end
 for i=0,12 do block(land,i*.71-1,.08,.14,.51,.016,.47,i%2==0 and "E8B978" or "F1CE92",.09*i) end
 for _,a in {{-2,0,3.78,3.5},{7,-2.1,3.25,2.94},{1,4,3.56,2.86}} do
  block(land,a[1],.052,a[2],a[3],.09,a[4],"D79D60")
 end
 block(land,-4.02,.039,.32,2.3,.073,.83,"CCA974")
 for i=-4,4 do
  block(land,-5.84+i*.374,.1,.32,.36,.18,1.15,i%2==0 and "AD6635" or "854F30")
 end
 for _,x in {-7.42,-4.31} do for _,z in {-.34,.98} do block(land,x,.25,z,.17,.56,.16,"573330") end end
 model(land,"City",P.Palace+vec(0,.1,0),1.08)
 model(land,"Eastgate",P.Gate,.89)
 model(land,"Mine",P.Mine+vec(0,.1,0),.95)
 model(land,"Forest",P.Grove,.95)
 model(land,"Windmill",vec(6,0,3.2),.77,-.5)
 model(land,"Farm",vec(5.74,0,5.3),.59)
 for _,z in {-4.87,-3.42,-2.12,2.06,3.38} do
  block(land,3,.41,z,.57,.87,1.45,"BA7547")
  block(land,3,.93,z,.65,.21,1.43,"FFD184")
  block(land,3,1.19,z,.54,.37,.44,"B56A39")
 end
 self.changes=Instance.new("Model",view) self.changes.Name="Orders"
 self:layout()
 return self
end
function S:drift(t)
 for n,p in self.clouds do
  local d=t*(self.wind or 8)*.016+n
  p[1]:PivotTo(p[2]+vec(.73*math.sin(d),.16*math.cos(d),.14*math.sin(d)))
 end
end
function S:layout()
 local size=self.view.AbsoluteSize
 local radius=math.max(40,50*size.Y/math.max(1,size.X))/self.zoom
 local target=vec(self.center.X,.56,self.center.Y)
 self.cam.CFrame=CFrame.lookAt(target+vec(.39,.86,1).Unit*radius,target)
 self.unit=math.max(1,size.Y)/(2*radius*math.tan(math.rad(15)))
end
function S:screen(key)
 local q=self.cam.CFrame:PointToObjectSpace(S.points[key]+vec(0,key=="Palace" and 1.72 or key=="Yard" and .54 or 1,0))
 local sz=self.view.AbsoluteSize
 return sz*.5+Vector2.new(q.X,-q.Y)*sz.Y/(-2*q.Z*math.tan(math.rad(15)))
end
function S:pan(delta)
 local d=delta/self.unit
 local x=self.center.X-d.X*.96-d.Y*.42
 local z=self.center.Y+d.X*.28-d.Y*1.38
 self.center=Vector2.new(math.clamp(x,-9,9),math.clamp(z,-7,7))
end
function S:refresh(s,selected,route)
 self.wind=7+(s.turn+1755)%5
 local f=self.changes
 f:ClearAllChildren()
 if s.worker~="" then self.worker=model(f,"Forester",P.Worker,.99,-.41) end
 if s.store then model(f,"Storehouse",P.Yard+vec(0,.1,0))
 elseif s.crew=="Store" then
  for _,i in {-1,1} do for _,j in {-1,1} do block(f,1+i*1.38,.69,4+j, .17,1.38,.16,"8E4729") end end
  block(f,1,.49,4,3,.16,2.24,"C97435")
 end
 if s.mine==2 then model(f,"Windmill",P.Mine+vec(.85,0,-1),.53) end
 for i=1,math.ceil(s.pit/2) do block(f,6+((i-1)%3)*.48,.23+math.floor((i-1)/3)*.26,-.88,.415,.25,.53,"FFD240") end
 if s.tracks then for i=1,5 do block(f,4+i*.35,.116,i%2*.29,.19,.032,.12,"7A362D",.33) end end
 local key=selected or "Palace"
 local r=key=="Worker" and .96 or key=="Gate" and 1.32 or 1.83
 local p=P[key]
 for _,k in {-1,1} do
  block(f,p.X,.145,p.Z+k*r,2*r,.07,.11,"FFDC40")
  block(f,p.X+k*r,.145,p.Z,.11,.07,2*r,"FFDC40")
 end
 block(f,-2,.16,1.93,1.21,.08,.24,"FFFAE1")
 if route or s.job=="Gather" then
  local solid=s.job=="Gather"
  for _,pair in {{P.Grove,vec(-2,0,-4)},{vec(-2,0,-4),P.Palace+vec(0,0,-1.54)}} do
   for i=0,9 do
    local q=pair[1]:Lerp(pair[2],i/10)
    local dx=(pair[1].X==pair[2].X)
    block(f,q.X,.18,q.Z,solid and not dx and .33 or .16,.065,solid and dx and .32 or .16,solid and "FEF3B2" or "214B57")
   end
  end
 end
end
function S:deliver(wood)
 local load=Instance.new("Model",self.view)
 local from=wood and P.Grove or P.Mine
 for i=1,3 do block(load,(i-2)*.32,.39,0,.3,.56,1,wood and "A35029" or "FFC031") end
 block(load,0,.42,0,1,.61,.15,"FFF0BC")
 load.WorldPivot=cf()
 for i=0,24 do
  if not self.view.Parent then break end
  local t=i/24
  local pos=from:Lerp(P.Palace+vec(0,0,1.89),t)+vec(0,1.2*math.sin(t*math.pi)+.4,0)
  load:PivotTo(cf(pos))
  if wood and self.worker then self.worker:PivotTo(cf(pos+vec(.48,-.32,0))) end
  task.wait(.022)
 end
 load:Destroy()
end
return S
