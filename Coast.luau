-- World coordinates throughout. The sea surface is at Y=20.
local A=game:GetService("AssetService")
local V=Vector3.new
local rgb=Color3.fromHex
local seed=782
local function sat(x) return math.clamp(x,0,1) end
local function soft(x)
 x=sat(x)
 return x*x*(3-2*x)
end
local function grain(x,z,k)
 return math.noise(x*.37,z*.37,k)+.48*math.noise(x*1.1,z*1.1,k)
end
local function batch()
 local mesh=assert(A:CreateEditableMesh(),"EditableMesh memory budget")
 local colors={}
 local function point(p,c,n)
  local key=c:ToHex()
  local ci=colors[key] or mesh:AddColor(c,1)
  colors[key]=ci
  return {mesh:AddVertex(p),ci,n and mesh:AddNormal(n)}
 end
 local function tri(a,b,c)
  local f=mesh:AddTriangle(a[1],b[1],c[1])
  mesh:SetFaceColors(f,{a[2],b[2],c[2]})
  if a[3] then mesh:SetFaceNormals(f,{a[3],b[3],c[3]}) end
 end
 local function finish(parent,name)
  local p=A:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
  p.Name=name p.Color=Color3.new(1,1,1) p.Position=Vector3.zero
  p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false
  p.DoubleSided=true p.Parent=parent
  return p
 end
 return point,tri,finish
end
local function field(s)
 local function height(x,z)
  local gx,gz=(x-68)/4,(z+32)/4
  local ix,iz=math.floor(gx),math.floor(gz)
  local h=-4.6+grain(x*.35,z*.35,seed)*.48
  for j=math.max(0,iz-2),math.min(15,iz+2) do
   for i=math.max(0,ix-2),math.min(15,ix+2) do
    local t=s.tiles[j*16+i+1]
    if t.rock or t.reef or t.owner then
     local dx,dz=math.abs(gx-i-.5)*4,math.abs(gz-j-.5)*4
     local r=math.sqrt(dx*dx+dz*dz)
     if t.rock then
      local n=grain(x,z,seed)
      local d=math.max(dx,dz)*.5+r*.5
      local coast=math.min(1.63+.42*n-d,1.87-math.max(dx,dz))
      -- Bridge shared edges only where both cells are impassable.
      if i<15 and s.tiles[t.id+1].rock and gx>=i+.5 and gx<=i+1.5 then
       coast=math.max(coast,1.3+.32*n-dz)
      end
      if j<15 and s.tiles[t.id+16].rock and gz>=j+.5 and gz<=j+1.5 then
       coast=math.max(coast,1.3+.32*n-dx)
      end
      local top=.6+1.65*math.abs(math.noise(i*.47,j*.47,seed+3))+.42*n
      h=math.max(h,coast>0 and .08+soft(coast*.88)*top or .08+coast*.62)
     elseif t.owner then
      h=math.max(h,.27-.69*math.max(0,r-.96))
     else
      h=math.max(h,-.48-.38*r+.14*grain(x,z,seed+5))
     end
    end
   end
  end
  return 20+h
 end
 return height
end
local function surface(x,y,z,n)
 local w=V(math.abs(n.X)^4,math.abs(n.Y)^4,math.abs(n.Z)^4)
 w=w/(w.X+w.Y+w.Z)
 local noise=w:Dot(V(grain(y,z,11),grain(x,z,29),grain(x,y,47)))
 local c=rgb("093657"):Lerp(rgb("088CA0"),soft((y-15)/3.8))
 c=c:Lerp(rgb("65FFCF"),soft((y-18)/1.8))
 c=c:Lerp(rgb("C4AC77"),soft((y-19.72)/.32))
 c=c:Lerp(rgb("FFE1A3"),soft((y-20)/.24))
 c=c:Lerp(rgb("80AE43"),soft((y-20.22+noise*.14)/.29))
 c=c:Lerp(rgb("655D50"),soft((.86-n.Y)*4)*soft((y-20.15)*4))
 c=c:Lerp(rgb("B6AA8E"),soft((y-21.25)*1.7))
 return c:Lerp(noise>0 and rgb("FFEDC5") or rgb("082C34"),sat(math.abs(noise)*.34))
end
local function ground(m,h,q,x0,z0)
 local point,tri,finish=batch()
 local N=9*q.samples
 local step=36/N
 local prev={}
 for j=0,N do
  local row={}
  local z=j*step+z0
  for i=0,N do
   local x=x0+i*step
   local y=h(x,z)
   local n=V(h(x-.2,z)-h(x+.2,z),.4,h(x,z-.2)-h(x,z+.2)).Unit
   local c=surface(x,y,z,n)
   if x==64 or x==136 or z==-36 or z==36 then y=12 c=rgb("103D56") end
   row[i]=point(V(x,y,z),c,n)
   if j>0 and i>0 then
    tri(prev[i-1],row[i-1],row[i])
    tri(prev[i-1],row[i],prev[i])
   end
  end
  prev=row
 end
 return finish(m,"ContinentalShelf")
