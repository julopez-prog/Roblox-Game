-- View only. Every ground tile comes from the server's permitted footprint.
local rs=script.Parent
local V=require(rs.Highlands)
local T=require(rs.Reach)
local Stage=require(rs.RangeStage)
local S={}
local v,cf,ang=Vector3.new,CFrame.new,CFrame.Angles
local function box(p,pos,w,h,d,col)
 return V.box(p,pos,v(w,h,d),col)
end
local function put(p,key,pos,size,angle,k)
 local m=V.place(p,key,pos,T.colors[k or 1],angle or 0,"Focus")
 m:ScaleTo(size)
 return Stage.finish(m,key)
end
local function shadow(p,pos,d,col)
 local a=box(p,pos,.052,d,d,col or "32654C")
 a.Shape=Enum.PartType.Cylinder a.CFrame*=ang(0,0,math.pi*.5)
 return a
end
local function coord(i) return (i-1)%64,math.floor((i-1)/64) end
function S.point(b,i)
 local x,y=coord(i) local u,w=coord(b.keep)
 local cell=b.cells[tostring(i)]
 local h=cell and cell[2] or 1
 return v((x-u)*4,cell and cell[5]==1 and -.24 or (h-1)*.35,(y-w)*4)
end
local function ground(p,b,i,cell,lite,slot)
 local pos=S.point(b,i)
 local n=cell[3]+1 local key=(i*73+math.floor(i/64)*5)%17
 local stale=cell[4]>0 local wet=cell[5]==1
 local piece=put(p,wet and "Torrent" or ({"Meadow","Mesa","Fen"})[n],pos,1,(key%4)*math.pi*.5)
 if stale then
  for _,part in piece:GetChildren() do
   if part:IsA("BasePart") then part.Color=Color3.fromRGB(139,151,168) end
  end
  return
 end
 if wet then
  if cell[1]==2 then put(p,"Starbridge",pos+v(0,.29,0),1,b.rot%2*math.pi*.5)
  elseif cell[1]==3 then box(p,pos+v(0,.31,0),2.8,.38,.38,"C46A45")
  end
  for j=1,4 do
   local x=1.56*math.cos(i+j)
   local f=box(p,pos+v(x,.115,j*.77-1.98),.44+.29*math.sin(j+i),.021,.052,"BAE5DE")
   f.CFrame*=ang(0,.15*math.sin(i+j),0) f.Name="Ripple"
  end
  return
 end
 if T.address(b,i) or i==b.flag then return end
 if not lite and (key%3~=0 or slot) then put(p,n==2 and "Goldgrass" or "Rushes",pos+v(0,.032,0),.95,key%4*math.pi*.5) end
 if slot or (b.cuts and b.cuts[tostring(i)]) then return end
 if cell[1]==1 then put(p,"Alpine",pos,.71+.26*key/16,key*.124)
 elseif key%3==1 or key%4==0 then
  put(p,"Forestbank",pos+v(-.63,.05,-.59),.55+.19*key/16,key)
 end
