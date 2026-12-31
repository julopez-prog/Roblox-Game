local rs=game:GetService("ReplicatedStorage")
require(rs:WaitForChild("Expedition"))()
local remote=rs:WaitForChild("CloudOrders")
local R=require(rs:WaitForChild("Realm"))
local V=require(rs:WaitForChild("Highlands"))
local Audio=require(rs:WaitForChild("CloudAudio"))
local pg=game.Players.LocalPlayer:WaitForChild("PlayerGui")
local input=game:GetService("UserInputService")
local tween=game:GetService("TweenService")
game:GetService("GuiService").TouchControlsEnabled=false
pcall(function() game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false) end)
local hex,vec,off=Color3.fromHex,Vector3.new,UDim2.fromOffset
local full=UDim2.fromScale(1,1)
local T=require(rs:WaitForChild("Tokens"))
local navy,panel,card,white,muted,gold,lime,orange,blue,green=T.Surface,T.Panel,T.Tile,T.Text,T.Muted,T.Stars,"ACE45C",T.Sun,T.Blue,T.Green
local guardians,levels,origins={}, {}, {}
local forecast,preview,rendering=nil,1,false

local function obj(kind,parent,name)
 local o=Instance.new(kind) o.Name=name or kind
 if o:IsA("GuiObject") then o.BorderSizePixel=0 o.BackgroundTransparency=1 end
 o.Parent=parent return o
end
local gui=obj("ScreenGui",pg,"CloudHUD")
gui:SetAttribute("Build","Cloudmarch R4")
gui.ResetOnSpawn=false gui.DisplayOrder=15 gui.ScreenInsets=Enum.ScreenInsets.None gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
local root=obj("Frame",gui,"Root") root.Size=full
local function rect(parent,id,x,y,w,h,c,r,kind)
 local f=obj(kind or "Frame",parent,id)
 f.Size=off(w,h) f.Position=off(x,y)
 if c then f.BackgroundColor3=hex(c) f.BackgroundTransparency=0 end
 if r then obj("UICorner",f).CornerRadius=UDim.new(0,r) end
 return f
end
local function stroke(f,c,width)
 local b=obj("UIStroke",f) b.Color=hex(c) b.Thickness=width or 1 b.ApplyStrokeMode=Enum.ApplyStrokeMode.Border return b
end
local function label(f,str,x,y,w,h,size,c)
 local t=rect(f,"Text",x,y,w,h,nil,nil,"TextLabel")
 t.Font=Enum.Font.GothamBold t.TextSize=size t.TextColor3=hex(c or white) t.Text=str t.TextWrapped=true
 return t
end
local function button(f,id,str,x,y,w,h,c,fn,size,r)
 local b=rect(f,id,x,y,w,h,c,r or 11,"TextButton")
 b.Text=str b.TextColor3=hex((c==blue or c==green or c==gold or c==orange or c=="34C454") and T.Ink or white) b.Font=Enum.Font.GothamBold b.TextSize=size or 15 b.TextWrapped=true b.AutoButtonColor=false
 if fn then
  b.Activated:Connect(fn)
  b.MouseEnter:Connect(function() b.BackgroundColor3=hex(c):Lerp(hex(white),.14) end)
  b.MouseLeave:Connect(function() b.BackgroundColor3=hex(c) end)
 elseif c~=green then b.TextColor3=hex(muted) end
 return b
end
local function glyph(b,kind,width)
 b.Text=""
 local c=kind=="Tech Tree" and "52ACFF" or white
 local function part(x,y,w,h,a)
  rect(b,"Stroke",x*width,y*width,w*width,h*width,c,8).Rotation=a or 0
 end
 if kind=="Tech Tree" then
  part(.23,.47,.36,.055,-54) part(.42,.47,.36,.055,54)
  for _,p in ipairs({{.42,.21},{.2,.59},{.64,.59}}) do part(p[1],p[2],.16,.16) end
 elseif kind=="Game Stats" then
  for i=0,2 do part(.26+i*.19,.55-i*.14,.11,.19+i*.14) end
 else
  for i=0,2 do part(.25,.31+i*.16,.5,.055) end
 end
end
local view=rect(root,"Map",0,0,1,1,"04040C",nil,"ViewportFrame")
view.Size=full view.Ambient=hex("CED3EB") view.LightColor=hex("FFF9DB") view.LightDirection=vec(-.5,-1,.15)
local camera=obj("Camera",view) camera.FieldOfView=30 view.CurrentCamera=camera
local world=obj("WorldModel",view,"Cloudmarch")
local marks=obj("Frame",root,"Targets") marks.Size=full
local hud=obj("Frame",root,"Hud") hud.Size=full
local front=obj("Frame",root,"Home") front.Size=full
local shade=rect(root,"Overlay",0,0,1,1,"080E1E") shade.Size=full shade.BackgroundTransparency=.15 shade.Active=true
local notice=obj("Frame",root,"Notices") notice.Size=full
local W,H,small,portrait
local s,best=remote:InvokeServer()
local page,modal,tech,selected,mode="Home",nil,nil,nil,nil
local focus,overview,busy,fx,elapsed=vec(-14,0,-14),false,false,true,0
local tiles,actors,open,markers={},{},{},{}
local draw,home,overlay,order,selectTile
local clock,spin,hint,drag
local function dimensions()
 W,H=root.AbsoluteSize.X,root.AbsoluteSize.Y
 small=H<550 or W<640 portrait=W<H
end
local function pos(i)
 local x,y=R.xy(i)
 return vec((x-7.5)*4,0,(y-7.5)*4)
end
local function project(p)
 local v=camera.CFrame:PointToObjectSpace(p)
 local f=H/(2*math.tan(math.rad(15))*(-v.Z))
 return W/2+f*v.X,H/2-f*v.Y
