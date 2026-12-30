-- View only. Every ground tile comes from the server's permitted footprint.
local rs=script.Parent
local V=require(rs.Highlands)
local T=require(rs.Reach)
local S={}
local v,cf,ang=Vector3.new,CFrame.new,CFrame.Angles
local function box(p,pos,w,h,d,col)
 return V.box(p,pos,v(w,h,d),col)
end
local function put(p,key,pos,size,angle,k)
 local m=V.place(p,key,pos,T.colors[k or 1],angle or 0,"Focus")
 m:ScaleTo(size)
 return m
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
local tones={{"7EBD50","8DCA60","ABD551"},{"D58A55","EBAC5F","E4A666"},{"49AF8C","79C899","68C795"}}
local dark={"338758","995641","238177"}
local function ground(p,b,i,cell,lite)
 local pos=S.point(b,i)
 local n=cell[3]+1 local key=(i*73+math.floor(i/64)*5)%17
 local stale=cell[4]>0
 local wet=cell[5]==1
 local col=stale and "667C96" or wet and "29BCD8" or tones[n][key%3+1]
 -- stepped rim floats above the cloud shelf
 box(p,pos-v(0,1.43,0),3.984,2.31,3.984,stale and "344660" or wet and "1389BD" or dark[n])
 box(p,pos-v(0,.168,0),3.968,.33,3.968,col)
 if stale then return end
 if not lite and not wet then
  for _,delta in {1,64} do
   local nextCell=b.cells[tostring(i+delta)]
   if nextCell and nextCell[5]==1 or b.cells[tostring(i-delta)] and b.cells[tostring(i-delta)][5]==1 then
    local side=nextCell and nextCell[5]==1 and 1 or -1
    local pt=pos+(delta==1 and v(1.78*side,0,0) or v(0,0,1.78*side))
    box(p,pt,delta==1 and .42 or 3.98,.058,delta==1 and 3.98 or .42,"F9DC96")
   end
  end
 end
 local shore=false
 for _,off in {1,-1,64,-64} do
  if not b.cells[tostring(i+off)] then shore=true break end
 end
 if shore then
  box(p,pos-v(0,2.77,0),3.96,.59,3.961,wet and "59E2EC" or "654268")
  if not lite then
   local keel=box(p,pos-v(0,3.53,0),2.63,3.4,2.63,wet and "0BC6E6" or key%2==0 and "3E5893" or "794E95")
   keel.CFrame*=ang(.22,.62,.35)
  end
 end
 if wet then
  if cell[1]==2 then put(p,"Starbridge",pos+v(0,.22,0),1,b.rot%2*math.pi*.5)
  elseif cell[1]==3 then box(p,pos+v(0,.31,0),2.8,.38,.38,"F44565")
  else
   for j=1,3 do box(p,pos+v(math.sin(i*j),.028,j-2),.793,.053,.09,"A7FFFF").Name="Ripple" end
  end
  return
 end
 if i==b.keep then
  shadow(p,pos+v(0,.039,0),3.91)
  put(p,"Aureole",pos+v(0,.08,0),1)
 elseif i==b.sites[2] then put(p,"Crownwood",pos,.96)
 elseif i==b.sites[3] then put(p,"Ember",pos,.69)
 elseif i==b.sites[4] then put(p,"Mine",pos,.87)
 elseif cell[1]==1 then
  put(p,n==2 and "Ember" or "Opal",pos,.77,key*.124)
 elseif i~=b.flag and not lite then
  if key%3==1 or key%4==0 then
   put(p,({"Crownwood","Ember","Reeds"})[n],pos+v(-1.03,0,-1.12),.54,key)
  else
   for j=1,3 do
    local a=box(p,pos+v(math.cos(key*j)*1.4,.042,math.sin(i+j)*1.42),.244,.085,.176,j==2 and "FFE5A0" or dark[n])
    a.CFrame*=ang(.11,i*j,.3)
   end
  end
 end