end
function S.render(self,s,opts,tag)
 local b=s.battle
 local root=self.land
 if not root or self.mapID~=(b.keep*4096+b.flag)*4+b.theme or self.lite~=opts.simple then
  if root then self.retire=root end
  root=Instance.new("Model") root.Name="Crystal watershed"
  self.land=root self.mapID=(b.keep*4096+b.flag)*4+b.theme self.lite=opts.simple self.cache={}
  local rear=(b.keep-b.flag)/2
  for j=1,32 do
   local a=j*math.pi/16
   local side=rear==1 and math.sin(a) or rear==-1 and -math.sin(a) or math.cos(a)*rear/64
   local radius=17.25+math.clamp(side*12,0,5.25)
   local p=v(math.sin(a)*radius,-4.42+.5*math.sin(j*1.88),math.cos(a)*radius)
   if j%2==0 or not opts.simple then
    local mist=put(root,"Mist",p,1.24+.31*math.sin(j*4),a)
    if not opts.simple and j%4==0 then
     local vapor=Instance.new("ParticleEmitter")
     vapor.Name="Veil" vapor.Texture="rbxasset://textures/particles/smoke_main.dds"
     vapor.Rate=1.35 vapor.Lifetime=NumberRange.new(3.2,4.8) vapor.Speed=NumberRange.new(.08,.24)
     vapor.Color=ColorSequence.new(Color3.fromRGB(197,226,247),Color3.fromRGB(242,249,255))
     vapor.Rotation=NumberRange.new(0,360) vapor.RotSpeed=NumberRange.new(-7,7)
     vapor.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.42,.69),NumberSequenceKeypoint.new(1,1)})
     vapor.Size=NumberSequence.new(4.2,7.4) vapor.LightInfluence=.23
     vapor.Parent=mist:FindFirstChildWhichIsA("BasePart",true)
    end
   end
   if side<.36 and (j>=11 and j<=22 or j==6 or j==26) and (j%2==0 or not opts.simple) then
    put(root,"Alpine",p+v(0,2.99,0),1.22+.43*math.sin(j*1.22),a)
   end
  end
 end
 -- Keep the previous view on screen until all geometry has been prepared.
 local live={}
 local lots=T.lots(b)
 for k,cell in b.cells do
  local i=tonumber(k)
  local token=(T.address(b,i) and 32768 or 0)+(b.cuts and b.cuts[k] and 8192 or 0)+cell[1]+cell[2]*64+cell[3]*256+cell[5]*1024+(cell[4]>0 and 10 or 0)
  for _,o in {1,-1,64,-64} do token=token*2+(b.cells[tostring(i+o)] and 1 or 0) end
  local old=self.cache[i]
  local x,y=coord(i)
  local group=math.floor(x/8)+math.floor(y/8)*8
  local chunk=root:FindFirstChild("Sector"..group)
  if not chunk then chunk=Instance.new("Model") chunk.Name="Sector"..group chunk.Parent=root end
  live[i]=true
  if not old or old.token~=token then
   if old then old.model:Destroy() end
   local model=Instance.new("Model") model.Name=k
   ground(model,b,i,cell,opts.simple,table.find(lots,i))
   model.Parent=chunk self.cache[i]={model=model,token=token}
  end
 end
 for i,r in self.cache do if not live[i] then r.model:Destroy() self.cache[i]=nil end end
 if self.lastStill~=self.motionOff or self.veilRoot~=root then
  self.lastStill=self.motionOff self.veilRoot=root
  for _,o in root:GetChildren() do
   local fog=o:FindFirstChild("Veil",true)
   if fog then fog.Enabled=not self.motionOff if self.motionOff then fog:Clear() end end
  end
 end
 if root.Parent~=self.scene then root.Parent=self.scene end
 if self.retire then self.retire:Destroy() self.retire=nil end
 self.breeze={}
 if not opts.simple then
  for _,m in root:GetChildren() do
   if m.Name=="Mist" then self.breeze[m]=m:GetAttribute("Origin") or m:GetPivot() m:SetAttribute("Origin",self.breeze[m]) end
  end
  for _,data in self.cache do
   for _,o in data.model:GetChildren() do
    if o.Name=="Ripple" then self.breeze[o]=o:GetAttribute("Origin") or o.CFrame o:SetAttribute("Origin",self.breeze[o]) end
   end
  end
 end
 local fx=self.fx
 if s.era>1 and not opts.simple and not self.motionOff then
  for j=1,28 do
   local tint=({"FFFFFF","FFB665","BDD9E3","E4EFF5","7EF1E8"})[s.era]
   local g=box(fx,v(math.cos(j*43)*14,1,math.sin(j*57)*13),.055,s.era==3 and .39 or .068,.062,tint)
   g.Name="Weather"..s.era g.CastShadow=false g.Material=Enum.Material.Neon
   g.Transparency=.28 self.breeze[g]=g.CFrame
  end
 end
 local chosen=b.army[opts.actor or 0]
 local moves=chosen and T.moves(b,chosen.i) or {}
 local function point(i) return S.point(b,i) end
 local flag=point(b.flag)
 self:structure(b,0,s.era==1 and "Aureole" or "Haven"..(s.era or 1),point(b.keep)+v(0,.15,0),1.17+.1*(s.hall-1))
 local B=require(rs.VillageBook)
 for j,name in T.facilities do
  local id=T.site(b,j)
  if not id then continue end
  local key=j>=9 and T.tools[j] or ({[4]="Market",[6]="TerraceFarm",[7]="Palisade",[8]="Palisade"})[j] or B.works[j]..B.tier(s,j)
  self:structure(b,j,key,point(id)+v(0,.13,0),j>=7 and .98 or j==1 and .9 or .74,opts.focus==id)
  if (j==7 or j==8) and b.rot%2==0 then
   local wall=fx["Works"..j]
   wall:PivotTo(wall:GetPivot()*ang(0,math.pi*.5,0))
  end
  if j==3 and not b.field and T.status(b,3)>0 then put(fx,"Forestbank",point(id)+v(.08,.15,-1.29),.57) end
  if not chosen then
   tag(T.at(b,id) and "Site"..j or id,point(id)+v(0,1.77,.28),name,nil,1.43,nil,j)
  end
 end
 for slot,id in lots do
  if slot==13 then continue end
  local kind,_,lot=T.land(s,id)
  local pos=point(id)+v(0,.1,0)
  if kind=="Building" then self:lot(lot,pos) if not chosen then tag(id,pos+v(0,1.65,0),B.plan[lot.kind][2],"owned",1.32) end
  elseif kind=="Work" then self:lot({slot=slot,frame=true},pos)
  elseif opts.kind and slot==opts.slot then self:lot({slot=slot,kind=opts.kind,rot=opts.rot,preview=true},pos)
  elseif kind=="Herd" then
   put(fx,"Forestbank",pos+v(-.88,0,-.82),.46)
   put(fx,"Yak",pos+v(.34,0,.43),.91,.3):SetAttribute("Wildlife",id)
  elseif kind=="Timber" then put(fx,"Forestbank",pos,.82,id):SetAttribute("Deposit",id)
  elseif kind=="Vein" then
   local vein=put(fx,"Lode",pos,.85)
   for _,piece in vein:GetDescendants() do if piece:IsA("BasePart") and piece.Color.B>piece.Color.R then piece.Color=Color3.fromHex("FFB82E") end end
   vein:SetAttribute("Deposit",id)
  elseif kind=="Crystal" then put(fx,"Lode",pos,.92):SetAttribute("Deposit",id)
  elseif kind=="Rock" then put(fx,"Alpine",pos,.77,id):SetAttribute("Deposit",id) end
  if opts.kind then
   local valid=not B.checkPlan(s,opts.kind,slot,opts.rot or 0)
   tag(id,pos+v(0,.77,0),tostring(slot),slot==opts.slot and "gold" or valid and "friend" or "iris",1.7)
  end
 end
 if not chosen then
  for k,cell in b.cells do
   local i=tonumber(k)
   if cell[4]==0 and not self.targets[i] then
    self.targets[i]={point=point(i)+v(0,.48,0),rad=1.77,raw=true}
   end
  end
 end
 if opts.focus and b.cells[tostring(opts.focus)] then
  local pos=point(opts.focus)
  for _,d in {-1,1} do
   box(fx,pos+v(1.91*d,.21,0),.105,.12,3.89,"FFD675")
   box(fx,pos+v(0,.21,1.91*d),3.89,.12,.105,"FFD675")
  end
 end
 if b.standard then
  local banner=box(fx,flag+v(-.54,1.4,0),.08,2.63,.08,"BA9956")
  local f=box(fx,flag+v(.04,2.27,0),1.05,.65,.074,({"FFD076","7AF2DF","DBABFF"})[s.crest or 1])
  f.Name="Pennant" self.breeze[f]=f.CFrame
 end
 if not b.standard then
  put(fx,"Waylight",flag,.76)
  tag(b.flag,flag+v(0,2.17,0),s.beaconPaid and "Beacon" or "+4 gold")
 end
 if not chosen then
  tag(b.keep,point(b.keep)+v(0,3.83,0),b.shield and "Shielded" or "Palace",nil,1.9,nil,0)
 end
 if b.sites[2] and (opts.route or s.tasks.wood) then
  local start=point(b.keep)
  local goal=point(b.sites[2])
  for j=1,7 do
   local p=start:Lerp(goal,.18+j*.08)+v(0,.152,0)
   for _,d in {-1,1} do
    local a=box(fx,p+v(0,0,.197*d),.429,.09,.116,"FFDB59")
    a.CFrame*=ang(0,d*(goal.X-start.X)*.077,0)
   end
  end
 end
 if b.field then
  for key,w in b.field.crew do
   local j=tonumber(key)
   local p=point(w.i)
   local model=put(fx,"Mira",p+v(.96,.45,1.15),.485)
   model.Name="Crew"..key model:SetAttribute("WorkerId",j)
   shadow(fx,p+v(.85,.23,.9),1.17,"FFCC69")
   if not chosen and not T.at(b,w.i) then
    tag(w.i,p+v(.72,2,.94),T.jobs[j][3],T.available(b,j) and "friend" or "lost",1.7)
   end
  end
  for k,w in b.field.walls do
   local along=math.abs(w.a-w.b)==1
   local mid=(point(w.a)+point(w.b))*.5
   local wall=put(fx,"Palisade",mid+v(0,.08,0),1,0)
   wall.Name="Edge"..k wall:SetAttribute("HP",w.hp) wall:SetAttribute("Level",w.level)
   local sz=wall:GetExtentsSize()
   local turn=(sz.X>sz.Z)==along
   wall:ScaleTo(3.94/math.max(sz.X,sz.Z))
   wall:PivotTo(wall:GetPivot()*ang(0,turn and math.pi*.5 or 0,0))
   local y=wall:GetExtentsSize().Y
   for n=2,w.level do
    box(wall,mid+v(0,y+(n-2)*.24,0),along and .62 or 3.93,.24,along and 3.93 or .62,n==2 and "40799D" or "FFD36F")
   end
  end
  if opts.worker then
   for _,i in T.steps(s,opts.worker) do
    local p=point(i)
    shadow(fx,p+v(0,.44,0),1.17,"184255")
    shadow(fx,p+v(0,.49,0),.81,"95FFDC")
    local raw=T.land(s,i)==T.jobs[opts.worker][2]
    tag(i,p+v(0,raw and 1.55 or .52,0),raw and "Work" or "",raw and "gold" or "move",1.69)
   end
  elseif opts.pads then
   for i,id in opts.pads do
    local p=point(id)
    shadow(fx,p+v(0,.45,0),1.26,opts.pad==id and "FFBD49" or "92FFDB")
    if opts.pad==id then put(fx,T.tools[opts.plan],p+v(0,.46,0),.64) end
    tag(id,p+v(0,opts.pad==id and 1.83 or .55,0),opts.pad==id and "Build" or "",opts.pad==id and "gold" or "move",1.68)
   end
  end
  if opts.cue and self.targets[opts.cue] and self.targets[opts.cue].raw then
   tag(opts.cue,point(opts.cue)+v(0,1.75,0),T.land(s,opts.cue) or "Forest","gold",1.72)
  end
 elseif s.worker~="" and b.sites[2] then
  local porter=put(fx,"Mira",point(b.keep):Lerp(point(b.sites[2]),s.tasks.wood and .766 or .37)+v(0,.08,.48),.66)
  porter.Name="Builder"
 end
 for _,i in moves do
  local p=point(i)
  shadow(fx,p+v(0,.47,0),1.17,"193866") shadow(fx,p+v(0,.514,0),.79,"68CFFF")
  tag(i,p+v(0,.52,0),i==b.flag and not b.standard and (s.beaconPaid and "Secure" or "Beacon +4") or "",i==b.flag and not b.standard and "friend" or "move",1.69)
 end
 for n,u in b.army do
  if u.hp<=0 then continue end
  local p=point(u.i) local own=u.k==1
  local hit=not own and chosen and T.canHit(b,chosen,u.i)
  if hit then
   shadow(fx,p+v(0,.17,0),3.55,"218DFF")
  end
  local band=own and (u.used and "93ABA9" or ({"FFD076","7AF2DF","DBABFF"})[s.crest or 1]) or T.colors[u.k]
  shadow(fx,p+v(0,.214,0),2.67,band) shadow(fx,p+v(0,.255,0),2.34,"244365")
  local kind=own and (T.models[table.find(T.allies,u.unit)] or "SunwardGuard") or n==2 and T.bosses[s.era or 1] or u.unit
  local unit=put(fx,kind,p+v(0,.39,0),u.used and .85 or own and .97 or 1.04,own and .18 or -.36,u.k)
  unit:SetAttribute("ArmyIndex",n)
  if own and n==1 then
   box(unit,p+v(-.73,1.54,.1),.068,2.72,.07,"B9824F")
   box(unit,p+v(-1.06,2.62,.1),.68,.48,.069,band)
  end
  local tier=table.find(T.allies,u.unit)
  local maximum=u.maxHp or (own and (tier and (T.health[tier]+(s.tech.Mail and 3 or 0)) or 12) or n==2 and 4+(s.era or 1) or 6)
  tag(u.i,p+v(0,3.32,0),(own and u.unit or u.rank or T.names[u.k]).." · "..u.hp.." HP"..(T.support(b,u) and " · +3" or u.used and " · Acted" or ""),hit and "red" or own and "friend" or u.k==2 and "iris" or "rose",1.72,maximum)
 end
end
function S.drift(board,t)
 for o,base in board.breeze or {} do
  if not o.Parent then continue end
  local x=base.Position.X
  if o.Name:sub(1,7)=="Weather" then
   local rising=o.Name=="Weather2" or o.Name=="Weather5"
   local rate=o.Name=="Weather3" and 8.7 or 1.44
   local y=(x*2+t*rate)%6
   o.CFrame=base+v(math.sin(x+t)*.92,rising and y or 6-y,math.cos(x+t))
   o.Transparency=.95-.67*math.sin(y*math.pi/6)
  elseif o.Name=="Ripple" then o.CFrame=base+v(.24*math.sin(t*1.75+x),0,.24*math.cos(t*1.31+x))
  elseif o.Name=="Pennant" then o.CFrame=base*ang(0,.22*math.sin(t*3),.07*math.sin(t*2))
  else o:PivotTo(base+v(.22*math.cos(t*.41+x),.21*math.sin(t*.53+x),0)) end
 end
end
return S