end
local function surf(m,s,h)
 local point,tri,finish=batch()
 for _,t in ipairs(s.tiles) do
  if not t.rock and not t.owner then continue end
  local cx,cz=66+t.x*4,-34+t.y*4
  local lastA,lastB
  for i=0,32 do
   local angle=i*math.pi/16
   local d=V(math.cos(angle),0,math.sin(angle))
   local r=1
   while r<2.55 and h(cx+d.X*r,cz+d.Z*r)>19.91 do r+=.075 end
   if r<2.55 and math.noise(i*.22,t.id*.34) > -.27 then
    local a=V(cx,20.055,cz)+d*r
    local p=point(a,rgb("FCFFF2"))
    local b=point(a+d*.135,rgb("B2F6EA"))
    if lastA and math.abs(r-lastA[4])<.42 then
     tri(lastA,p,b) tri(lastA,b,lastB)
    end
    p[4]=r lastA,lastB=p,b
   else lastA=nil end
  end
 end
 local spray=finish(m,"Breakers")
 spray.CastShadow=false spray.Transparency=.21
 game:GetService("TweenService"):Create(spray,TweenInfo.new(2.3,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Transparency=.68,Position=V(.045,.046,.035)}):Play()
end
local function grove(m,s,h,q)
 local point,tri,finish=batch()
 local crowns={}
 if q.trees>1 then
  for j=1,2 do crowns[j]={batch()} end
 end
 local rng=Random.new(seed+47)
 local function ring(p,r,rx,c,phase)
  local a={}
  for j=1,6 do
   local angle=phase+j*math.pi/3
   a[j]=point(p+V(r*math.cos(angle),0,rx*math.sin(angle)),c)
  end
  return a
 end
 local function cone(p,r,dy,c,phase)
  local a=ring(p,r,r*.84,c,phase)
  local top=point(p+V(0,dy,0),c:Lerp(rgb("FFEC88"),.23))
  for j=1,6 do tri(a[j],top,a[j%6+1]) end
 end
 for id,t in ipairs(s.tiles) do
  if not t.rock then continue end
  local cx,cz=66+t.x*4,-34+t.y*4
  for j=1,5 do
   local a=rng:NextNumber()*6.28
   local x,z=cx+math.cos(a)*1.42,cz+math.sin(a)*1.42
   local p=V(x,h(x,z)-.17,z)
   cone(p,rng:NextNumber(.28,.58),rng:NextNumber(.36,.87),rgb("706B59"),a)
  end
  for j=1,q.trees do
   local a=rng:NextNumber()*6.28
   local r=j==1 and .12 or rng:NextNumber(.42,.92)
   local x,z=cx+r*math.cos(a),cz+r*math.sin(a)
   local y=h(x,z)
   if y<20.4 or math.abs(h(x+.2,z)-h(x-.2,z))+math.abs(h(x,z+.2)-h(x,z-.2))>.72 then continue end
   local scale=rng:NextNumber(.65,1.24)
   local p=V(x,y-.18,z)
   cone(p,.16,1.48*scale,rgb("75441E"),a)
   local c=rgb("0B6048"):Lerp(rgb("6C9C2E"),rng:NextNumber())
   for l=0,2 do cone(p+V(0,(.42+l*.36)*scale,0),(.69-l*.13)*scale,.95*scale,c,a+l) end
   if q.trees>1 then
    local point,tri=table.unpack(crowns[(id+j)%2+1])
    for k=1,7 do
     local theta=a+k*6.28/7
     local d=V(math.cos(theta),0,math.sin(theta))
     local side=V(-d.Z,0,d.X)*.16
     local b=p+V(0,1.55*scale,0)
     local mid=b+d*.48*scale+V(0,.2,0)
     local left,right=point(mid-side,c),point(mid+side,c)
     tri(point(b,c),left,right)
     tri(left,point(b+d*scale-V(0,.13,0),c),right)
    end
   end
  end
 end
 for j,group in ipairs(crowns) do
  local crown=group[3](m,"WindCrown"..j)
  -- Native tween tracks move only the overlapping frond tips. Trunks stay fixed.
  local tw=game:GetService("TweenService")
  tw:Create(crown,TweenInfo.new(1.35+j*.64,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Position=V(.12,.04,.065)}):Play()
 end
 return finish(m,"CoastalGrove")
end
return function(m,s,q)
 local height=field(s)
 for _,x in {64,100} do for _,z in {-36,0} do ground(m,height,q,x,z) end end
 grove(m,s,height,q)
 if q.trees>1 then surf(m,s,height) end
 return {getTerrainHeight=height}
end