end
local function hit(x,y)
 local f=H/(2*math.tan(math.rad(15)))
 local d=camera.CFrame:VectorToWorldSpace(vec((x-W/2)/f,(H/2-y)/f,-1))
 local c=camera.CFrame.Position local p=c-d*c.Y/d.Y
 local a,b=math.floor(p.X/4)+8,math.floor(p.Z/4)+8
 if a>=1 and a<=14 and b>=1 and b<=14 then return a+(b-1)*14 end
end
local function pill(f,id,text,x,y,w,h,size,c)
 local box=rect(f,id,x,y,w,h,c or navy,20)
 return label(box,text,0,0,w,h,size,(c==orange or c==green) and T.Ink or white)
end
local function toast(str)
 local t=pill(notice,"Toast",str,W/2-154,modal and 12 or small and 104 or 125,308,30,13).Parent
 local old=notice:FindFirstChild("Toast")
 if old~=t then old:Destroy() end
 task.delay(1.6,function() if t.Parent then
  tween:Create(t,TweenInfo.new(.3),{BackgroundTransparency=1}):Play()
  tween:Create(t.Text,TweenInfo.new(.3),{TextTransparency=1}):Play()
  game:GetService("Debris"):AddItem(t,.33)
 end end)
end
local function mark(id,msg,p,w,h,c,fn,shift,sz)
 local h0=h
 w=math.max(w,48) h=math.max(h,48)
 local b=button(marks,id,msg,0,0,w,h,c,fn,sz or 12,22)
 if h0<48 then
  b.BackgroundTransparency=1 b.Text=""
  local inside=rect(b,"Badge",0,(48-h0-4)/2,w,h0+4,c,11)
  label(inside,msg,0,0,w,h0+4,sz or 12)
 end
 table.insert(markers,{b,p,w,h,shift or 0})
 return b
end
local offsets={{0,0}}
for r=1,4 do
 for dx=-r,r do for dy=-r,r do
  if math.max(math.abs(dx),math.abs(dy))==r then table.insert(offsets,{dx,dy}) end
 end end
end
table.sort(offsets,function(a,b)
 local d=a[1]^2+a[2]^2-b[1]^2-b[2]^2
 if d~=0 then return d<0 end
 if a[2]~=b[2] then return a[2]<b[2] end
 return a[1]<b[1]
end)
local function position()
 local d=overview and math.max(151*H/W,125*H/math.max(H-198,190)) or (portrait and 35*H/W or small and 42 or 54)
 local target=overview and vec(1.1,0,1.1) or focus
 camera.CFrame=CFrame.lookAt(target+vec(1,1.58,1).Unit*d,target)
 local occupied={}
 local minY=small and 104 or 126
 local maxY=H-(small and 79 or 96)
 table.sort(markers,function(a,b)
  local function rank(n) return n:sub(1,4)=="Unit" and 1 or n:sub(1,4)=="City" and 2 or 3 end
  local x,y=rank(a[1].Name),rank(b[1].Name)
  if x==y then return a[1].Name<b[1].Name end
  return x<y
 end)
 for _,m in ipairs(markers) do
  local x,y=project(m[2])
  local b,w,h=m[1],m[3],m[4]
  local left=math.floor(x-w/2)
  local top=math.floor(y-h/2+m[5])
  b.Visible=false
  if left+w<0 or left>W or top+h<0 or top>H then continue end
  for _,delta in ipairs(offsets) do
   local xx=math.clamp(left+delta[1]*(w+3),1,math.max(1,W-w-1))
   local yy=top+delta[2]*(h+3)
   if (small and not portrait and selected and xx<159) or yy<minY or yy+h>maxY or xx+w>W-74 and math.abs(yy-H/2)<70 then continue end
   local good=true
   for _,q in occupied do
    if xx<q[1]+q[3]+1 and xx+w+1>q[1] and yy<q[2]+q[4]+1 and yy+h+1>q[2] then good=false break end
   end
   if good then
    if math.abs(xx-left)+math.abs(yy-top)>26 or overview then
     local link=b:FindFirstChild("Leader") or rect(b,"Leader",0,0,1,1,muted)
     link.ZIndex=0 link.BackgroundTransparency=.3
     local dx,dy=x-(xx+w/2),y-(yy+h/2)
     local len=math.sqrt(dx*dx+dy*dy)
     link.Size=off(len,1.5) link.Position=off(w/2+(dx-len)/2,h/2+dy/2) link.Rotation=math.deg(math.atan2(dy,dx))
    elseif b:FindFirstChild("Leader") then b.Leader:Destroy() end
    b.Position=off(xx,yy) b.Visible=true table.insert(occupied,{xx,yy,w,h})
    break
   end
  end
 end
 local zone=0 local near=10
 if not overview then
  for i,t in s.tiles do if t.city then
   local distance=(pos(i)-focus).Magnitude
   if distance<near then near=distance zone=t.owner end
  end end
 end
 Audio.focus(zone)
