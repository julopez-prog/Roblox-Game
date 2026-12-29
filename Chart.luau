local quality=require(script.Parent.GraphicsQuality)
local C={}
local V=Vector3.new
local function color(c) return Color3.fromHex(c) end
local ink,gold,ivory="183348","FFB94A","FFF0C6"
local teams={[0]=gold,"19EFCA","FF5847"}
function C.pos(i) return V(100+((i-1)%16-7.5)*4,20,(math.ceil(i/16)-8.5)*4) end
local function part(m,p,x,y,z,w,h,d,c,name)
 local b=Instance.new("Part")
 b.Name=name or "Detail" b.Size=V(w,h,d) b.Position=p+V(x,y,z)
 b.Anchored=true b.CanCollide=false b.CanTouch=false b.CanQuery=false
 b.Color=color(c) b.Material=Enum.Material.SmoothPlastic
 b.TopSurface=Enum.SurfaceType.Smooth b.BottomSurface=Enum.SurfaceType.Smooth
 b.Parent=m return b
end
local function fallback(s)
 local m=Instance.new("Model") m.Name="Tidewatch"
 local rng=Random.new(47)
 part(m,V(100,20,0),0,-4.2,0,560,.6,400,"12364A","Sea")
 part(m,V(100,20,0),0,-2,0,68,3,68,ink,"Plinth")
 part(m,V(100,20,0),0,-.68,0,66,0.3,66,gold)
 for i,t in s.tiles do
  local p=C.pos(i)
  local c=t.rock and "E7C184" or t.reef and "6DDED0" or (i+t.y)%2==0 and "197D93" or "21899A"
  local b=part(m,p,0,-.5,0,3.96,1,3.96,c,tostring(i))
  b:SetAttribute("Base",b.Color)
  if t.rock then
   part(m,p,0,.27,0,3.6,.55,3.6,"89B75C")
   for j=1,2 do
    local x,z=j*1.5-2.2,rng:NextNumber(-.9,.9)
    part(m,p,x,1,z,.32,1,.32,"804633")
    for q=0,2 do
     local a=1.55-q*.4
     part(m,p,x,1.42+q*.54,z,a,.74,a,({"146352","27855F","6DAF61"})[q+1]).CFrame*=CFrame.Angles(0,.6,0)
    end
   end
  elseif t.owner then
   part(m,p,-.85,.22,0,2.1,.44,2.4,"D19C60")
   part(m,p,-.85,1.3,0,1.35,2,1.35,ivory)
   part(m,p,-.85,1.55,0,1.4,.46,1.4,"D55C39")
   part(m,p,-.85,2.4,0,1.9,.25,1.9,ink)
   part(m,p,-.85,3,0,1.18,1,1.18,gold,"Lamp"..i).Material=Enum.Material.Neon
   part(m,p,-.85,3.62,0,1.8,.32,1.8,ink)
   part(m,p,-.85,4,0,.95,.46,.95,ink)
   part(m,p,-.85,4.45,0,.2,.65,.2,gold)
  elseif i%3==0 or t.reef then
   part(m,p,.35,.035,.4,1.25,.055,.14,"A0EBDA")
   part(m,p,-.5,.035,.75,.8,.055,.1,"A0EBDA")
  end
 end
 m.Parent=workspace
 return m
end
local models=setmetatable({},{__mode="k"})
local function ship(m,k,u,q)
 local f=Instance.new("Model",m) f.Name="Ship"..k
 local p=Vector3.zero
 local c=teams[u.team]
 local hull=part(f,p,0,.18,0,3.2,.48,1.44,ink,"Hull")
 f.PrimaryPart=hull
 part(f,p,0,.46,0,3,.19,1.25,"BE783F")
 part(f,p,0,.56,.65,3,.17,.15,c)
 part(f,p,-.47,1.45,0,.13,2.32,.13,ink)
 for j=0,4 do
  part(f,p,.39-j*.15,.85+j*.34,.22-j*.11,1.82-j*.29,.38,.2,j==1 and c or ivory).CFrame*=CFrame.Angles(-.32,0,0)
 end
 local flag=part(f,p,-.9,2.68,0,1,.4,.14,c)
 if q.shadows then
  local tween=game:GetService("TweenService")
  tween:Create(flag,TweenInfo.new(.71+k*.057,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Size=V(.82,.32,.24)}):Play()
  for _,sign in {-1,1} do
   local wake=part(f,p,.22,-.105,.83*sign,2.14,.045,.14,"CCFFF9")
   wake.CastShadow=false wake.Transparency=.33
   tween:Create(wake,TweenInfo.new(1.25+k*.07,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Transparency=.82,Size=V(2.72,.045,.21)}):Play()
  end
 end
 return f
