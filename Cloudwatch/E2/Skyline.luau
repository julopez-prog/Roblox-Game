-- The campaign keeps its camera state while this director owns the lens.
local rs=script.Parent
local V=require(rs.Highlands)
local T=require(rs.Reach)
local Stage=require(rs.RangeStage)
local Audio=require(rs.CloudAudio)
local run=game:GetService("RunService")
local input=game:GetService("UserInputService")
local v,cf,hex=Vector3.new,CFrame.new,Color3.fromHex
local S={}
function S.place(parent,key,pos,scale,yaw,team)
 local m=V.place(parent,key,pos,T.colors[team or 1],math.rad(yaw or 0),"Focus")
 m:ScaleTo(scale or 1)
 return Stage.finish(m,key)
end
function S.emblem(target,tier)
 local vf=Instance.new("ViewportFrame")
 vf.BackgroundTransparency=1 vf.Size=UDim2.fromScale(1,1)
 vf.Name="Seal" vf.Ambient=hex("C4D6EC") vf.LightColor=hex("FFE7C2") vf.LightDirection=v(-.36,-.6,-.83)
 vf.Parent=target
 local c=Instance.new("Camera",vf)
 c.FieldOfView=29 c.CFrame=CFrame.lookAt(v(.1,2.3,7.4),v(0,1.53,0))
 vf.CurrentCamera=c
 task.spawn(function()
  local m=V.place(nil,"Insignia"..tier,Vector3.zero,nil,0,"Focus")
  if target.Parent then m.Parent=vf else m:Destroy() end
 end)
end
local function light(parent,pos,size,col)
 local part=V.box(parent,pos,v(size,size,size),col)
 part.Material=Enum.Material.Neon
 return part
end
local function emitter(part,col,speed,life,big)
 local p=Instance.new("ParticleEmitter")
 p.Texture="rbxasset://textures/particles/smoke_main.dds"
 p.Rate=0 p.Speed=NumberRange.new(speed*.4,speed)
 p.Lifetime=NumberRange.new(life*.8,life)
 p.Color=ColorSequence.new(hex(col))
 p.LightEmission=big and .25 or .85
 p.SpreadAngle=Vector2.new(65,65)
 p.Size=NumberSequence.new(big and 6 or .19,big and 11 or .04)
 p.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.28,big and .57 or .05),NumberSequenceKeypoint.new(1,1)})
 p.Parent=part return p
