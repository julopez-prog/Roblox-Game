-- One continuous world, streamed locally in a moving window of detailed Blender tiles.
local rs=script.Parent
local Sky=require(rs.Skyline)
local F=require(rs.Fronts)
local V=require(rs.Highlands)
local Audio=require(rs.CloudAudio)
local run=game:GetService("RunService")
local v,hex,off=Vector3.new,Color3.fromHex,UDim2.fromOffset
local gold,mint,white="FFD689","88F1D7","FFF7E0"
return function(c,initial,returnHome)
 local box,label,btn,plate=c.box,c.label,c.btn,c.plate
 local a={} local state=initial local base=c.base
 local hud=require(rs.FieldHUD)(c,a)
 local cam=workspace.CurrentCamera
 local light=game:GetService("Lighting")
 local oldNear,oldFar=light.FogStart,light.FogEnd
 light.FogStart=510 light.FogEnd=800
 local pool={}
 local fog
 local root=Instance.new("Model",workspace) root.Name="Frontier"
 local o=v(-460,0,0)
 local selected,cx,cy=nil,nil,nil
 local ui="Board" local notice="" local version=0 local closed=false
 local clock local sending=false local parts={}
 -- One update for the nearest water cells. Release the connection with the match.
 local currents,foam={},{}
 local drift,phase=nil,0
 local axes={v(1,0,0),v(-1,0,0),v(0,0,1),v(0,0,-1)}
 local function stream()
  if c.pref.still or c.pref.simple then return end
  for j=1,math.min(#currents,22) do
   if not foam[j] then
    local streak=V.box(root,o,v(.07,.019,.52),"CEF5EF")
    streak.Name="Current" streak.Material=Enum.Material.Glass streak.CastShadow=false
    streak.Reflectance=.1 foam[j]=streak
   end
  end
  if drift then return end
  local tick=0
  drift=run.Heartbeat:Connect(function(dt)
   tick+=dt
   if tick<.05 then return end
   phase+=tick*.35 tick=0
   for j,p in foam do
    local point=currents[j]
    if point then
     local t=(phase+.379*j)%1
     local dir=axes[point[2]] or axes[3]
     local loc=point[1]+dir*((t-.5)*3.2)+v(0,.105,0)
     p.CFrame=CFrame.lookAt(loc,loc+dir)
     p.Transparency=1-.85*math.sin(math.pi*t)
    else p.Transparency=1 end
   end
  end)
 end
 local function key(i) return tostring(i) end
 local function center(i)
  cx,cy=F.xy(state,i)
 end
 local function ready()
  local choices={}
  for id in state.options do table.insert(choices,tonumber(id)) end
  table.sort(choices)
  local i=choices[(table.find(choices,selected) or 0)%math.max(1,#choices)+1]
  if not i then i=state.home end
  center(i) selected=i
 end
 local function done()
  c.guard=nil a.disconnect()
  if fog then fog.destroy() end
  if drift then drift:Disconnect() end
  light.FogStart=oldNear light.FogEnd=oldFar
  for _,bucket in pool do for _,m in bucket do m:Destroy() end end
  closed=true version+=1 root:Destroy() c.gui:SetAttribute("Match",nil)
  c.gui:SetAttribute("Turn",nil) c.gui:SetAttribute("Selected",nil)
  returnHome()
 end
 local function send(kind,order)
  if sending and kind~="Poll" then repeat task.wait() until closed or not sending end
  if sending or closed then return end
  sending=true
  local r=c.request(kind,order)
  sending=false
  if closed or r.same then return end
  if r.error then
   if notice~=r.error then notice=r.error a.draw() end
   return
  end
  if r.closed then done() return end
  if r.waiting and state.waiting then return end
  if state.winner and state.receipt==r.receipt then return end
  local prev=state state=r
  if prev.active~=state.active or prev.turn~=state.turn then hud.message=nil end
  notice=r.problem or ""
  if state.winner then
   ui="Result"
   if not prev.winner then Audio.cue(state.winner==state.k and "Reward" or "Ruin") end
  elseif kind=="Order" and not r.problem then
   hud.record(state,order.op)
   if order.op=="March" then
    local attack=prev.options[key(order.i)][key(order.j)]~="Move"
    Audio.cue(attack and "Impact" or "Hoof")
    if not attack then selected=order.j if not hud.isGuided() then center(selected) end end
   elseif order.op=="Recruit" then
    selected=state.spawn center(selected) Audio.cue("Reward")
   elseif order.op=="End" then selected=nil Audio.cue("Latch")
   else Audio.cue("Reward") end
  elseif prev.active~=r.active and state.k==r.active then
   if not cx then center(state.home) end
   Audio.cue("Reveal")
  end
  a.draw()
 end
 local function act(op,i,j)
  send("Order",{rev=state.rev,match=state.match,op=op,i=i,j=j})
 end
 local function leave()
  if state.waiting or state.winner then send("Leave") else ui="Leave" a.draw() end
 end
 function a.back()
  if hud.isGuided() then hud.close() return end
  if ui~="Board" then ui="Board" a.draw() elseif not hud.close() then leave() end
 end
 local function panel(w,h,name)
  local w0,h0=c.w,c.h
  local b=plate(base,"Panel",(w0-w)/2,(h0-h)/2,w,h)
  label(b,"Title",name,10,14,w-20,38,24,gold)
  return b
 end
 local function square(i)
  if hud.placing then
   local pad=state.pads[key(i)]
   if pad and pad[hud.placing] then selected=i act("Place",i,hud.placing)
   else notice="Use a gold square for "..hud.placing a.draw() end
   return
  end
  local moves=selected and state.options[key(selected)]
  if moves and moves[key(i)] then act("March",selected,i) return end
  selected=i notice="" hud.message=nil
  if hud.pendingDrill() then hud.drill=hud.origin hud.page=""
  elseif hud.isGuided() and state.units[key(i)] then hud.page=""
  else hud.page="Inspect" end
  Audio.cue("Select",.6) a.draw()
 end
 -- Region-sized working set. Return the busiest scatter meshes to a capped pool.
 local function release(model)
  local group=model:FindFirstChild("Layer")
  if group then
   for _,m in group:GetChildren() do
    local bucket=pool[m.Name]
    if bucket and #bucket<16 then m.Parent=nil table.insert(bucket,m) end
   end
  end
  model:Destroy()
 end
 local function prop(parent,name,pos,size,angle)
  local bucket=pool[name] or {} pool[name]=bucket
  local m=table.remove(bucket)
  if not m then return Sky.place(parent,name,pos,size,angle) end
  m:PivotTo(CFrame.new(pos)*CFrame.Angles(0,math.rad(angle),0)) m:ScaleTo(size) m.Parent=parent
  return m
 end
 local function altitude(kind,h)
  if not kind then return 0 end
  return math.round((h-.5)*12)*.19-((kind=="River" or kind=="Bridge") and .25 or 0)
 end
 local function paint(parent,place,id,side,snapshot)
  local i=tonumber(id)
  local terrain,h,b,bank,n,blend=F.cell(snapshot,i)
  if not terrain then
   local x,y=F.xy(snapshot,i)
   fog.cell(parent,place,x,y)
   return
  end
  local iso=snapshot.sites[id]
  local water=terrain=="River" or terrain=="Bridge" or terrain=="Shallow" or terrain=="Ocean"
  local surface=water and (terrain=="Shallow" and "Shoal" or "Torrent") or ({"Scree","Fen","Meadow","Mesa","Dune","Basalt","Fen"})[b]
  local tile=Sky.place(parent,surface,place,1,(n%4)*90)
  if not water then
   local tint=hex(b==6 and "A5A9BD" or b==4 and "D3B18E" or "C5C3AC")
   for _,p in tile:GetChildren() do if p:IsA("BasePart") then p.Color=p.Color:Lerp(tint,.11+.43*blend) end end
  else
   if surface=="Shoal" then for _,p in tile:GetChildren() do if p:IsA("BasePart") then p.Material=Enum.Material.Glass p.Reflectance=.065 end end end
   if bank and not c.pref.simple then
    for q=1,3 do V.box(parent,place+v(math.sin(i+q),.11,.8*q-1.9),v(.58,.022,.049),"ADDFE2") end
   end
  end
  local owner=snapshot.cities[id]
  local u=snapshot.units[id]
  local model
  if owner then
   model=Sky.place(parent,"Aureole",place+v(0,0,-.27),u and .74 or 1.25)
  elseif iso then
   local k=F.yards[iso.kind][2]
   local isYard=table.find({"Aurum","Facet","Bore","Arc","Timber"},k)
   model=Sky.place(parent,isYard and k..iso.level or k,place,u and .72 or 1.06)
   owner=iso.owner
  elseif terrain=="Bridge" then Sky.place(parent,"StoneSpan",place,.99)
  elseif not u and not water then
   local name=({Ridge="Alpine",Rock="Shale",Forest="Forestbank",Vein="Lode",Crystal="Lode",Wildlife="Yak"})[terrain]
   if name then
    local asset=prop(parent,name,place,(name=="Alpine" and 1.03 or .76)+n%5*.046,n*37)
    if name=="Lode" then
     for _,p in asset:GetChildren() do if p:IsA("BasePart") then p.Color=hex(terrain=="Crystal" and "72F2FC" or "FFBC68") end end
    end
   elseif b==5 and n%6==0 then prop(parent,"FanPalm",place,.88,n*37)
   elseif b==7 and n%3==0 then prop(parent,"Reeds",place,.75,n*37)
   elseif not c.pref.simple and n%3~=0 then
    prop(parent,(b==4 or b==5) and "Goldgrass" or "Rushes",place+v(.43*math.sin(n),.04,.53*math.cos(n)),.74+n%4*.09,n*46)
   end
  end
  if model and iso and iso.hp==0 then
   local pivot=model:GetPivot()
   for j,p in model:GetDescendants() do
    if p:IsA("BasePart") then
     local offset=p.Position-pivot.Position
     p.CFrame=CFrame.new(place+v(offset.X,.15+math.abs(offset.Y)*.28,offset.Z))*CFrame.Angles(.35*math.sin(j),0,.32*math.cos(j))*p.CFrame.Rotation
     p.Size*=v(1,.55,1) p.Color=p.Color:Lerp(hex("332627"),.73)
    end
   end
   if not c.pref.simple then
    local ember=V.box(parent,place+v(0,.4,0),v(.28,.18,.28),"F27834")
    local fire=Instance.new("Fire",ember) fire.Size=2.4 fire.Heat=2
   end
   owner=-1
  end
  if model and owner and owner~=0 then
   local hl=Instance.new("Highlight",model) hl.Adornee=model hl.DepthMode=Enum.HighlightDepthMode.Occluded
   hl.FillColor=hex(owner==side and "248BFF" or "C42D4B") hl.FillTransparency=.89
   hl.OutlineColor=hex(owner==side and "51B4FF" or "FF5356")
  end
  if u then
   local q=place+v(0,.17,(owner or iso) and 1.19 or 0)
   for j,color in {u.k==side and "FFE196" or "FF657F",u.k==side and "153957" or "681E31"} do
    local d=j==1 and 2.54 or 2.31
    local basePart=V.box(parent,q+v(0,(j-1)*.05,0),v(.1,d,d),color)
    basePart.Shape=Enum.PartType.Cylinder basePart.CFrame*=CFrame.Angles(0,0,math.pi/2)
   end
   Sky.place(parent,F.types[u.kind][6],q,(owner or iso) and .89 or 1.19,side==u.k and 16 or 167,u.k==side and 1 or 2)
  end
 end
 local zoom=0
 a.act=act a.leave=leave
 function a.clearSelection() selected=nil end
 function a.pick(i) selected=i center(i) notice="" a.draw() end
 function a.ready() ready() hud.page="Inspect" a.draw() end
 function a.build(i) selected=nil center(i) notice="" a.draw() end
 function a.tech(focus) hud.topic=focus ui="Study" hud.page="" notice="" a.draw() end
 function a.map() ui="Map" hud.page="" a.draw() end
 function a.zoom(j) zoom=math.clamp(zoom+(j==1 and 1 or -1),-1,c.pref.simple and 1 or 3) a.draw() end
 c.guard=function(b) return hud.guard(b) end
 local tick=run.Heartbeat:Connect(hud.tick)
 local input=game:GetService("UserInputService")
 local start,ax,ay,pitch
 local drag={
  input.InputBegan:Connect(function(obj)
   if obj.UserInputType==Enum.UserInputType.MouseButton2 and ui=="Board" and cx and not hud.isGuided() then
    start=input:GetMouseLocation() ax=cx ay=cy
   end
  end),
  input.InputEnded:Connect(function(obj) if obj.UserInputType==Enum.UserInputType.MouseButton2 then start=nil end end),
  input.WindowFocusReleased:Connect(function() start=nil end),
  run.RenderStepped:Connect(function()
   if not start or ui~="Board" or not pitch then return end
   local d=(input:GetMouseLocation()-start)/pitch
   local limit=math.clamp(4+zoom,3,c.pref.simple and 5 or 7)
   local function cap(z) return math.clamp(math.round(z),limit,state.r.Size-1-limit) end
   local x,y=cap(ax-.922*d.X-.487*d.Y),cap(ay+.388*d.X-1.16*d.Y)
   if x~=cx or y~=cy then cx=x cy=y a.draw() end
  end),
 }
 a.disconnect=function() tick:Disconnect() for _,cn in drag do cn:Disconnect() end end
 local function board(w,h)
  if not cx then center(state.home) end
  hud.setup(state)
  local n=state.r.Size
  local half=math.clamp(4+zoom,3,c.pref.simple and 5 or 7)
  local span=half*2+1
  cx=math.clamp(cx,half,n-1-half) cy=math.clamp(cy,half,n-1-half)
  local viewHeight=math.min(h-132,w*1.04)
  local unit=math.floor(viewHeight/span*.94)
  local to=base.AbsolutePosition+game.GuiService:GetGuiInset()+Vector2.new(w*.5,(h+57)*.5)*base.UIScale.Scale
  local pix=unit*base.UIScale.Scale pitch=math.max(1,pix)
  c.gui:SetAttribute("MapCenter",cx..","..cy)
  local scr=cam.ViewportSize
  local focus=o+v(cx*4,0,cy*4)
  local d=scr.Y*2/(math.tan(math.rad(10))*pix)
  local pose=CFrame.lookAt(focus+v(d*.235,d*.795,d*.559),focus)
  local delta=to-scr/2
  cam.FieldOfView=20 cam.CFrame=pose*CFrame.new(-delta.X*4/pix,delta.Y*4/pix,0) cam.Focus=CFrame.new(focus)
  if not fog then fog=require(rs.GreyMist).new(root,c.pref) end
  currents={}
  local pending={} local keep={} local moves=selected and state.options[key(selected)] or {}
  -- Request one continuous neighborhood around the camera, with a coarse
  -- fogged relief skirt. Never wrap a village in a fake coastline.
  local outer=half+math.clamp(math.ceil((w/unit-span)*.48),2,c.pref.simple and 2 or 5)
  fog.window(state,o,cx,cy,outer)
  for x=math.max(0,cx-outer),math.min(n-1,cx+outer) do for y=math.max(0,cy-outer),math.min(n-1,cy+outer) do
   local i=1+x+y*n local id=key(i) local pos=o+v(x*4,0,y*4)
   local u=state.units[id] local town=state.cities[id] local terrain,height=F.cell(state,i)
   pos+=v(0,altitude(terrain,height),0)
   if terrain=="River" or terrain=="Shallow" then table.insert(currents,{pos,select(7,F.cell(state,i))}) end
   local building=state.sites[id]
   local tag=table.concat({terrain or "?",tostring(town),u and u.k..u.kind or "",building and building.kind..building.owner..building.level..tostring(building.hp==0) or ""},"/")
   local part=parts[i]
   if not part or part.tag~=tag then
    if part then release(part.root) end
    local model=Instance.new("Model",root) model.Name=id
    part={root=model,tag=tag}
    table.insert(pending,{model,pos,id})
   end
   keep[i]=part
   if not terrain then continue end
   local p=cam:WorldToScreenPoint(pos)
   local mid=(Vector2.new(p.X,p.Y)-base.AbsolutePosition)/base.UIScale.Scale
   if mid.X<0 or mid.X>w or mid.Y<65 or mid.Y>h-60 then continue end
   local width=unit*.77*d/p.Z
   local b=box(base,"Tile"..i,mid.X-width/2,mid.Y-width*.45,width,width*.9,nil,4,"TextButton")
   b.Text="" b.AutoButtonColor=false
   local pad=hud.placing and state.pads[id] and state.pads[id][hud.placing]
   if moves[id] or selected==i or pad then
    local col=(selected==i or pad) and gold or moves[id]=="Move" and "60C9FF" or "258AFF"
    local attack=moves[id] and moves[id]~="Move"
    c.edge(b,col,attack and 3 or 2) b.BackgroundColor3=hex(col) b.BackgroundTransparency=attack and .58 or .79
    if attack then
     for _,angle in {-45,45} do box(b,"Strike",width*.5-10,width*.46,20,3,"DAF5FF",1).Rotation=angle end
    end
   end
   hud.tile(b,i,state,u,town,building,half,width,square)
  end end
  for i,p in parts do if not keep[i] then release(p.root) end end parts=keep
  table.sort(currents,function(a,b) return (a[1]-focus).Magnitude<(b[1]-focus).Magnitude end)
  stream()
  local snapshot=state
  table.sort(pending,function(x,y) return (x[2]-focus).Magnitude<(y[2]-focus).Magnitude end)
  task.spawn(function()
   for idx,t in pending do
    if idx%16==0 then task.wait() end
    if closed then break end
    if t[1].Parent then
     local temp=Instance.new("Model")
     temp.Name="Layer"
     paint(temp,t[2],t[3],snapshot.k,snapshot)
     if t[1].Parent then temp.Parent=t[1] else temp:Destroy() end
    end
   end
  end)
  for _,t in {{"West","‹",9,h*.58,-1,0},{"East","›",w-51,h*.58,1,0},{"North","↑",w/2-21,w<555 and 149 or 115,0,-1},{"South","↓",w/2-21,h-110,0,1}} do
   if not hud.isGuided() and hud.page=="" then
    btn(base,t[1],t[2],t[3],t[4],42,40,function() cx+=t[5]*half cy+=t[6]*half a.draw(t[1]) end,false,nil,true)
   end
  end
  clock=hud.draw(state,selected,notice)
 end
 function a.draw(item)
  if closed then return end
  c.clear() version+=1 clock=nil
  local w,h=c.w,c.h
  if state.waiting then
   local pw=math.min(414,w-20) local p=panel(pw,228,"Finding a rival")
   label(p,"Text","Waiting for a player in this server",10,58,pw-20,26,16,white)
   label(p,"Rule","Both players must choose the same rules.",10,88,pw-20,26,15,mint)
   label(p,"Error",notice,10,115,pw-20,23,13,gold)
   btn(p,"Cancel","Cancel search",20,155,pw-40,50,leave)
   c.focus() return
  end
  c.gui:SetAttribute("Match",state.r.mode) c.gui:SetAttribute("Turn",state.turn)
  c.gui:SetAttribute("Active",state.active) c.gui:SetAttribute("Goal",state.r.Objective)
  c.gui:SetAttribute("MapSize",state.r.Size)
  if ui=="Board" then
   board(w,h) c.gui:SetAttribute("Selected",selected)
   hud.focus() c.focus(c.gui:GetAttribute("Guide") or item or "Orders") return
  end
  local width=math.min(490,w-16)
  if ui=="Map" then
   local d=math.min(h-163,width-22)
   local p=panel(width,d+140,#state.villages.." villages  ·  "..state.r.Size.."×"..state.r.Size.."  ·  Tap to travel")
   local grid=box(p,"Grid",(width-d)/2,54,d,d,"687481",nil,"TextButton") grid.Text=""
   local size=state.r.Size local cell=d/size
   -- Only revealed details are drawn over the grey shroud.
   for i=1,size*size do
    local tile=F.cell(state,i)
    if not tile then continue end
    local id=key(i)
    local x,y=F.xy(state,i)
    local who=state.units[id] and state.units[id].k or state.cities[id]
    local color=who and (who==0 and gold or who==state.k and "52DFFF" or "FF4B65") or ({Shallow="399AA8",Ocean="134065",River="2586A1",Bridge="CF8942",Forest="35745B",Ridge="A2AEBA"})[tile] or "779467"
    box(grid,"Cell",x*cell,y*cell,cell+.35,cell+.35,color)
   end
   for j,i in state.villages do
    local x,y=F.xy(state,i)
    local owner=state.cities[key(i)]
    local mark=box(grid,"Village"..j,(x+.5)*cell-6,(y+.5)*cell-6,12,12,owner==state.k and "49E7FF" or owner and owner~=0 and "FA5C71" or gold,2)
    mark.Rotation=45 c.edge(mark,"2C2633")
   end
   local radius=4+zoom
   c.edge(box(grid,"Window",(cx-radius)*cell,(cy-radius)*cell,(radius*2+1)*cell,(radius*2+1)*cell),white,1)
   grid.Activated:Connect(function(i)
    local t=(Vector2.new(i.Position.X,i.Position.Y)-grid.AbsolutePosition)/grid.AbsoluteSize
    cx=math.floor(size*t.X) cy=math.floor(size*t.Y) selected=nil ui="Board" a.draw()
   end)
   btn(p,"Back","Back",20,d+72,width-40,48,a.back)
  elseif ui=="Study" then
   local p=box(base,"Panel",0,0,w,h)
   local function make(par,kind,id,col,radius) return box(par,id,0,0,1,1,col,radius,kind) end
   local function bounds(b,x,y,d,e) b.Position=off(x,y) b.Size=off(d,e) end
   local function frame(par,id,x,y,d,e,col,rad,border)
    local q=box(par,id,x,y,d,e,col,rad)
    if border then c.edge(q,border).Name="Edge" end
    return q
   end
   local function title(par,str,...) return label(par,"Text",str,...) end
   local function gradient(q,x,y)
    local g=Instance.new("UIGradient",q) g.Rotation=90 g.Color=ColorSequence.new(hex(x),hex(y))
   end
   local function button(par,id,str,fn,col)
    local b=make(par,"TextButton",id,col,6) b.Text=str b.TextSize=14 b.Font=Enum.Font.GothamBold b.TextColor3=hex(white)
    c.edge(b,gold).Name="Edge"
    b.Activated:Connect(function() if hud.guard(b) then Audio.cue("Select",.5) fn() end end)
    return b
   end
   local function medal(par,model,x,y,d,tint)
    local rim=frame(par,"Medal",x-d/2,y-d/2,d,d,"12253D",999,tint)
    require(rs.Wayfinder).portrait(rim,model,0,0,d)
   end
   local items={}
   local function back() ui="Board" hud.page=selected and not hud.isGuided() and "Inspect" or "" a.draw() end
   for _,def in F.studies do
    local id=def[1] local price=F.price(state,id)
    table.insert(items,{id="Study_"..id,t=def[2],price=price.gold.." G"..(price.diamonds>0 and " + "..price.diamonds.." D" or ""),fn=function()
     local cost,why,parent=F.research(state,id)
     local confirmed=hud.topic==id
     hud.topic=parent or id
     if not cost then notice=why.." · "..F.effects[id] a.draw()
     elseif not confirmed then notice=def[2].." · "..F.effects[id].." · Tap again to learn" a.draw()
     elseif state.k==state.active then act("Study",nil,id)
     else notice="Wait for your turn" a.draw() end
    end})
   end
   local t=hud.topic
   local msg=notice~="" and notice or t and (F.tech[t][2].." · "..F.effects[t]..(state.tech[t] and " · Learned" or " · Tap to learn"))
   require(rs.Astrolabe).wheel(p,w,h,items,{s=state,match=true,studyFocus=t,back=back,message=msg},frame,make,title,gradient,button,bounds,medal)
   if hud.isGuided() then btn(base,"SkipGuide","Skip",w-100,0,90,42,function() hud.skip() ui="Board" a.draw() end) end
  elseif ui=="Leave" then
   local p=panel(width,228,"Leave this match?")
   label(p,"Info",state.r.ranked and "Leaving a duel counts as a defeat." or "Your island save stays safe. This match ends.",10,55,width-20,36,16,white)
   btn(p,"Stay","Keep playing",15,105,width-30,48,a.back,true)
   btn(p,"Forfeit","Concede",15,160,width-30,48,function() send("Leave") end)
  else
   local p=panel(width,224,state.winner==0 and "Draw" or state.winner==state.k and "Victory" or "Defeat")
   label(p,"Score",state.receipt or "Unranked match",10,76,width-20,35,16,mint)
   btn(p,"Return","Main menu",17,148,width-34,49,leave,true)
  end
  hud.focus() c.focus(c.gui:GetAttribute("Guide"))
 end
 a.draw()
 task.spawn(function()
  while not closed do
   task.wait(state.waiting and 1.25 or .42)
   if closed then break end
   if clock and state.due and state.active==state.k then clock.Text=math.max(0,math.ceil(state.due-workspace:GetServerTimeNow())).." s" end
   if state.receipt=="Saving result…" or not state.winner and (state.waiting or state.active~=state.k or state.due or state.r.Opponents=="PvP") then send("Poll",state.rev) end
  end
 end)
 return a
end