end
function C.build(s)
 for _=1,90 do
  if workspace.CurrentCamera.ViewportSize.Y>100 then break end
  game:GetService("RunService").RenderStepped:Wait()
 end
 local name=quality.choose(workspace.CurrentCamera.ViewportSize)
 local q=quality[name]
 local m=Instance.new("Model") m.Name="Tidewatch"
 local ok,coast=pcall(require(script.Parent.Coast),m,s,q)
 if not ok then
  warn("Tidewatch terrain fallback",coast)
  m:Destroy() m=fallback(s)
 else
  local v=V(100,20,0)
  part(m,v,0,-8.6,0,500,1,420,"093651","Sea")
  -- Offshore soundings mark the playable perimeter.
  for i=0,16 do
   local d=-32+4*i
   for _,sign in {-1,1} do
    part(m,v,d,.08,sign*32,.82,.09,.13,"FFE6AD")
    part(m,v,sign*32,.08,d,.13,.09,.82,"FFE6AD")
   end
  end
  for i,t in s.tiles do
   local p=C.pos(i)
   if t.reef then
    local b=part(m,p,0,.07,0,2.2,.16,.66,"64EDD8","Reef"..i)
    b.Shape=Enum.PartType.Ball
    b.CFrame*=CFrame.Angles(0,.55,0)
    part(m,p,.45,.09,.64,1.31,.13,.31,"CEFFEC").Shape=Enum.PartType.Ball
   elseif t.owner then
    local base=coast.getTerrainHeight(p.X,p.Z)-20
    part(m,p,-.7,base-.12,0,2.5,.45,2.7,"B69260")
    for j=0,4 do
     local w=1.66-j*.16
     local b=part(m,p,-.74,base+.32+j*.53,0,.58,w,w,j%2==0 and ivory or "C84631")
     b.Shape=Enum.PartType.Cylinder b.CFrame*=CFrame.Angles(0,0,math.pi/2)
    end
    part(m,p,-.74,base+2.81,0,1.8,.22,1.8,ink)
    part(m,p,-.74,base+3.35,0,1.18,1,1.18,gold,"Lamp"..i).Material=Enum.Material.Neon
    part(m,p,-.74,base+3.92,0,1.66,.2,1.66,ink)
   end
  end
  m.Parent=workspace
 end
 local f=Instance.new("Folder",m) f.Name="Fleet"
 local data={fleet={},tiles={},focus=ok and require(script.Parent.Daylight)(q) or function() end}
 for k,u in s.fleet do data.fleet[k]=ship(f,k,u,q) end
 for i=1,25 do
  local b=part(m,C.pos(1),0,.12,0,3.83,.045,3.83,teams[1],"Order"..i)
  b.CastShadow=false b.Transparency=1 data.tiles[i]=b
 end
 models[m]=data
 m:SetAttribute("Quality",name)
 return m
end
function C.focus(m,dist,motion)
 models[m].focus(dist,motion)
end
function C.draw(m,s,selected,options)
 local data=models[m]
 local used=0
 for i,op in options do
  used+=1
  local b=data.tiles[used]
  b.Position=C.pos(i)+V(0,.12,0)
  b.Color=color(op=="Fire" and "FF6544" or "56FFBD")
  b.Transparency=.42
 end
 for i=used+1,#data.tiles do data.tiles[i].Transparency=1 end
 if data.turn~=s.turn then
  for i,t in s.tiles do
   if not t.reef then continue end
   local reef=m:FindFirstChild("Reef"..i) or m[tostring(i)]
   reef.Color=color(s.turn%2==0 and "183048" or "70FFE6")
  end
 end
 for _,i in {68,136,189} do m["Lamp"..i].Color=color(teams[s.tiles[i].owner]) end
 data.turn=s.turn
 for k,u in s.fleet do
  local f=data.fleet[k]
  if u.hp<=0 then f.Parent=nil continue end
  f.Parent=m.Fleet
  local beacon=s.tiles[u.tile].owner
  local p=C.pos(u.tile)+V(beacon and 1 or 0,beacon and .72 or .38,0)
  f:PivotTo(CFrame.new(p)*CFrame.Angles(0,beacon and math.pi/2 or .25,0))
  f.Hull.Color=color(selected==k and gold or teams[u.team])
 end
end
return C