end
local plains={Field={"759D59","8EAA62","739568"},Forest={"456C51","52745A"},Mountain={"837B70","736858"},Water={"206C83","267C8B","255D75"},Desert={"CD995A","D8AE74"}}
local function terrain(i,t)
 local p=pos(i)
 if not t.land then
  if not tiles[i] then tiles[i]=V.place(world,"Cloud",p,nil,i%4*math.pi/2) end
  return
 end
 local occupied=R.at(s,i)~=nil
 local key=tostring(occupied)..t.land..(t.build or "")..tostring(t.city and t.city.level or 0)..tostring(t.owner)..tostring(overview)
 if open[i]==key then return end
 if tiles[i] then
  if fx and not open[i] then V.fade(tiles[i],.42,vec(0,3,0)) else tiles[i]:Destroy() end
 end
 open[i]=key
 local m=obj("Model",world,"Tile"..i) tiles[i]=m
 local tones=plains[t.land]
 V.box(m,p-vec(0,.49,0),vec(3.975,.96,3.975),tones[1+((i*17+math.floor(i/14))%#tones)])
 if t.land=="Water" then
  for _,pair in ipairs({{1,0},{-1,0},{0,1},{0,-1}}) do
   local edge=s.tiles[i+pair[1]+pair[2]*14]
   if edge and edge.land and edge.land~="Water" and R.dist(i,i+pair[1]+pair[2]*14)==1 then
    V.box(m,p+vec(1.84*pair[1],.014,1.84*pair[2]),vec(.21+3.76*math.abs(pair[2]),.039,.21+3.76*math.abs(pair[1])),"6CB9AD")
   end
  end
 end
 if t.owner then
  local c=s.teams[t.owner].color
  for _,a in ipairs({{1,0,1},{-1,0,-1},{0,1,14},{0,-1,-14}}) do
   local other=s.tiles[i+a[3]]
   if not other or other.owner~=t.owner then
    local x,z=math.abs(a[1]),math.abs(a[2])
    local edge=p+vec(a[1]*1.91,.04,a[2]*1.91)
    V.box(m,edge,vec(.14+3.86*z,.11,.14+3.86*x),c)
    for j=-1,1 do V.box(m,edge+vec(j*z*1.33,.22,j*x*1.33),vec(.12+z*.68,.35,.12+x*.68),c) end
   end
  end
 end
 local color=t.owner and s.teams[t.owner].color
 if t.city then
  local g=V.capital(m,p,color,t.city.level)
  if occupied then
   local city=m:FindFirstChild("City")
   local back=p-vec(.64,0,.72)
   city:ScaleTo(.63) city:PivotTo(CFrame.new(back))
   if g:IsA("Model") then g:ScaleTo(.62) end
   g:PivotTo(CFrame.new(back+vec(0,1.985,-.15)))
  end
  guardians[i]=g origins[i]=g:GetPivot()
  if levels[i] and levels[i]<t.city.level then
   if not overview then V.celebrate(g,color,fx) g:SetAttribute("ActiveUntil",os.clock()+.92) end
   Audio.cue("Bloom")
   gui:SetAttribute("LastGrowth",s.rev)
  end
  levels[i]=t.city.level
 else
  local model=t.build or t.land=="Forest" and "Forest" or t.land=="Mountain" and "Peak" or t.land=="Field" and (t.prop or "Field") or t.land=="Water" and "Water" or "Sand"
  local item=V.place(m,model,p,color,t.build and 0 or (i%7)*.87)
  if occupied then
   item:ScaleTo(.47)
   item:PivotTo(CFrame.new(p-vec(.91,0,.96))*CFrame.Angles(0,i*.82,0))
  elseif not t.build and (model=="Forest" or model=="Peak") then item:ScaleTo(.8+(i%4)*.063) end
 end
end
local highlight
local function clearMap()
 world:ClearAllChildren() tiles={} actors={} open={} highlight=nil guardians={} levels={} origins={}
end
local function map()
 marks:ClearAllChildren() markers={}
 V.map=overview
 local threat=false
 for i,t in ipairs(s.tiles) do terrain(i,t) end
 if highlight then highlight:Destroy() highlight=nil end
 local previous=actors actors={}
 local unit=mode=="unit" and R.at(s,selected)
 local can=unit and unit.k==1 and R.moves(s,unit) or {}
 if selected then
  local hi=V.box(world,pos(selected)+vec(0,.055,0),vec(3.92,.09,3.92),white)
  hi.Transparency=.76 hi.Material=Enum.Material.Neon highlight=hi
 end
 local mini=overview or small
 for i,t in ipairs(s.tiles) do
  if t.city then
   local c=t.city local w=mini and 74 or 100
   local plate=mark("City"..i,c.name.." ×"..c.level,pos(i),w,mini and 20 or 24,navy,function() selectTile(i,"city") end,mini and 35 or 44,mini and 10 or 13)
   stroke(plate.Badge,s.teams[t.owner].color,1.5)
   rect(plate.Badge,"Growth",5,mini and 18 or 22,(w-10)*c.pop/(c.level+1),3,lime,3)
  end
  if can[i] and not overview then
   local size=48
   local dot=mark("Move"..i,"",pos(i),size,size,"69CFFF",function() order("Move",selected,i) end)
   dot.BackgroundTransparency=1
   local ring=rect(dot,"Reach",12,12,24,24,"43BFFF",16)
   stroke(ring,white,2)
  end
 end
 for _,u in ipairs(s.units) do
  local i=u.i local p=pos(i)
  local height=0
  local target=p+vec(.45,.11,.56)
  local actor=previous[u.id]
  if actor and actor.lod~=overview then actor.model:Destroy() actor=nil end
  if actor then
   previous[u.id]=nil
   if actor.tile~=i then
    actor.tile=i
    local goal=CFrame.new(target)*CFrame.Angles(0,.5,0)
    V.move(actor.model,goal,fx)
   end
  else
   actor={tile=i,lod=overview,model=V.place(world,u.name,target,s.teams[u.k].color,.5)}
   local disk=V.box(actor.model,target-vec(0,.077,0),vec(.035,1.81,1.45),"132638")
   disk.Shape=Enum.PartType.Cylinder disk.CFrame=CFrame.new(disk.Position)*CFrame.Angles(0,0,math.pi/2) disk.Transparency=.54
  end
  actors[u.id]=actor
  local attack=unit and unit.k==1 and R.target(s,unit,u)
  local text=(attack and "⚔ " or "")..u.hp..(overview and "" or " "..u.name)
  local b=mark("Unit"..i,text,p+vec(0,height+2.9,0),overview and 28 or mini and 59 or 88,mini and 18 or 23,attack and "B43644" or navy,function() selectTile(i,"unit") end,-8,mini and 10 or 13)
  stroke(b.Badge,s.teams[u.k].color,2)
  if u.k~=1 then
   for _,own in s.units do if own.k==1 and R.dist(u.i,own.i)<=2 then threat=true break end end
  end
 end
 Audio.danger(threat)
 for _,v in pairs(previous) do v.model:Destroy() end
 position()
end
local function float(event)
 local i,msg,kind=unpack(event)
 if fx and kind=="hit" then V.burst(world,pos(i)+vec(0,1,0)) end
 if kind=="contact" or kind=="reward" then toast(msg) end
 if not fx then return end
 local x,y=project(pos(i))
 local t=label(marks,msg,x-100,y-30,200,28,17,kind=="hit" and white or msg:find("Gold") and gold or lime)
 stroke(t,navy,1.5).ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual
 tween:Create(t,TweenInfo.new(1.6),{Position=off(x-100,y-104),TextTransparency=1}):Play()
 game:GetService("Debris"):AddItem(t,1.63)
end
local function change(name)
 if busy then return end
 modal=name tech=nil overlay()
end
local function actionBar()
 if not selected then return end
 local t=s.tiles[selected] local p=s.teams[1] local u=R.at(s,selected)
 local who=t.owner==1 and "Your territory" or t.owner and "Rival territory" or "Wilderness"
 local title,info,c=t.build or (t.land=="Desert" and "Field (Desert)" or t.land),who,R.Terrain[t.land]
 local actions={}
 if mode=="unit" and u then
  local a=R.Units[u.name]
  title=u.name.."  /  "..(u.k==1 and "Your unit" or "Rival unit") c=s.teams[u.k].color
  info=string.format("HP %d/%d   ATK %d   DEF %d   MOVE %d   RANGE %d",u.hp,a[1],a[2],a[3]+(t.land=="Mountain" and s.teams[u.k].tech.Climbing and 1 or 0),a[4]+(s.teams[u.k].tech.Navigation and 1 or 0),a[5])
 elseif mode=="city" then
  local city=t.city local cap=city.level+1 local count=R.count(s,selected)
  title=city.name.."  /  "..who c=s.teams[t.owner].color
  info="Level "..city.level.."  ·  Pop "..city.pop.."/"..cap.."  ·  Units "..count.."/"..cap.."  ·  DEF ×3"..(count>=cap and "  ·  MAX" or "")
  if t.owner==1 then
   for _,name in ipairs({"Warrior","Defender","Archer","Rider","Swordsman","Knight"}) do
    local a=R.Units[name] local locked=a[7] and not p.tech[a[7]]
    if not locked or name=="Defender" then
     local cost=count>=cap and "MAX" or locked and a[7] or a[6].." gold"
     table.insert(actions,{name,cost,count<cap and not locked and p.gold>=a[6] and function() order("Train",name) end})
    end
   end
  end
 else
  for _,name in ipairs({"Farm","Sawmill","Mine","Lumber Hut","Windmill"}) do
   if R.canBuild(s,selected,name) then
    local a=R.Improvements[name]
    table.insert(actions,{name,p.tech[a[2]] and a[3].." gold" or a[2],p.tech[a[2]] and p.gold>=a[3] and function() order("Build",selected,name) end})
   end
  end
 end
 local stack=W<1010 and not (small and W>=760) local w=math.min(338,W-14,small and not portrait and 286 or 338)
 local h=small and 49 or 69 local y=H-h-(stack and (small and 82 or 100) or 18)
 local f=rect(hud,"Context",stack and (W-w)/2 or 15,y,w,h,navy,13)
 local icon=rect(f,"Icon",9,8,h-16,h-16,c,9)
 label(icon,title:sub(1,1),0,0,h-16,h-16,20,navy)
 label(f,title,h,3,w-h-3,h*.46,small and 13 or 16)
 label(f,info,h,h*.43,w-h-4,h*.52,small and 10 or 11,muted)
 local step=math.min(small and 69 or 88,(W-10)/math.max(1,#actions))
 for j,a in ipairs(actions) do
  local width=math.min(step-3,small and 61 or 77)
  local x=W/2+(j-(#actions+1)/2)*step-width/2
  local yy=small and not portrait and H-140 or (stack and y or H-102)-width-5
  if small and not portrait then x=10+((j-1)%2)*step yy=100+math.floor((j-1)/2)*65 end
  local b=button(hud,"Buy"..a[1],"",x,yy,width,width,a[3] and panel or navy,a[3],11,44)
  stroke(b,a[3] and gold or "536080",2)
  if mode=="city" then
   local v=rect(b,"Portrait",width*.27,1,width*.46,width*.44,nil,nil,"ViewportFrame")
   local cam=obj("Camera",v) cam.CFrame=CFrame.lookAt(vec(1,2,3),vec(0,1.4,0)) v.CurrentCamera=cam
   v.Ambient=hex(white) V.place(v,a[1],vec(0,0,0),orange)
  end
  label(b,a[1],0,width*.39,width,width*.26,small and 9 or 11,a[3] and white or muted)
  label(b,a[2],0,width*.61,width,width*.24,small and 9 or 11,a[3] and gold or muted)
 end
end
local function timer()
 if clock and clock.Parent then clock.Text=busy and "- -" or string.format("%d:%02d",math.floor(elapsed/60),math.floor(elapsed%60)) end
end
draw=function()
 dimensions() hud:ClearAllChildren() hint=nil
 rendering=true map() rendering=false
 local p=s.teams[1] local g,f=R.income(s,1)
 local w=math.min(585,W-16) local h=small and 44 or 60
 local strip=rect(hud,"Stats",(W-w)/2,small and 58 or 60,w,h,navy,12) strip.BackgroundTransparency=0
 for j,r in ipairs({{"Score",p.score},{"Gold (+"..g..")",p.gold,gold},{"Food (+"..f..")",p.food,lime},{"Turn",s.turn.."/30"},{"Time",""}}) do
  local x=(j-1)*w/5
  if j>1 then rect(strip,"Divider",x,9,1,h-18,"394364") end
  label(strip,r[1],x,2,w/5,h*.4,portrait and 10 or small and 11 or 14,r[3] or muted)
  local t=label(strip,tostring(r[2]),x,h*.36,w/5,h*.59,small and 18 or 24)
  if j==5 then clock=t timer() end
 end
 local size=small and 50 or 63 local step=small and math.min(80,(W-14)/4) or 100
 for j,a in ipairs({{"Menu","☰",function() change("Menu") end},{"Game Stats","▥",function() change("Game Stats") end},{"Tech Tree","✣",function() change("Tech Tree") end},{"Next Turn","✓",function() order("End") end}}) do
  local x=W/2+step*(j-2.5)+(small and W>=760 and selected and 96 or 0) local y=H-size-25
  local b=button(hud,a[1],a[2],x-size/2,y,size,size,j==4 and gold or navy,a[3],small and 24 or 33,15)
  stroke(b,"465377",1.5)
  if j<4 then glyph(b,a[1],size) end
  if j==4 then spin=b end
  pill(hud,"Legend",a[1],x-step*.44,H-23,step*.88,19,small and 11 or 13)
 end
 button(hud,"Zoom",overview and "Focus" or "Map",W-68,portrait and 113 or H/2-20,60,48,navy,function() overview=not overview draw() end,13)
 actionBar()
end
local function modalBox(title,w,h,forced)
 local top=small and not portrait and (title=="Tech Tree" or title=="Results" or title=="Game Stats") and 0 or 46
 local scale=math.min(1,(W-14)/w,(H-top-6)/h)
 local box=rect(shade,"Panel",(W-w*scale)/2,top+(H-top-h*scale)/2,w,h,panel,18)
 obj("UIScale",box).Scale=scale
 stroke(box,"475579",1.5)
 label(box,title,40,8,w-80,42,24)
 local close=math.ceil(48/scale)
 if not forced then button(box,"Close","×",w-close-5,4,close,close,card,function() change(nil) end,25,18) end
 return box
end
local function graph(box)
 local compact=small
 local cx,cy=compact and 179 or 280,compact and 217 or 291
 local function point(arm,tier)
  local a=math.pi*2*arm/5-math.pi/2
  if compact then
   if arm==0 then return cx,cy-49*tier end
   local side=arm<3 and 1 or -1
   local low=arm==2 or arm==3
   return cx+side*50*tier,cy+(low and tier>0 and 16+36*tier or -17*tier)
  end
  local r=({0,91,172,252})[tier+1]
  return cx+r*math.cos(a),cy+r*.89*math.sin(a)
 end
 local p=s.teams[1]
 for id,row in ipairs(R.Techs) do
  local arm,tier=math.floor((id-1)/3),(id-1)%3+1
  local x,y=point(arm,tier) local a,b=point(arm,tier-1)
  local len=math.sqrt((x-a)^2+(y-b)^2)
  local line=rect(box,"Branch",(x+a-len)/2,(y+b)/2-3,len,6,p.tech[row[1]] and "34C454" or "515E83",3)
  line.Rotation=math.deg(math.atan2(y-b,x-a))
 end
 button(box,"Hub","G",cx-24,cy-24,48,48,"34C454",function() tech=nil overlay() end,24,22)
 for id,row in ipairs(R.Techs) do
  local x,y=point(math.floor((id-1)/3),(id-1)%3+1)
  local cost=R.cost(p,id) local owned=p.tech[row[1]] local locked=R.needs(p,id) or p.gold<cost
  local b=button(box,row[1],row[3],x-24,y-24,48,48,owned and "34C454" or id==tech and "364D78" or navy,function() tech=id overlay() end,22,22)
  stroke(b,id==tech and white or owned and lime or locked and "495578" or blue,id==tech and 3 or 2)
  if locked and not owned then b.TextColor3=hex(muted) end
  if owned then pill(b,"Check","✓",29,-5,18,18,13,green) end
  if compact then
   local short={"Hunt","Bow","Math","Ride","Tactics","Knight","Plant","Farm","Build","Fish","Sail","Nav","Climb","Mine","Forge"}
   b.Text=short[id].."\n"..cost.." gold" b.TextSize=11
   if owned then b.TextColor3=hex(T.Ink) elseif id==tech then b.TextColor3=hex(white) end
   continue
  end
  local tag=rect(box,"Name",x-39,y+21,78,27,panel,4)
  label(tag,row[1],0,0,78,14,11,locked and not owned and muted or white)
  label(tag,cost.." gold",0,13,78,14,11,gold)
 end
end
overlay=function()
 shade:ClearAllChildren() shade.Visible=modal~=nil
 if not modal then return end
 notice:ClearAllChildren()
 if modal=="Forecast" then
  local a,d=R.at(s,forecast.from),R.at(s,forecast.to)
  local t=s.tiles[d.i]
  local cover=t.city and t.owner==d.k and "Capital ×3" or (t.land=="Forest" or t.land=="Mountain") and t.land.." ×1.5" or "Open ground"
  if t.land=="Mountain" and s.teams[d.k].tech.Climbing then cover..="  +1 DEF" end
  local box=modalBox("Confirm attack",360,284)
  local function result(u,n)
   local left=math.max(0,u.hp-n)
   return u.name.."    "..u.hp.." → "..left.." HP"..(left==0 and "   •   Defeated" or "")
  end
  label(box,result(a,forecast.r),8,59,344,38,17,white)
  label(box,result(d,forecast.h),8,98,344,38,17,gold)
  label(box,cover.."   /   Return range "..R.Units[d.name][5],10,146,340,42,14,muted)
  button(box,"Cancel","Cancel",14,210,156,54,card,function() change(nil) end)
  button(box,"Confirm","Attack",186,210,156,54,gold,function()
   if busy then return end
   local f=forecast change(nil)
   if s.rev==f.rev then order("Attack",f.from,f.to) end
  end)
 elseif modal=="Tech Tree" then
  local box=modalBox(modal,small and (portrait and 358 or 674) or 868,small and (portrait and 609 or 380) or 565)
  graph(box)
  button(box,"Mythology","Mythology",5,4,small and 101 or 137,48,card,function() change("Mythology") end,14)
  local w=portrait and 338 or 286
  local d=rect(box,"Detail",portrait and 10 or small and 371 or 560,portrait and 373 or small and 64 or 106,w,portrait and 225 or small and 299 or 350,card,15)
  local row=R.Techs[tech] local p=s.teams[1]
  label(d,row and row[1] or "Pick a technology",8,portrait and 6 or 32,w-16,43,22)
  label(d,row and row[2] or "Spend gold to unlock units, improvements and new terrain.",18,portrait and 47 or 84,w-36,portrait and 48 or 100,17,muted)
  if row then
   local cost=R.cost(p,tech) local need=R.needs(p,tech)
   local reason=p.tech[row[1]] and "Researched" or need and "Needs "..need or cost>p.gold and "Need "..cost.." gold"
   button(d,"Research",reason or "Research  "..cost.." gold",17,portrait and 101 or small and 186 or 208,w-34,58,reason and navy or green,not reason and function() order("Research",tech) end,19)
  end
  label(d,"Gold "..p.gold.."   •   Costs increase with each city.",12,portrait and 164 or small and 246 or 271,w-24,51,14,gold)
 elseif modal=="Mythology" then
  local box=modalBox("Emberwing",362,314)
  local city=s.tiles[s.teams[1].home].city
  label(box,"LOCKED    /    FUTURE CAMPAIGN",10,56,342,26,13,gold)
  label(box,"Lore + Bond    •    Unavailable",12,101,338,32,16,muted)
  label(box,"Saffron    •    Level "..city.level.."  /  Requires 4",12,137,338,32,16,city.level>=4 and lime or white)
  label(box,"Carry the Flame    •    Not started",12,178,338,32,16,muted)
  button(box,"Ordinary","Back to Tech Tree",21,242,320,52,blue,function() change("Tech Tree") end)
 elseif modal=="Reward" then
  local c=s.tiles[s.teams[1].home].city
  local box=modalBox(c.name.." reached level "..c.level.."!",504,320,true)
  label(box,"Choose a reward for your city",0,51,504,28,16,muted)
  for j,r in ipairs(R.RewardOptions[s.reward]) do
   local color=j==1 and gold or lime
   local b=button(box,"Reward"..j,"",25+(j-1)*236,98,218,193,card,function() order("Reward",j) end)
   local line=stroke(b,color,3)
   b.MouseEnter:Connect(function() line.Thickness=5 end) b.MouseLeave:Connect(function() line.Thickness=3 end)
   local coin=rect(b,"Coin",75,15,68,68,color,35)
   label(coin,j==1 and (r[1]=="Guard" and "◆" or "G") or "+"..r[2],0,0,68,68,35,navy)
   label(b,"+"..r[2].." "..R.Labels[r[1]],0,89,218,34,22,color)
   label(b,r[1]=="food" and r[2]==5 and "Add five food to your reserve" or r[3],14,126,190,52,14,muted)
  end
 elseif modal=="Game Stats" or modal=="Results" then
  local done=modal=="Results" local p=s.teams[1]
  local box=modalBox(modal,530,done and 470 or 405,done)
  local ids={1,2,3,4}
  table.sort(ids,function(a,b) local x,y=s.teams[a].score,s.teams[b].score return x>y or x==y and a<b end)
  for rank,k in ipairs(ids) do
   local t=s.teams[k] local row=rect(box,"Rank"..rank,22,59+(rank-1)*82,486,72,card,12)
   if k==1 then stroke(row,orange,2) end
   pill(row,"Number","#"..rank,13,15,42,42,16,k==1 and orange or navy)
   label(row,t.name,66,8,225,29,18,hex(t.color):Lerp(hex(white),.40):ToHex()).TextXAlignment=Enum.TextXAlignment.Left
   label(row,(k==1 or p.met[k] or done) and "1 city" or "Not met yet • First contact gives +15 gold",66,37,310,24,13,muted).TextXAlignment=Enum.TextXAlignment.Left
   label(row,tostring(t.score),381,9,94,54,21)
   if k~=1 and p.met[k] and p.tech.Strategy and not done then
    local active=p.peace[k]>=s.turn
    button(row,"Peace"..k,active and "At peace" or "Offer peace",244,1,123,70,green,not active and function() order("Peace",k) end,13)
   end
  end
  if done then button(box,"Replay","Play again",125,394,280,70,blue,function() order("New") end) end
 elseif modal=="Menu" then
  local b=modalBox("Campaign",365,315)
  for j,a in ipairs({{"Keep playing",function() change(nil) end},{"How to play",function() change("How to play") end},{"Settings",function() change("Settings") end},{"Title screen",function() change(nil) home() end}}) do
   button(b,a[1],a[1],38,j*60,289,48,blue,a[2])
  end
 else
  local box=modalBox(modal,modal=="Settings" and 356 or 412,modal=="Settings" and 321 or 275)
  local copy={["How to play"]="Pick an orange Warrior and tap a blue dot. Tap a red target to fight. Drag the map to pan.\n\nSpend gold on the Tech Tree. Tap a field to build or a city plate to train. Food grows cities. Earn the highest score in 30 turns.",
   Multiplayer="Cloudmarch is a solo campaign against three rival tribes. Online play is unavailable.",
   ["High Score"]="Best campaign this session\n\n"..best.." points",About="CLOUDMARCH\n\nCloudmarch R4  •  Highland campaign\nFour tribes. Thirty turns. One sky.",
   Resume="No campaign in progress. Choose New Game to begin."}
  if modal=="Settings" then
   button(box,"FX",fx and "Motion  •  Full" or "Motion  •  Reduced",23,59,310,50,blue,function() fx=not fx overlay() end)
   for j,key in ipairs({"Music","Ambience","SFX"}) do
    button(box,key,key..(Audio.isOn(key) and "  •  On" or "  •  Off"),23,59+j*61,310,50,blue,function()
     Audio.toggle(key) overlay()
    end)
   end
  else label(box,copy[modal] or "",23,54,366,197,16,muted) end
 end
end
local function enter()
 Audio.board(true)
 page="Match" front.Visible=false view.Visible=true marks.Visible=true hud.Visible=true
 selected=nil mode=nil overview=false focus=pos(s.teams[1].home)
 modal=s.over and "Results" or s.reward and "Reward" or nil
 draw() overlay()
 if not modal then toast(s.turn==1 and "Tap your Warrior, then a blue dot" or "Turn "..s.turn.."  ·  your move") end
end
order=function(op,a,b)
 if busy or rendering or page=="Home" and op~="New" then return end
 busy=true
 if op=="End" then
  notice:ClearAllChildren()
  selected=nil mode=nil draw()
  pill(hud,"Thinking","Rival tribes are taking their turns...",W/2-149,H-(small and 107 or 138),298,31,14)
  spin.Text=" " local ring=rect(spin,"Spinner",spin.AbsoluteSize.X*.25,spin.AbsoluteSize.Y*.25,spin.AbsoluteSize.X*.5,spin.AbsoluteSize.Y*.5,nil,32)
  stroke(ring,blue,3) rect(ring,"Tip",-3,ring.AbsoluteSize.Y/2-4,9,9,white,5) timer()
 end
 local rev=s and s.rev or -1
 local ok,state,score=pcall(function() return remote:InvokeServer(rev,op,a,b) end)
 if op=="End" then task.wait(.82) end
 if not ok or not state or state.rev==rev then
  busy=false if page=="Match" then draw() end
  toast("Order unavailable") return
 end
 Audio.accept(op,s,state,a,b)
 s=state best=score
 if op=="New" then
  gui:SetAttribute("LastGrowth",nil)
  elapsed=0 clearMap() enter()
 else
  if op=="Move" then selected=b focus=pos(b) overview=false
  elseif op=="Attack" then selected=nil mode=nil
  elseif op=="End" then modal=s.over and "Results" or s.reward and "Reward" or nil
  elseif op=="Reward" then modal=nil
  elseif op=="Research" then toast("Researched "..R.Techs[a][1].."!")
  elseif op=="Train" then toast(a.." trained") end
  draw()
  if op=="End" and modal=="Reward" and fx and not overview then task.wait(.84) end
  overlay()
  if op=="End" and not s.over then
   local city=s.tiles[s.teams[1].home].city
   toast(s.reward and city.name.." grew to level "..city.level.."!" or "Turn "..s.turn.."  ·  your move")
  end
  for _,e in ipairs(s.events) do float(e) end
 end
 busy=false timer()
end
selectTile=function(i,what)
 if busy or rendering or modal or page~="Match" then return end
 local t=i and s.tiles[i]
 if not t or not t.land then return end
 local u=R.at(s,i) local prev=mode=="unit" and R.at(s,selected)
 if prev and prev.k==1 and what~="city" then
  if R.moves(s,prev)[i] then order("Move",selected,i) return end
  local hit,ret=R.target(s,prev,u)
  if hit then
   forecast={rev=s.rev,from=prev.i,to=i,h=hit,r=ret}
   change("Forecast") return
  end
 end
 Audio.cue("Select")
 selected=i mode=what or (u and "unit" or t.city and "city" or "land")
 if overview or portrait or small and mode=="unit" then focus=pos(i) overview=false end
 draw()
end
local districts={{"SAFFRON","SOLAR COURT","Sunward","Phoenix"},{"IRIS","RAIL TERRACES","Rainvale","Storm Dragon"},{"LAGOON","TURBINE QUAY","Nightfin","Leviathan"},{"BRIAR","GLASS ATRIUM","Rosethorn","Celestial Stag"}}
home=function()
 Audio.board(false)
 dimensions() page="Home" front.Visible=true hud.Visible=false marks.Visible=false view.Visible=false
 front:ClearAllChildren() notice:ClearAllChildren() modal=nil overlay()
 front.BackgroundColor3=hex(white) front.BackgroundTransparency=0
 local grad=obj("UIGradient",front) grad.Rotation=74
 grad.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,hex("08152B")),ColorSequenceKeypoint.new(.66,hex("21415B")),ColorSequenceKeypoint.new(1,hex("48728B"))})
 local tight=portrait or W<665
 local ww=math.min(364,tight and W-26 or W*.415)
 local hh=math.min(tight and 350 or 427,tight and H*.49 or H-63)
 local bx=tight and (W-ww)/2 or math.max(12,(W*.43-ww)*.52)
 local by=tight and H-hh-15 or 46+(H-46-hh)/2
 local base=rect(front,"Title",bx,by,ww,hh,navy,19)
 stroke(base,"385069",1)
 local k=hh/420 local d=districts[preview]
 label(base,"T R I B E S    O F",0,16*k,ww,25*k,13,orange)
 local title=label(base,"Cloudmarch",4,45*k,ww-8,56*k,math.floor(ww*.129),white)
 title.Font=Enum.Font.Garamond
 label(base,d[1].."    /    "..d[2],0,99*k,ww,26*k,11,muted)
 local bh=math.max(48,53*k) local gap=(hh-145*k-bh*4)/4
 for j,a in ipairs({{"New","New Game",function() preview=1 order("New") end},{"Resume","Resume Game",function() if s and not s.over then enter() else change("Resume") end end},{"Settings","Settings",function() change("Settings") end},{"Help","How to play",function() change("How to play") end}}) do
  button(base,a[1],a[2],ww*.09,133*k+(j-1)*(bh+gap),ww*.82,bh,j==1 and gold or card,a[3],16,11)
 end
 local left=tight and 0 or bx+ww+6
 local size=math.min(W-left,tight and by-35 or H-28)
 local center=left+(W-left)*.5
 local art=rect(front,"Diorama",center-size/2,tight and (by-size)*.5-1 or (H-size)/2-12,size,size,nil,nil,"ViewportFrame")
 local swap=button(front,"Civilizations",d[3].."    /    "..d[4].."     ›",center-math.min(162,(W-left)/2-8),tight and by-57 or H-66,math.min(324,W-left-16),48,navy,function()
  if not rendering and not busy then preview=preview%4+1 home() end
 end,14,16)
 swap.ZIndex=2 stroke(swap,({"FF813A","B87BF7","328BF9","EF4162"})[preview],1.5)
 V.map=false
 task.defer(function() if art.Parent then V.title(art,preview) end end)
end
local function point(io)
 return Vector2.new(io.Position.X,io.Position.Y)-root.AbsolutePosition
end
local function offset(delta)
 local d=(portrait and 35*H/W or small and 42 or 54)
 local v=camera.CFrame:VectorToWorldSpace(vec(delta.X,-delta.Y,0))
 v-=camera.CFrame.LookVector*(v.Y/camera.CFrame.LookVector.Y)
 local f=focus-v*d*.536/H
 focus=vec(math.clamp(f.X,-26,26),0,math.clamp(f.Z,-26,26))
 position()
end
local function interactive(io)
 local p=point(io)+root.AbsolutePosition
 for _,item in ipairs(pg:GetGuiObjectsAtPosition(p.X,p.Y)) do
  if item:IsA("GuiButton") or item:IsDescendantOf(hud) then return true end
 end
 return false
end
local links={}
local function listen(signal,fn) table.insert(links,signal:Connect(fn)) end
listen(input.InputBegan,function(io,used)
 if used or page~="Match" or modal or busy then return end
 if io.UserInputType==Enum.UserInputType.MouseButton1 or io.UserInputType==Enum.UserInputType.Touch then
  if not interactive(io) then drag={start=point(io),last=point(io),io=io} end
 end
end)
listen(input.InputChanged,function(io)
 if page~="Match" or modal or busy or rendering then return end
 local mouse=io.UserInputType==Enum.UserInputType.MouseMovement
 if not mouse and not (drag and drag.io==io) then return end
 local p=point(io)
 if hint then hint:Destroy() hint=nil end
 if drag then
  if (p-drag.start).Magnitude>7 then drag.pan=true end
  if drag.pan and not overview then offset(p-drag.last) end
  drag.last=p return
 end
 local i=hit(p.X,p.Y)
 if not i or interactive(io) then return end
 for _,name in ipairs({"Sawmill","Farm","Windmill","Mine","Lumber Hut"}) do
  if R.canBuild(s,i,name) then
   local b=R.Improvements[name]
   hint=pill(hud,"Tip","Build "..name.." / "..(s.teams[1].tech[b[2]] and b[3].." gold" or "Needs "..b[2]),math.clamp(p.X-128,0,W-256),p.Y-43,256,30,12).Parent break
  end
 end
end)
listen(input.InputEnded,function(io)
 if drag and io==drag.io then
  local p=point(io) local click=not drag.pan and (p-drag.start).Magnitude<8 drag=nil
  if click then selectTile(hit(p.X,p.Y)) end
 end
end)
listen(game:GetService("RunService").RenderStepped,function(dt)
 if page~="Match" then return end
 if not overview then
  for i,g in guardians do
   if g.Parent and (g:GetAttribute("ActiveUntil") or 0)<os.clock() then
    local a=fx and math.sin(os.clock()*1.6+i) or 0
    g:PivotTo(origins[i]*CFrame.Angles(.031*a,.072*a,0))
   end
  end
 end
 if busy then if spin and spin.Parent then spin.Rotation+=dt*390 end
 elseif not s.over and modal~="Menu" then elapsed+=dt timer() end
end)
gui.Destroying:Connect(function() Audio.release() for _,link in ipairs(links) do link:Disconnect() end end)
local resize=0
listen(root:GetPropertyChangedSignal("AbsoluteSize"),function()
 resize+=1 local key=resize
 task.delay(.12,function()
  if key~=resize or page=="Exit" or busy or rendering then return end
  if page=="Match" then
   if selected and not overview then focus=pos(selected) end
   draw() overlay()
  else home() end
 end)
end)
home()
