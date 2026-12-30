-- Right handed Blender X,Y,Z becomes Studio X,Z,-Y. All mesh pivots stay in author space.
local atlas=require(script.Parent.Atlas)
local asset=game:GetService("AssetService")
local Run=game:GetService("RunService")
local tween=game:GetService("TweenService")
local V={map=false,forceProxy=false}
local colors={"FF813A","B87BF7","328BF9","EF4162"}
local cache,sources,loading={},{},{}
local hex,vec,cf,rot=Color3.fromHex,Vector3.new,CFrame.new,CFrame.Angles
local function solid(p)
 p.Anchored=true p.CanTouch=false p.CanQuery=false p.CanCollide=false
 p.Material=Enum.Material.SmoothPlastic
 return p
end
function V.box(parent,pos,size,c)
 local p=solid(Instance.new("Part"))
 p.Color=hex(c) p.Size=size p.Position=pos p.Parent=parent
 return p
end
local function bind(model,bone,p,transform)
 p.Name=bone p.CFrame=transform p:SetAttribute("Bind",transform) p.Parent=model
end
local function assemble(key,proxy)
 local m=Instance.new("Model") m.Name=key
 local set=atlas[key]
 assert(set,"Missing "..key)
 m:SetAttribute("Design",key) m:SetAttribute("Geometry",proxy and "Proxy" or "Blender")
 for bone,row in pairs(set[2]) do
  if proxy then
   for _,a in ipairs(row[4]) do
    local x,y,z,w,d,h,rx,ry,rz,c,n,tip=unpack(a)
    local r=cf(x,z,-y)*rot(0,rz,0)*rot(0,0,-ry)*rot(rx,0,0)
    local p=V.box(m,vec(),vec(w,h,d),c)
    if n>4 then
     if tip<=.43 then
      p.Size=vec(w,h*.38,d)
      for i=1,3 do
       local k=1-(1-tip)*i*.26
       local tier=V.box(m,vec(),vec(w*k,h*.26,d*k),c)
       bind(m,bone,tier,r*cf(0,h*(.25*i-.08),0))
      end
      r=r*cf(0,-h*.31,0)
     else p.Shape=Enum.PartType.Cylinder p.Size=vec(h,w,d) r=r*rot(0,0,math.pi/2) end
    end
    bind(m,bone,p,r)
   end
  else
   local mesh=assert(asset:CreateEditableMesh(),"mesh memory")

   local verts,tri,ids,pal=row[1],row[2],{},{}
   for i,c in ipairs(row[3]) do pal[i-1]=mesh:AddColor(hex(c),1) end
   local lo,hi=vec(100,100,100),vec(-100,-100,-100)
   for i=1,#verts,3 do
    local v=vec(verts[i],verts[i+2],-verts[i+1])*.001
    lo=lo:Min(v) hi=hi:Max(v)
   end
   local center=(lo+hi)*.5
   local low={}
   for i,c in ipairs(row[3]) do low[i-1]=mesh:AddColor(hex(c):Lerp(hex("1E2E3D"),.26),1) end
   for i=1,#verts,3 do
    ids[(i-1)/3]=mesh:AddVertex(vec(verts[i],verts[i+2],-verts[i+1])*.001-center)
   end
   for i=1,#tri,4 do
    local face=mesh:AddTriangle(ids[tri[i]],ids[tri[i+1]],ids[tri[i+2]])
    local col=pal[tri[i+3]]
    local function shade(j)
     return verts[tri[i+j]*3+3]*.001<center.Y-.005 and low[tri[i+3]] or col
    end
    mesh:SetFaceColors(face,{shade(0),shade(1),shade(2)})
    local normal=mesh:AddNormal()
    mesh:SetFaceNormals(face,{normal,normal,normal})
   end
   local compact=asset:CreateEditableMeshAsync(Content.fromObject(mesh),{FixedSize=true})
   if compact then mesh:Destroy() mesh=compact end
   table.insert(sources,mesh)
   local p=solid(asset:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box}))
   p.Color=hex("FFFFFF")
   bind(m,bone,p,cf(center))
  end
 end
 m.WorldPivot=cf()
 return m
end
function V.place(parent,name,pos,color,angle,lod)
 local k=table.find(colors,color) or 1
 local key=(atlas[name.."_Focus"] and name or tostring(k)..name).."_"..(lod or (V.map and "Map" or "Focus"))
 local id=key..(V.forceProxy and "_proxy" or "")
 while loading[id] do task.wait() end
 if not cache[id] then
  loading[id]=true
  local ok,template=pcall(assemble,key,V.forceProxy)
  if not ok then warn("Cloudmarch fallback",key,template) template=assemble(key,true) end
  cache[id]=template loading[id]=nil
 end
 local m=cache[id]:Clone() m.Name=name
 m:PivotTo(cf(pos)*rot(0,angle or 0,0)) m.Parent=parent
 return m
