-- Aster design tokens and live overlays. Components never hold game state.
local M={}
M.design=game:GetService("HttpService"):JSONDecode([==[{"name":"Crown Passage","palette":{"ink":"14222C","card":"223741","tile":"344C53","gold":"FFD487","mint":"95E6CF","paper":"FFF2D6","line":"B99259","faint":"CBD6C9"},"waypoints":[[0.126,0.61],[0.311,0.392],[0.5,0.61],[0.689,0.392],[0.874,0.61]],"names":["Fir Gate","Ember Steps","Reed Mirror","Glacier Run","Crownfall"],"bosses":["Watch captain","Firebrand","Marsh archer","Iron ram","Storm lord"],"trim":["FFD076","7AF2DF","DBABFF"],"standards":["Sun gold","Seaglass","Orchid"],"panels":[["Eras","THE SKY ROUTE","Secure five keeps"],["Crests","HOUSE STANDARDS","Choose your colours"],["Record","THE CAMPAIGN","Saffron"]],"instruments":{"bezel":"E3BD7C","shade":"644934","glass":"162731","key":"F6BF65","gauges":["TURN","GOLD","WOOD","STONE","DIAMONDS","MYTHOS","FOOD"],"ready":["FFCF55","E9A36B","BCCFE3","56EBED","BD246E","E17456"]}}]==])
local Audio=require(script.Parent.CloudAudio)
local V=require(script.Parent.Highlands)
local B=require(script.Parent.VillageBook)
local hex,off=Color3.fromHex,UDim2.fromOffset
local gold,sky,pale,mid,ink="FFD477","87EFFF","FFF6DC","193651","102137"
 function M.wheel(host,w,h,items,ui,plate,make,title,gradient,button,bounds,medallion,self)
  local s=ui.s
  local branches={
   {"Hunting","Riding","Drill","Wind","Mail","Ballista"},
   {"Geology","Lore","Bond","Resonance","Engineering","Bulwark"},
   {"Mining","Metallurgy","Power","Kiln","Air","Masonry"},
   {"Prospect","Trade","Banking","Vault","Charters","Dispatch"},
   {"Forestry","Tools","Mechanization","Coppice","Granary","Automatic"},
  }
  local symbols={
   {"Yak","Rider","SunwardGuard","Falconer","Warden","Longbow"},
   {"Lode","Waylight","Seraph","Opal","Barracks","Palisade"},
   {"Alpine","Foundry","Arc1","Bore1","Pikeman","Outpost"},
   {"Aurum1","Market","Granary","Aurum2","Haven1","Aurum3"},
   {"Forestbank","Timber1","Timber3","Lodge","TerraceFarm","Timber2"},
  }
  local D=math.clamp(math.min(w-42,h-72),634,820)
  local scale=math.clamp(math.min(w/(D+48),(h-44)/(D+36)),.745,1)
  local r=D/2
  local pane=make(host,"ScrollingFrame","Sky","091C32")
  pane.BackgroundTransparency=.21 pane.ScrollBarThickness=5 pane.Active=true
  bounds(pane,0,44,w,h-44)
  local W,H=math.max(w,(D+48)*scale),math.max(h-44,(D+36)*scale)
  pane.CanvasSize=off(W,H)
  local circle=plate(pane,"TechWheel",(W-D*scale)*.5,(H-D*scale)*.5,D,D,"10334B",999,"D6AA6B")
  local fit=Instance.new("UIScale",circle) fit.Scale=scale
  circle.BackgroundTransparency=.085
  gradient(circle,"82DDD9","554F87")
  for _,f in {.98,.89,.61,.31,.16} do
   local ring=plate(circle,"Ring",r*(1-f),r*(1-f),D*f,D*f,nil,999,"58B9C7")
   ring.Edge.Transparency=.53
  end
  local nodes,actions={},{}
  for _,it in items do actions[it.id]=it end
  for i,group in branches do
   for k,key in group do
    local radius=k==1 and .155 or k<=3 and .305 or .45
    local a=math.rad((i-1)*72-90+({0,-18,18,-24,0,24})[k])
    local x,y=r+math.cos(a)*D*radius,r+math.sin(a)*D*radius
    nodes[key]={x,y,symbols[i][k]}
   end
  end
  for key,v in nodes do
   local req=B.tech[key][4] local root=nodes[req] or {r,r}
   local dx,dy=v[1]-root[1],v[2]-root[2]
   local d=math.sqrt(dx*dx+dy*dy)
   local active=ui.studyFocus==key
   local rod=plate(circle,"Path",(v[1]+root[1]-d)/2,(v[2]+root[2])/2,d,active and 4 or 2,active and gold or s.tech[req] and "76F8CE" or "508295")
   rod.Rotation=math.deg(math.atan2(dy,dx))
  end
  local center=plate(circle,"Seal",r-32,r-32,64,64,"126955",32,gold)
  title(center,s.gold.." G",0,0,64,64,16)
  local fx,fy=W/2,H/2
  for key,v in nodes do
   local it=actions["Study_"..key] local def=B.tech[key]
   local selected=key==ui.studyFocus
   local locked=def[4]~="" and not s.tech[def[4]]
   local x,y=v[1],v[2]
   local c=s.tech[key] and "80FFD8" or selected and gold or locked and "859AB5" or sky
   local o=button(circle,it.id,"",function() ui.studyFocus=key it.fn() end,"132438")
   if ui.step and it.id==ui.step.id then self:aim(o) end
   bounds(o,x-46,y-36,92,72)
   o.BackgroundTransparency=1 o.Edge.Enabled=false
   medallion(o,v[3],46,21,41,c,false)
   o.Medal.Edge.Thickness=selected and 4 or 2
   local cap=plate(o,"Caption",0,42,92,30,selected and "815220" or "122539",6,c)
   local label=title(cap,({Mechanization="Machinery",Resonance="Resonance",Automatic="Auto mill"})[key] or it.t,0,0,92,15,12,pale)
   label.TextWrapped=false
   local price=it.price or def[3].gold and def[3].gold.." G"..(def[3].diamonds and " + diamond" or "") or "Diamonds + ruby"
   title(cap,s.tech[key] and "Known" or s.study==key and "Studying" or locked and "Locked" or price,0,14,92,15,11,c)
   if selected then fx,fy=(W-D*scale)/2+x*scale,(H-D*scale)/2+y*scale end
  end
  pane.ScrollingEnabled=not ui.step
  pane.CanvasPosition=Vector2.new(math.clamp(fx-w/2,0,W-w),math.clamp(fy-(h-44)/2,0,H-h+44))
  local strip=plate(host,"Ribbon",0,0,w,43,ink,5,"528999")
  local back=button(strip,ui.match and "Back" or "Close","‹ Back",function() ui:back() end,mid)
  bounds(back,5,3,78,36)
  local line=ui.studyFocus and B.tech[ui.studyFocus]
  local prompt=ui.message or ui.step and ("Mira · "..(ui.correction or ui.step.msg))
  local ribbon=title(strip,prompt or line and "RESEARCH   /   "..line[2] or "RESEARCH   /   30 studies",84,0,w-88,43,w<470 and 13 or 17,gold)
  if prompt then
   ribbon.TextWrapped=true ribbon.TextScaled=true
   local constraint=Instance.new("UITextSizeConstraint",ribbon) constraint.MaxTextSize=15
  end
 end
