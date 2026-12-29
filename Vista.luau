-- Blender frusta -> one shared mesh per silhouette and livery, cloned across the board.
local data=require(script.Parent.CloudKit)
local asset=game:GetService("AssetService")
local V={}
local cache={}
local sources={}
local hex=Color3.fromHex
local function fixed(p)
 p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false
 p.Material=Enum.Material.SmoothPlastic
 return p
end
local function build(parts,color)
 local m=assert(asset:CreateEditableMesh())
 table.insert(sources,m)
 local palette={}
 for _,row in ipairs(parts) do
  local x,y,z,w,d,h,c,n,tip,angle=unpack(row)
  if c=="FF813A" and color then c=color end
  if color=="Snow" then c=c=="B66239" and "8B92B2" or "FFFFFF" end
  if not palette[c] then palette[c]=m:AddColor(hex(c),1) end
  local cid=palette[c]
  local function tri(i,j,k)
   local f=m:AddTriangle(i,j,k)
   m:SetFaceColors(f,{cid,cid,cid})
   local normal=m:AddNormal()
   m:SetFaceNormals(f,{normal,normal,normal})
  end
  local ids={}
  for side=0,1 do
   for k=0,n-1 do
    local a=angle+math.pi/n+k*2*math.pi/n
    local r=(side==1 and tip or 1)*(n==4 and .70710678 or .5)
    ids[side*n+k]=m:AddVertex(Vector3.new(x+w*r*math.cos(a),z+h*(side-.5),-y-d*r*math.sin(a)))
   end
  end
  for k=1,n-2 do tri(ids[0],ids[k+1],ids[k]) tri(ids[n],ids[n+k],ids[n+k+1]) end
  for k=0,n-1 do
   local t=(k+1)%n
   tri(ids[k],ids[t],ids[t+n]) tri(ids[k],ids[t+n],ids[k+n])
  end
 end
 local p=fixed(asset:CreateMeshPartAsync(Content.fromObject(m),{CollisionFidelity=Enum.CollisionFidelity.Box}))
 p.DoubleSided=true p.Color=hex("FFFFFF")
 return p
end
function V.box(parent,pos,size,c)
 local p=fixed(Instance.new("Part"))
 p.Size=size p.Position=pos p.Color=hex(c) p.Parent=parent
 return p
end
-- Keep the same Blender silhouettes playable on clients without mesh permissions.
local function blocks(parts,color)
 local model=Instance.new("Model")
 for _,row in ipairs(parts) do
  local x,y,z,w,d,h,c,n,tip,angle=unpack(row)
  if c=="FF813A" and color then c=color end
  if color=="Snow" then c=c=="B66239" and "8B92B2" or "FFFFFF" end
  local levels=tip<.5 and 3 or 1
  for i=1,levels do
   local r=1-(1-tip)*(i-1)/levels
   local p=V.box(model,Vector3.new(x,z-h/2+h*(i-.5)/levels,-y),Vector3.new(w*r,h/levels,d*r),c)
   p.Orientation=Vector3.new(0,math.deg(angle),0)
  end
 end
 model.WorldPivot=CFrame.identity
 return model
end
local enabled=true
local priority={Peak=true,Forest=true,City=true,Warrior=true,Cloud=true,Spark=true}
local allocated=0
function V.place(parent,name,pos,color,angle)
 local key=name..(color or "")
 if not cache[key] then
  if enabled and priority[name] and allocated<7 then
   local ok,m=pcall(build,data[name],color)
   if ok then allocated+=1 cache[key]=m else enabled=false warn("Using block library",m) end
  end
  if not cache[key] then cache[key]=blocks(data[name],color) end
 end
 local p=cache[key]:Clone() p.Name=name
 p:PivotTo(CFrame.new(pos)*CFrame.Angles(0,angle or 0,0)) p.Parent=parent
 return p
end
function V.fade(object,t,offset)
 local tween=game:GetService("TweenService")
 local function fade(p)
  if p:IsA("BasePart") then tween:Create(p,TweenInfo.new(t),{Transparency=1,Position=p.Position+offset}):Play() end
 end
 fade(object)
 for _,p in ipairs(object:GetDescendants()) do fade(p) end
 game:GetService("Debris"):AddItem(object,t+.03)
end
function V.burst(parent,pos)
 for i=1,10 do
  local a=math.pi*.2*i
  V.fade(V.place(parent,"Spark",pos),.58,Vector3.new(2*math.cos(a),i%3+1,2*math.sin(a)))
 end
end
function V.title(view)
 local camera=Instance.new("Camera")
 camera.CFrame=CFrame.lookAt(Vector3.new(0,6,19),Vector3.new(0,2,0))
 camera.FieldOfView=34 camera.Parent=view view.CurrentCamera=camera
 view.Ambient=hex("C0C3DE") view.LightColor=hex("FFF6DB")
 view.LightDirection=Vector3.new(-.6,-1,-.5)
 V.box(view,Vector3.new(0,-.52,0),Vector3.new(150,1,40),"28C8FF")
 for _,side in ipairs({-1,1}) do
  for i=1,7 do
   local x=side*(i*2+2)
   local p=V.place(view,"Peak",Vector3.new(x,0,-9+i%3),"Snow",i*.6)
   if p:IsA("BasePart") then p.Size*=1.4+i%3*.45 p.Color=hex("C4DEFF") else p:ScaleTo(1.4+i%3*.45) end
   V.box(view,Vector3.new(x,.11,1+i%2),Vector3.new(3,.52,5),"9EE650")
   V.place(view,i==2 and "City" or "Forest",Vector3.new(x,.37,1+i%2),"FF813A",i*.1)
  end
 end
end
function V.release()
 for _,template in pairs(cache) do template:Destroy() end
 for _,mesh in ipairs(sources) do mesh:Destroy() end
 table.clear(cache) table.clear(sources) allocated=0
end
return V