end
local function pose(m,t,travel,lean)
 local root=m:GetPivot()
 for _,p in ipairs(m:GetChildren()) do
  local f=p:GetAttribute("Bind")
  if not f then continue end
  local n=p.Name
  local q=cf()
  if n=="Rear" or n=="Front" then
   local pivot=vec(n=="Rear" and -1.068 or 1.068,.46,0)
   q=cf(pivot)*rot(0,0,-travel/.46)*cf(-pivot)
  elseif n=="LegL" or n=="LegR" or n:sub(1,4)=="Hoof" then
   local s=(n=="LegL" or n=="Hoof11" or n=="Hoof-1-1") and 1 or -1
   local a=s*math.sin(2*math.pi*t)
   q=cf(0,.85+math.max(0,a)*.095,0)*rot(0,0,a*.32)*cf(0,-.85,0)
  elseif n=="WingL" or n=="WingR" then
   q=cf(0,.4,0)*rot(0,0,(n=="WingL" and 1 or -1)*.32*math.sin(t*math.pi))*cf(0,-.4,0)
  end
  p.CFrame=root*rot(lean or 0,0,0)*q*f
 end
end
function V.move(m,goal,fx)
 if not fx then m:PivotTo(goal) return end
 local a=m:GetPivot() local dist=(a.Position-goal.Position).Magnitude
 local bike=m:FindFirstChild("Front")
 task.spawn(function()
  local t=0
  while t<1 and m.Parent do
   t=math.min(1,t+Run.RenderStepped:Wait()/.26)
   if not m.Parent then break end
   local f=t*t*(3-2*t)
   m:PivotTo(a:Lerp(goal,f))
   pose(m,t,dist*f,bike and math.sin(t*math.pi)*.14 or 0)
  end
 end)
end
function V.fade(m,d,delta)
 for _,p in m:GetChildren() do if p:IsA("BasePart") then tween:Create(p,TweenInfo.new(d),{Position=p.Position+delta,Transparency=1}):Play() end end
 game:GetService("Debris"):AddItem(m,d+.02)
end
function V.burst(parent,pos,c,time)
 time=time or .30
 for i=1,8 do
  local a=i*math.pi/4
  local p=V.box(parent,pos,vec(.11,.23,.11),c or "FFD283")
  p.Material=Enum.Material.Neon
  tween:Create(p,TweenInfo.new(time),{Position=pos+vec(1.44*math.cos(a),.38+i%3*.34,1.44*math.sin(a)),Transparency=1}):Play()
  game:GetService("Debris"):AddItem(p,time)
 end
end
function V.capital(parent,pos,color,level,lod)
 local k=table.find(colors,color) or 1
 local city=V.place(parent,"City",pos,color,0,lod)
 for i=2,math.min(4,level) do
  V.box(city,pos+vec(-.65+(i-2)*.65,.53,1.12),vec(.46,.37,.33),i==4 and "FFD476" or color)
  V.box(city,pos+vec(-.65+(i-2)*.65,.77,1.12),vec(.61,.09,.48),"FFDFAD")
 end
 if V.map and not lod then
  local mark=V.box(parent,pos+vec(0,3.14,0),vec(.84,.74,.84),color)
  return mark
 end
 local g=V.place(parent,"Guardian",pos+vec(0,k==4 and 3.34 or 3.07,-.28),color,0,lod)
 g.Name=({"Phoenix","StormDragon","Leviathan","CelestialStag"})[k]
 return g
end
function V.celebrate(m,c,fx)
 local origin=m:GetPivot()
 if not fx then return end
 V.burst(m.Parent,origin.Position,c,.67)
 task.spawn(function()
  local t=0
  while m.Parent and t<1 do
   t=math.min(1,t+Run.RenderStepped:Wait()/.89)
   if not m.Parent then return end
   local u=math.sin(t*math.pi)
   m:PivotTo(origin*cf(0,u*(m.Name=="Phoenix" and .63 or .14),0)*rot(0,u*.63,0))
   pose(m,t,0,0)
  end
 end)
end
function V.scene(parent,k)
 local color=colors[k]
 for i=-2,2 do for j=-2,2 do
  if math.abs(i)+math.abs(j)>3 then continue end
  local p=vec(i*4,0,j*4)
  local edge=i+j
  local water=edge>=3 or (i==-2 and j>=0)
  local hill=j==-2 or i==-2 and j<0
  local tint=water and "227D90" or hill and "728477" or ({"D79D59","52746C","54757F","578562"})[k]
  if (i+j)%2==0 and not water then tint=({"E5B76C","77938D","72959D","7FA26D"})[k] end
  V.box(parent,p-vec(0,1.12,0),vec(3.977,2,3.977),"39444C")
  V.box(parent,p-vec(0,.24,0),vec(3.99,.48,3.99),tint)
  if i==0 and j==0 then V.capital(parent,p,color,4,"Focus")
  elseif i==1 and j==0 then V.place(parent,"Rider",p,color,-.45,"Focus")
  elseif i==0 and j==1 then V.place(parent,"Warrior",p,color,-.6,"Focus")
  elseif water then V.place(parent,"Water",p)
  elseif hill then V.place(parent,"Peak",p,nil,i*.72)
  elseif i==-1 and j==0 then V.place(parent,"Farm",p,color)
  elseif i==0 and j==-1 then V.place(parent,"Windmill",p,color)
  elseif (i+j)%2==1 then V.place(parent,"Forest",p)
  else V.place(parent,"Field",p) end
 end end
end
function V.title(view,k)
 local cam=Instance.new("Camera")
 cam.FieldOfView=31 cam.CFrame=CFrame.lookAt(vec(16,19,28),vec(0,.4,0))
 cam.Parent=view view.CurrentCamera=cam
 view.Ambient=hex("AAB7D1") view.LightColor=hex("FFEAC0") view.LightDirection=vec(-.55,-1,-.28)
 V.scene(view,k)
end
return V