end
function S.open(ui)
 local a={start=os.clock(),offset=Vector2.zero,modal=0,stick=Vector2.zero,links={}}
 local o=v(486,0,0)
 local cam=workspace.CurrentCamera
 local pref=ui.pref
 local root=Instance.new("Model") root.Name="Harbour • Keep" root.Parent=workspace
 a.root=root
 local clouds=Instance.new("Model",root) clouds.Name="Vapour"
 local extras=Instance.new("Model",root) extras.Name="Court"
 local decorations=Instance.new("Model",root) decorations.Name="Standards"
 local lights,cloudPuffs={},{}
 local ripples,pines={},{}
 local function place(key,x,y,h,size,rot,parent)
  return S.place(parent or root,key,o+v(x*4,h or 0,y*4),size,rot)
 end
 local level=math.clamp(ui.s.era or 1,1,3)
 local sites={
  ["0:0"]={"Aureole",1.31},["-2:0"]={"Starbridge",.98},
  ["2:-1"]={"Aurum"..level,.99},["1:-2"]={"Facet"..level,.94},
  ["-1:-1"]={"Timber"..level,.91},["2:1"]={"Arc"..level,.88},
  ["3:0"]={"Bore"..level,.85},["0:2"]={"Market",1.05},
  ["1:2"]={"TerraceFarm",1},["-1:2"]={"Wharf",.92},
  ["1:0"]={"BastionGate",.82,90},["-3:1"]={"Haven2",.86},
  ["0:1"]={"SunwardGuard",.81},["-1:1"]={"Longbow",.86},
  ["-3:-1"]={"Forestbank",1.12},["2:2"]={"Forestbank",.93},
  ["0:-2"]={"Waylight",.86},["3:-2"]={"Alpine",1.2},
 }
 for x=-4,4 do for y=-3,3 do
  if math.abs(x)+math.abs(y)>6 or (x==4 and y>0) then continue end
  local river=x==-2 or y==3 and x<0
  local height=river and -.28 or math.noise(x*.56,y*.54)*.3
  local key=x>=2 and y<=0 and "Mesa" or "Meadow"
  local item=sites[x..":"..y]
  place(river and "Torrent" or key,x,y,height,1,((x+3*y)%4)*90)
  if river then
   for j=1,4 do
    local line=V.box(extras,o+v(x*4+math.sin(j*3+y),height+.114,y*4-1.94+.79*j),v(.55,.018,.046),"AFE6DC")
    table.insert(ripples,{line,line.CFrame})
    line.Material=Enum.Material.Glass line.Reflectance=.2
   end
  else place(key=="Mesa" and "Goldgrass" or "Rushes",x,y,height+.04,.95,90*x,extras) end
  if item then place(item[1],x,y,height,item[2],item[3] or 0)
  elseif y==-3 or x==-4 and y<=0 then place("Alpine",x,y,height-.35,1.3+.19*math.cos(x*7+y),x*65)
  elseif not river and (x*y%3==0 or x==-3) and x~=-1 then
    local m=place("Forestbank",x,y,height,.84,47*x)
    table.insert(pines,{m,m:GetPivot()})
   end
 end end
 for j=1,38 do
  local r=j*math.pi/19
  local pos=o+v(20*math.sin(r),-4.15+.62*math.cos(r*4),16.6*math.cos(r))
  local bank=S.place(clouds,"Mist",pos,1.17+.35*math.sin(j*1.9),j*17)
  if j%5==0 then
   local anchor=V.box(clouds,pos,v(.1,.1,.1),"FFFFFF") anchor.Transparency=1
   table.insert(cloudPuffs,emitter(anchor,"D4EDFF",.85,5,true))
  end
 end
 local origin=clouds:GetPivot()
 for _,delta in {v(0,3.9,0),v(8,1.6,4),v(-4,1.95,-4),v(0,3,-8)} do
  table.insert(lights,light(root,o+delta,.19,"FFBA51"))
 end
 local sparks=emitter(lights[2],"FFD165",2.9,.91)
 local chips=emitter(lights[3],"DCA568",1.6,1.18)
 local motes=emitter(lights[4],"A4F9FF",.83,2.2)
 local blur=Instance.new("DepthOfFieldEffect",cam)
 blur.Name="HarbourFocus" blur.InFocusRadius=23 blur.NearIntensity=.18 blur.FarIntensity=.21
 local rays=Instance.new("SunRaysEffect",cam)
 rays.Intensity=.042 rays.Spread=.45
 local function premium(idx)
  if not a.root.Parent then return end
  decorations:ClearAllChildren()
  local function trim(x,y,h,w,d,color)
   return V.box(decorations,o+v(x,h,y),v(w,.13,d),color)
  end
  trim(-1.6,1.62,1.45,.07,.07,"DBAD61").Size=v(.08,2.65,.08)
  a.flag=trim(-1.19,1.62,2.42,.8,.09,"32B7B4") a.flag.Size=v(.81,.46,.08)
  if idx>=3 then for j=-1,0 do trim(j*4,9.35,.77,2.3,.1,"DCAA64") end end
  if idx>=4 then trim(0,0,3.67,1.1,1.1,"FFD458").Material=Enum.Material.Metal end
  if idx>=5 then light(decorations,o+v(0,4.28,-8),.12,"91F8FF").Size=v(.085,4.7,.085) end
  if idx>=6 then place("Insignia6",1,.39,1.2,.35,0,decorations) end
  if idx>=8 then place("Insignia8",-1,0,0,.81,0,decorations) end
  a.peak=idx
 end
 a.reward=premium
 local lean=0
 local nextBeat=0 local horn=10
 function a.skip() a.start=os.clock()-3 end
 table.insert(a.links,input.InputChanged:Connect(function(i)
  if i.KeyCode==Enum.KeyCode.Thumbstick2 then a.stick=Vector2.new(i.Position.X,-i.Position.Y) end
 end))
 table.insert(a.links,run.PreRender:Connect(function(dt)
  if a.battle then blur.Enabled=false rays.Enabled=false return end
  local locked=pref.still or pref.static or pref.simple
  local elapsed=os.clock()-a.start
  local t=locked and 0 or elapsed
  local sweep=locked and 0 or (1-math.min(1,t/2.25))^3
  local screen=cam.ViewportSize
  local aspect=screen.X/math.max(1,screen.Y)
  local cursor=input.PreferredInput==Enum.PreferredInput.Gamepad and a.stick or input.MouseEnabled and (input:GetMouseLocation()/screen-Vector2.one*.5)*2 or Vector2.zero
  a.offset=a.offset:Lerp(locked and Vector2.zero or cursor,1-math.exp(-dt*4))
  local angle=.48+.089*math.sin(t*math.pi/6)+a.offset.X*.043-.47*sweep
  local pitch=.657+.013*math.sin(t*math.pi/3)+.029*a.offset.Y-.5*sweep
  local small=aspect<1
  local modal=a.deep and 1 or 0
  a.modal+=((locked and 0 or modal)-a.modal)*(1-math.exp(-dt*7))
  local distance=(small and 43/aspect or math.max(65,109/aspect))*(1-.049*a.modal-(a.exit or 0)*.22)
  distance=distance+(23-distance)*sweep
  local focus=o+v(0,1-sweep*4.4,0)
  local pose=CFrame.lookAt(focus+v(math.sin(angle)*math.cos(pitch),math.sin(pitch),math.cos(angle)*math.cos(pitch))*distance,focus)
  local off=small and v(0,-distance*.151,0) or v(-distance*.128*math.min(aspect,2),0,0)
  cam.FieldOfView=39 cam.CFrame=pose*cf(off) cam.Focus=cf(o)
  rays.Enabled=not pref.simple blur.Enabled=not locked blur.FocusDistance=distance
  blur.InFocusRadius=28-16*a.modal
  if locked then return end
  if elapsed>=nextBeat then
   local k=math.floor(elapsed/2)
   nextBeat=(k+1)*2
   cloudPuffs[k%#cloudPuffs+1]:Emit(4)
   if k%3==1 then sparks:Emit(9) elseif k%3==2 then chips:Emit(6) else motes:Emit((a.peak or 1)>=5 and 10 or 4) end
  end
  if elapsed>=horn and not a.deep then Audio.cue("Aegis",.19) horn=elapsed+24 end
  for j,p in lights do p.Transparency=.18+.16*math.sin(6*t+j) end
  if a.peak and a.peak>=7 and a.flag.Parent then a.flag.CFrame=cf(a.flag.Position)*CFrame.Angles(0,.24*math.sin(t*2.5),0) end
  lean+=dt
  if lean>=.05 then
   for j,p in pines do p[1]:PivotTo(p[2]*CFrame.Angles(0,0,.021*math.sin(t*1.46+j*.46))) end
   for j,p in ripples do
    local k=(t*.27+j*.29)%1 p[1].CFrame=p[2]+v(0,0,k-.5) p[1].Transparency=1-.71*math.sin(k*math.pi)
   end
   lean=0 clouds:PivotTo(origin+v(.58*math.sin(t*math.pi/6),.16*math.cos(t*math.pi/3),0)) end
 end))
 function a.destroy()
  for _,c in a.links do c:Disconnect() end
  root:Destroy() blur:Destroy() rays:Destroy()
 end
 return a
end
return S