end
function S.render(self,s,opts,tag)
 local b=s.battle
 local root=self.land
 if not root or self.mapID~=(b.keep*4096+b.flag)*4+b.theme or self.lite~=opts.simple then
  if root then root:Destroy() end
  root=Instance.new("Model") root.Name="Crystal watershed"
  self.land=root self.mapID=(b.keep*4096+b.flag)*4+b.theme self.lite=opts.simple self.cache={}
  for j=1,32 do
   local a=j*math.pi/16
   local p=v(math.sin(a)*17.25,-4.42+.5*math.sin(j*1.88),math.cos(a)*17.25)
   if j%2==0 or not opts.simple then put(root,"Mist",p,1.24+.31*math.sin(j*4),a) end
   if (j>=11 and j<=22 or j==6 or j==26) and (j%2==0 or not opts.simple) then
    put(root,"Opal",p+v(0,1.95,0),1.03+.462*math.sin(j*1.22),a)
   end
  end
 end
 root.Parent=self.view
 local live={}
 for k,cell in b.cells do
  local i=tonumber(k)
  local token=cell[1]+cell[2]*64+cell[3]*256+cell[5]*1024+(cell[4]>0 and 10 or 0)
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
   ground(model,b,i,cell,opts.simple)
   model.Parent=chunk self.cache[i]={model=model,token=token}
  end
 end
 for i,r in self.cache do if not live[i] then r.model:Destroy() self.cache[i]=nil end end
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
 local chosen=b.army[opts.actor or 0]
 local moves=chosen and T.moves(b,chosen.i) or {}
 local function point(i) return S.point(b,i) end
 local flag=point(b.flag)
 if not b.standard then
  put(fx,"Waylight",flag,.76)
  tag(b.flag,flag+v(0,2.17,0),s.beaconPaid and "Beacon" or "+4 gold")
 end
 if not chosen then
  tag(b.keep,point(b.keep)+v(0,.25,1.41),b.shield and "Shielded" or "Keep  "..b.hp.." HP",nil,1.9)
  if b.sites[2] and b.cells[tostring(b.sites[2])] then tag(b.sites[2],point(b.sites[2])+v(0,2.38,0),s.tasks.wood and "Wood due" or "Grove") end
  tag(b.sites[4],point(b.sites[4])+v(0,2.22,0),"Pit  "..s.pit)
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
 if s.worker~="" and b.sites[2] then
  put(fx,"Mira",point(b.keep):Lerp(point(b.sites[2]),s.tasks.wood and .766 or .37)+v(0,.08,.48),.66)
 end
 for _,i in moves do
  local p=point(i)
  shadow(fx,p+v(0,.47,0),1.17,"184255") shadow(fx,p+v(0,.514,0),.79,"95FFDC")
  tag(i,p+v(0,.52,0),i==b.flag and not b.standard and (s.beaconPaid and "Secure" or "Beacon +4") or "",i==b.flag and not b.standard and "friend" or "move",1.69)
 end
 for n,u in b.army do
  if u.hp<=0 then continue end
  local p=point(u.i) local own=u.k==1
  local hit=not own and chosen and T.distance(b,chosen.i,u.i)<=T.range(chosen)
  local band=own and (u.used and "93ABA9" or ({"FFD076","7AF2DF","DBABFF"})[s.crest or 1]) or T.colors[u.k]
  shadow(fx,p+v(0,.214,0),2.67,band) shadow(fx,p+v(0,.255,0),2.34,"244365")
  local kind=own and (u.unit=="Warrior" and "SunwardGuard" or u.unit=="Archer" and "Longbow" or u.unit) or n==2 and T.bosses[s.era or 1] or u.unit
  local unit=put(fx,kind,p+v(0,.30,0),u.used and .85 or own and .97 or 1.04,own and .18 or -.36,u.k)
  unit:SetAttribute("ArmyIndex",n)
  if own and n==1 then
   box(unit,p+v(-.73,1.54,.1),.068,2.72,.07,"B9824F")
   box(unit,p+v(-1.06,2.62,.1),.68,.48,.069,band)
  end
  tag(u.i,p+v(0,3.32,0),(own and u.unit or u.rank or T.names[u.k]).." · "..u.hp.." HP"..(u.used and " · Acted" or ""),hit and "red" or own and "friend" or u.k==2 and "iris" or "rose",1.72)
 end
end
function S.drift(board,t)
 for o,base in board.breeze or {} do
  if not o.Parent then continue end
  local x=base.Position.X
  if o.Name=="Ripple" then o.CFrame=base+v(.26*math.sin(t*1.75+x),0,0)
  else o:PivotTo(base+v(.22*math.cos(t*.41+x),.21*math.sin(t*.53+x),0)) end
 end
end
return S
