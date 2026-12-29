local G=require(script.Parent.Voyage)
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
local function label(b,str,c)
 local g=Instance.new("BillboardGui",b)
 g.Adornee=b g.Size=UDim2.fromOffset(42,17) g.StudsOffset=V(0,1.2,0) g.AlwaysOnTop=true
 local t=Instance.new("TextLabel",g)
 t.Size=UDim2.fromScale(1,1) t.Text=str t.BackgroundColor3=color(ink)
 t.TextColor3=color(c) t.Font=Enum.Font.GothamBold t.TextSize=13
 Instance.new("UICorner",t)
end
function C.build(s)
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
function C.draw(m,s,selected,options)
 local old=m:FindFirstChild("Fleet")
 if old then old:Destroy() end
 local f=Instance.new("Folder",m) f.Name="Fleet"
 for i,t in s.tiles do
  local b=m[tostring(i)]
  local c=options[i]
  b.Color=c and color(c=="Fire" and "EC6748" or "67F5C8") or t.reef and s.turn%2==0 and color("254E73") or b:GetAttribute("Base")
  if t.owner then
   m["Lamp"..i].Color=color(teams[t.owner])
   if not c then b.Color=color(teams[t.owner]) end
  end
 end
 for k,u in s.fleet do
  if u.hp<=0 then continue end
  local p=C.pos(u.tile)+V(s.tiles[u.tile].owner and 1 or 0,.12,0)
  local c=teams[u.team]
  part(f,p,0,.1,0,3.15,.18,2.3,selected==k and gold or c)
  part(f,p,0,.4,0,2.7,.54,1.24,ink)
  part(f,p,0,.73,0,2.55,.18,1.18,"DF944B")
  local mast=part(f,p,-.48,1.75,0,.13,2.55,.13,ink)
  for j=0,4 do part(f,p,.31-j*.13,1.03+j*.33,0,1.6-j*.25,.34,.18,j==1 and c or ivory) end
  part(f,p,-.86,2.9,0,.86,.36,.18,c)
  label(mast,(u.spent and "• " or "")..u.hp.." HP",c)
 end
end
return C