function M.bind(gui,make,text,button,outline,bounds,gradient,ui)
 local self={}
 local layer=make(gui,"Frame","Observatory") layer.Visible=false
 local arrow=make(gui,"Frame","MiraPointer") arrow.ZIndex=12 arrow.Active=false
 local function edge(p,color,width)
  outline(p,color) p.Edge.Thickness=width or 1
 end
 for i,col in {"FFF7CB","102137","FFD447"} do
  local d=({4,3,0})[i]
  for j=0,12 do
   local seg=make(arrow,"Frame","Wing",col)
   seg.ZIndex=i
   bounds(seg,j*2-d,math.abs(j-6)*.12+j*1.12-d,3+2*d,29-2*j*1.12+2*d)
   if i==3 and j<4 then
    local cut=make(arrow,"Frame","Notch","102137")
    cut.ZIndex=4 bounds(cut,j*2,8+j*1.6,2,14-j*3.2)
   end
  end
 end
 arrow.Size=off(28,30) arrow.Visible=false
 local scale=make(arrow,"UIScale","Device")
 local gs=game:GetService("GuiService")
 local input=game:GetService("UserInputService")
 local key,elapsed,idle=nil,0,0
 function self:remind() elapsed=0 idle=0 self.reminded=false end
 function self:aim(o)
  self.owner=o
  local name=o and (o.Name..ui.page..ui.s.revision)
  if key~=name then key=name elapsed=0 idle=0 self.reminded=false end
  arrow.Visible=false
 end
 function self:tick(dt,blocked)
  local o=self.owner
  if blocked or ui.busy or not o or not o.Parent or not o.Visible or ui.pref.paused or ui.pref.skip or (layer.Visible and ui.page~="Research") then arrow.Visible=false return end
  local p=o.AbsolutePosition-gui.AbsolutePosition
  local size=o.AbsoluteSize
  if o.Parent:IsA("ScrollingFrame") and (p.Y<o.Parent.AbsolutePosition.Y-gui.AbsolutePosition.Y-1 or p.Y+size.Y>o.Parent.AbsolutePosition.Y-gui.AbsolutePosition.Y+o.Parent.AbsoluteSize.Y+1) then arrow.Visible=false return end
  elapsed+=dt idle+=dt
  local amp=not ui.pref.still and elapsed<1.8 and 2*(1-math.cos(elapsed*math.pi/.45)) or 0
  local z=input.PreferredInput==Enum.PreferredInput.Gamepad and 1.3 or input.TouchEnabled and 1.13 or 1
  scale.Scale=z
  local left=p.X>=52
  local right=not left and p.Y<52
  arrow.Rotation=left and 0 or right and 180 or 90
  local x=left and (p.X-10-31*z+amp) or (p.X+size.X*.5-14*z)
  local y=left and (p.Y+size.Y*.5-15*z) or (p.Y-11-30*z+amp)
  if right then x=p.X+size.X+8-amp y=p.Y+size.Y*.5-15*z end
  x=math.clamp(x,1,math.max(1,gui.AbsoluteSize.X-30*z))
  y=math.clamp(y,1,math.max(1,gui.AbsoluteSize.Y-32*z))
  arrow.Position=off(x,y) arrow.Visible=true
  if idle>=9 and o:FindFirstChild("Edge") then o.Edge.Thickness=2 end
  if idle>=9 and not self.reminded and ui.step then
   elapsed=0 Audio.cue("Reveal",.28)
   self.reminded=true if ui.step then gui.Receipt.Text="Mira · "..(ui.correction or ui.step.msg) end
  end
 end
 local function plate(parent,id,x,y,w,h,c,r,border)
  local p=make(parent,"Frame",id,c,r) bounds(p,x,y,w,h)
  if border then edge(p,border,1.5) end return p
 end
 local function title(parent,str,x,y,w,h,size,color)
  local t=text(parent,"Text",str,size,color or pale)
  bounds(t,x,y,w,h) return t
 end
 local function starfield()
  local skybox=gui.Sky
  local rand=Random.new(335)
  for i=1,126 do
   local n=i%11==0 and 4 or i%5==0 and 2 or 1
   local a=make(skybox,"Frame","Star",i%7==0 and "C1A3FD" or "A5D6FA")
   a.Size=off(n,n) a.Rotation=45 a.Position=UDim2.fromScale(rand:NextNumber(),rand:NextNumber())
   a.BackgroundTransparency=rand:NextNumber(.07,.62)
  end
  for i=1,4 do
   local a=make(skybox,"Frame","Orbit",nil,1000)
   a.Size=UDim2.fromScale(.49,.19) a.Rotation=i%2==0 and 34 or -27
   a.Position=UDim2.fromScale(i<=2 and -.2 or .72,i%2==0 and .22 or .68)
   edge(a,i%2==0 and "9B66CC" or "69DCE8") a.Edge.Transparency=.67
  end
 end
 starfield()
 local function medallion(host,key,x,y,d,tint,hidden)
  local rim=plate(host,"Medal",x-d/2,y-d/2,d,d,"12253D",999,tint)
  gradient(rim,"E4FFFF","5F749E")
  local a=make(rim,"ViewportFrame","Miniature") a.Size=UDim2.fromScale(1,1)
  local cam=Instance.new("Camera",a) cam.FieldOfView=33 a.CurrentCamera=cam
  a.Ambient=hex("B7C6DD") a.LightColor=hex("FFF8DE") a.LightDirection=Vector3.new(-.54,-.88,-.51)
  local m=V.place(a,key,Vector3.zero,"FF813A",.04,"Focus")
  if hidden then
   a.Ambient=hex("14222C") a.LightColor=hex("0C1821")
   for _,o in m:GetDescendants() do if o:IsA("BasePart") then o.Color=hex("788695") o.Material=Enum.Material.Slate end end
  end
  local r,sz=m:GetBoundingBox()
  cam.CFrame=CFrame.lookAt(r.Position+Vector3.new(.48,.59,1).Unit*math.max(sz.X,sz.Y,sz.Z)*2.48,r.Position)
 end
 function self:portrait(o,key,locked)
  medallion(o,key,21,26,34,locked and "708095" or gold,locked)
 end
 local function showWheel(host,w,h,items)
  M.wheel(host,w,h,items,ui,plate,make,title,gradient,button,bounds,medallion,self)
 end
 local function cards(host,w,h,items,p)
  if h<186 or w<286 then return end
  local width=math.min(w-24,636) local height=math.min(h-16,298)
  local pane=plate(host,p,(w-width)/2,(h-height)/2,width,height,"102137",14,"D6AC70")
  title(pane,p=="Stats" and "FIRST CONTACT" or "CHOOSE AN INVESTMENT",0,7,width,33,16,gold)
  local span=p=="Stats" and (height-62)/3 or (width-38)/3
  for i=1,3 do
   local it=items[i] if not it then break end
   local is=p=="Stats" local x=is and 12 or 12+(i-1)*(span+7) local y=is and 43+(i-1)*(span+5) or 45
   local ww=is and width-24 or span local hh=is and span or height-57
   local color=({gold,"99F4AF",sky})[i]
   local o=button(pane,"Plan"..i,"",it.fn,({"493565","205346","244367"})[i])
   bounds(o,x,y,ww,hh) o.Edge.Color=hex(color) o.Edge.Thickness=1.6
   if is then
    title(o,it.t,0,0,ww*.5,hh,ww<340 and 13 or 17,color)
    title(o,it.sub,ww*.5,0,ww*.49,hh,ww<340 and 12 or 15)
   else
    local r=math.min(hh*.206,ww*.29)
    medallion(o,({"Granary","Mine","SunwardGuard"})[i],ww/2,hh*.28,2*r,color)
    gradient(o,"FFFFFF","ADBEE1")
    title(o,it.t,1,hh*.49,ww-2,hh*.21,ww<125 and 12 or 18,color)
    title(o,it.sub,3,hh*.695,ww-6,hh*.28,ww<125 and 11 or 14)
   end
  end
 end
 local function campaign(host,w,h,items,p)
  local s=ui.s
  local K=M.design
  local colors=K.palette
  local cw=math.min(w-20,920) local ch=math.min(h-16,cw*.62,520)
  if cw<330 or ch<200 then
   if h>92 and w>100 then medallion(host,"Haven"..s.era,w*.5,h*.5,math.min(h-20,145),gold) end
   return
  end
  local panel=plate(host,"Campaign",(w-cw)*.5,(h-ch)*.5,cw,ch,colors.ink,18,colors.line)
  gradient(panel,"FFFFFF","8092C6")
  local compact=cw<625
  local caption=({Eras="THE SKY ROUTE",Crests="HOUSE STANDARDS",Record="THE CAMPAIGN"})[p]
  local sub=p=="Eras" and s.crowns.." of 5 islands secured" or p=="Crests" and K.standards[s.crest or 1] or s.village.."   /   "..(s.ascents or 0).." ascents"
  title(panel,caption,0,ch*.05,cw,ch*.09,compact and 16 or 24,gold)
  title(panel,sub,0,ch*.145,cw,ch*.065,compact and 11 or 15,sky)
  local function path(a,b)
   local x,y=(a[1]+b[1])*cw*.5,(a[2]+b[2])*ch*.5
   local dx,dy=(b[1]-a[1])*cw,(b[2]-a[2])*ch
   local d=math.sqrt(dx*dx+dy*dy)
   local rod=plate(panel,"Route",x-d/2,y,d,2,colors.line) rod.Rotation=math.deg(math.atan2(dy,dx))
  end
  if p=="Eras" then
   for i=2,5 do path(K.waypoints[i-1],K.waypoints[i]) end
   for i,a in K.waypoints do
    local x,y=a[1]*cw,a[2]*ch
    local d=math.min(cw*.148,ch*.29)
    local col=i==s.era and gold or i<=s.crowns and sky or colors.faint
    medallion(panel,"Haven"..i,x,y,d,col)
    local o=button(panel,"Route"..i,"",items[i].fn)
    o.BackgroundTransparency=1 o.Edge.Transparency=1
    bounds(o,x-d/2,y-d/2,d,d)
    title(panel,K.names[i],x-cw*.09,y+d*.52,cw*.18,ch*.075,compact and 10 or 15,col)
   end
   title(panel,K.bosses[s.era].."   /   "..K.names[s.era],0,ch*.87,cw,ch*.08,compact and 11 or 16,gold)
  elseif p=="Crests" then
   for i,name in K.standards do
    local x=cw*(i-.5)/3
    local d=math.min(cw*.23,ch*.43)
    medallion(panel,({"SunwardGuard","Longbow","Seraph"})[i],x,ch*.49,d,K.trim[i])
    local o=button(panel,"Banner"..i,name,items[i].fn)
    bounds(o,x-cw*.14,ch*.73,cw*.28,48)
    o.Edge.Color=hex(K.trim[i]) o.TextSize=compact and 11 or 16
   end
  else
   local d=math.min(cw*.23,ch*.4)
   medallion(panel,"Haven"..s.era,cw*.32,ch*.52,d,K.trim[s.crest or 1])
   medallion(panel,require(script.Parent.Reach).bosses[s.era],cw*.68,ch*.52,d,gold)
   title(panel,K.names[s.era].."    /    "..K.bosses[s.era],0,ch*.753,cw,ch*.093,compact and 13 or 20,gold)
   title(panel,(s.battle.result~="" and s.battle.result or "In progress").."    ·    "..s.battle.hp.." HP    ·    Week "..(s.week or "—"),0,ch*.858,cw,ch*.065,compact and 11 or 14,sky)
  end
 end
 local function cabinet(host,w,h,items)
  if w<250 or h<170 then return end
  local found,seen=B.discoveries(ui.s)
  local ww=math.min(w-14,735) local hh=math.min(h-12,476)
  local panel=plate(host,"Codex",(w-ww)/2,(h-hh)/2,ww,hh,"152832",10,"C5A465")
  gradient(panel,"FFFFFF","91AFBD")
  local narrow=ww<460
  title(panel,"SKY CODEX    /    "..found.." of 16",0,3,ww,26,15,gold)
  for i=1,16 do
   plate(panel,"Index",12+(i-1)*(ww-24)/16,31,(ww-24)/16-2,4,seen[i] and gold or "52656D")
  end
  local R=require(script.Parent.Reach)
  local keys={"Granary","Foundry","Arc2","Skyglass","Lode","Starbridge"}
  local names={"Islands","Rivals","Works","Relics"}
  local line=(hh-45)/4
  for row=1,4 do
   local first=({1,6,11,15})[row]
   local cols=({5,5,4,2})[row]
   local y=39+(row-1)*line
   local lw=narrow and 52 or 90
   local pitch=(ww-lw-9)/5
   title(panel,names[row],0,y,lw,line,narrow and 11 or 14,"FFE3A5")
   for j=1,cols do
    local i=first+j-1 local x=lw+pitch*(j-.5)
    local key=row==1 and "Haven"..i or row==2 and R.bosses[j] or keys[i-10]
    local d=math.min(line-4,pitch-4,80)
    if d>=29 and not ui.pref.simple then medallion(panel,key,x,y+line/2,d,seen[i] and gold or "71818B",not seen[i]) end
    local bt=button(panel,"Find"..i,seen[i] and (d>=29 and not ui.pref.simple and "" or tostring(i)) or "?",items[i].fn)
    bounds(bt,x-pitch/2+1,y+1,pitch-2,line-2)
    bt.BackgroundTransparency=.99 bt.Edge.Transparency=1
   end
  end
 end
 function self:overlay(view,items)
  local p=ui.page
  layer:ClearAllChildren()
  layer.Position=view.Position layer.Size=view.Size
  local travel=p=="Eras" or p=="Crests" or p=="Record"
  layer.Visible=travel or p=="Codex" or p=="Research" or p=="Stats" or p=="Invest" or p=="Overview"
  layer.Active=layer.Visible
  if not layer.Visible then return end
  local w,h=view.AbsoluteSize.X,view.AbsoluteSize.Y
  if p=="Codex" then cabinet(layer,w,h,items) elseif travel then campaign(layer,w,h,items,p)
  elseif p=="Research" then showWheel(layer,w,h,items)
  elseif p=="Overview" then
   local b=ui.s.battle
   local z=math.min(w-10,h-10)/64
   local region=button(layer,"Chart","",function() end,"152B47")
   bounds(region,(w-z*64)/2,(h-z*64)/2,z*64,z*64) edge(region,sky)
   for j=1,7 do
    plate(region,"Lat",0,j*z*8,z*64,1,"22415F")
    plate(region,"Long",j*z*8,0,1,z*64,"22415F")
   end
   for k,c in b.cells do
    local i=tonumber(k)
    local col=i==b.keep and gold or c[4]>0 and "61748A" or c[1]==2 and pale or c[5]==1 and sky or c[1]==1 and "B59BFF" or ({"72B867","DC8940","43AB8A"})[c[3]+1]
    plate(region,k,(i-1)%64*z,math.floor((i-1)/64)*z,z,z,col)
   end
   region.Activated:Connect(function(inputObject)
    if not inputObject or not b.keep then return end
    local pos=Vector2.new(inputObject.Position.X,inputObject.Position.Y)-region.AbsolutePosition
    local i=1+math.floor(pos.X/z)+64*math.floor(pos.Y/z)
    if b.cells[tostring(i)] then ui:focusCell(i) end
   end)
  else cards(layer,w,h,items,p) end
 end
 return self
end
return M
