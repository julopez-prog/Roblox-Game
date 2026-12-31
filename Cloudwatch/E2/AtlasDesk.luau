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
 local cam=workspace.CurrentCamera
 local light=game:GetService("Lighting")
 local oldNear,oldFar=light.FogStart,light.FogEnd
 light.FogStart=510 light.FogEnd=800
 local pool={}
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
  if drift then drift:Disconnect() end
  light.FogStart=oldNear light.FogEnd=oldFar
  for _,bucket in pool do for _,m in bucket do m:Destroy() end end
  closed=true version+=1 root:Destroy() c.gui:SetAttribute("Match",nil)
  c.gui:SetAttribute("Turn",nil) c.gui:SetAttribute("Selected",nil)
  returnHome()
 end
 local function send(kind,order)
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
  notice=r.problem or ""
  if state.winner then
   ui="Result"
   if not prev.winner then Audio.cue(state.winner==state.k and "Reward" or "Ruin") end
  elseif kind=="Order" and not r.problem then
   if order.op=="March" then
    local attack=prev.units[key(order.j)]
    Audio.cue(attack and "Impact" or "Hoof")
    if not attack then selected=order.j center(selected) end
   elseif order.op=="End" then selected=nil Audio.cue("Latch")
   else Audio.cue("Reward") end
  elseif prev.active~=r.active and state.k==r.active then
   if not cx then ready() end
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
  if ui=="Study" or ui=="Leave" or ui=="Map" then ui="Board" a.draw() else leave() end
 end
 local function panel(w,h,name)
  local w0,h0=c.w,c.h
  local b=plate(base,"Panel",(w0-w)/2,(h0-h)/2,w,h)
  label(b,"Title",name,10,14,w-20,38,24,gold)
  return b
 end
 local function square(i)
  local moves=selected and state.options[key(selected)]
  if moves and moves[key(i)] then act("March",selected,i) return end
  selected=i notice="" a.draw()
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
   local nCells=snapshot.r.Size
   local x,y=F.xy(snapshot,i)
   local zone=snapshot.chart:byte(1+x//2+(y//2)*(nCells//2))-48
   local form=({"Scree","Fen","Meadow","Mesa","Dune","Basalt","Shoal"})[zone] or "Torrent"
   local q=prop(parent,form,place-v(0,.48,0),1,i%4*90)
   for _,p in q:GetChildren() do if p:IsA("BasePart") then
    p.Color=hex(zone==0 and "51718B" or "466081") p.CastShadow=false
   end end
   local mist=zone==0 or zone==7 or math.noise(x*.27,y*.22,2.8)>.025
   if mist and (x*5+y*3)%7<2 then
    local fog=prop(parent,"Mist",place+v(math.sin(i),-1.86+.41*math.sin(i*.33),math.cos(i)),1.26+.28*math.cos(i*.78),i%360)
    for _,p in fog:GetChildren() do if p:IsA("BasePart") then p.Transparency=.29 p.Color=hex("BDD5ED") end end
   elseif zone==1 then prop(parent,"Alpine",place-v(0,.63,0),.87,17*i) end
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
   model=Sky.place(parent,"Aureole",place+v(0,0,-.27),u and .69 or 1.06)
  elseif iso then
   local k=F.yards[iso.kind][2]
   local isYard=table.find({"Aurum","Facet","Bore","Arc","Timber"},k)
   model=Sky.place(parent,isYard and k..iso.level or k,place,u and .62 or .92)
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
  if model and owner and owner>0 then
   local hl=Instance.new("Highlight",model) hl.Adornee=model hl.DepthMode=Enum.HighlightDepthMode.Occluded
   hl.FillColor=hex(owner==side and "248BFF" or "C42D4B") hl.FillTransparency=.89
   hl.OutlineColor=hex(owner==side and "51B4FF" or "FF5356")
  end
  if u then
   local q=place+v(0,.17,(owner or iso) and 1.19 or 0)
   V.box(parent,q,v(2.32,.15,2.32),u.k==side and "128EEA" or "E23051")
   Sky.place(parent,F.types[u.kind][6],q,.94,side==u.k and 16 or 167)
  end
 end
 local zoom=0
 local function board(w,h)
  if not cx then ready() end
  local n=state.r.Size
  local half=math.clamp(4+zoom,3,c.pref.simple and 5 or 7)
  local span=half*2+1
  cx=math.clamp(cx,half,n-1-half) cy=math.clamp(cy,half,n-1-half)
  local viewHeight=math.min(h-185,w*.9)
  local unit=math.floor(viewHeight/span*.94)
  local to=base.AbsolutePosition+game.GuiService:GetGuiInset()+Vector2.new(w*.5,(h-65)*.5)*base.UIScale.Scale
  local pix=unit*base.UIScale.Scale
  local scr=cam.ViewportSize
  local focus=o+v(cx*4,0,cy*4)
  local d=scr.Y*2/(math.tan(math.rad(10))*pix)
  local pose=CFrame.lookAt(focus+v(d*.235,d*.795,d*.559),focus)
  local delta=to-scr/2
  cam.FieldOfView=20 cam.CFrame=pose*CFrame.new(-delta.X*4/pix,delta.Y*4/pix,0) cam.Focus=CFrame.new(focus)
  currents={}
  local pending={} local keep={} local moves=selected and state.options[key(selected)] or {}
  -- Request one continuous neighborhood around the camera, with a coarse
  -- fogged relief skirt. Never wrap a village in a fake coastline.
  local outer=half+math.clamp(math.ceil((w/unit-span)*.43),2,c.pref.simple and 2 or 5)
  for x=math.max(0,cx-outer),math.min(n-1,cx+outer) do for y=math.max(0,cy-outer),math.min(n-1,cy+outer) do
   local i=1+x+y*n local id=key(i) local pos=o+v(x*4,0,y*4)
   local u=state.units[id] local town=state.cities[id] local terrain,height=F.cell(state,i)
   pos+=v(0,altitude(terrain,height),0)
   if terrain=="River" or terrain=="Shallow" then table.insert(currents,{pos,select(7,F.cell(state,i))}) end
   local building=state.sites[id]
   local tag=table.concat({terrain or "?",tostring(town),u and u.k..u.kind or "",building and building.owner..building.level or ""},"/")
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
   if mid.X<0 or mid.X>w or mid.Y<62 or mid.Y>h-138 then continue end
   local width=unit*.77*d/p.Z
   local b=box(base,"Tile"..i,mid.X-width/2,mid.Y-width*.45,width,width*.9,nil,4,"TextButton")
   b.Text="" b.AutoButtonColor=false
   if moves[id] or selected==i then
    local col=selected==i and gold or moves[id]=="Move" and mint or "FF687B"
    c.edge(b,col,2) b.BackgroundColor3=hex(col) b.BackgroundTransparency=.79
   end
   b.Activated:Connect(function() if ui=="Board" then square(i) end end)
   if u or town or building and building.stock>0 and half<=5 and (building.kind=="Aurum" or building.kind=="Bore" or building.kind=="Timber" or building.kind=="Facet" or building.kind=="Farm" or building.kind=="Arc") then
    local owner=u and u.k or town or building.owner
    local txt=u and u.kind.." "..u.hp or building and "+"..building.stock.." "..(({diamonds="◆",stars="★"})[F.yards[building.kind][3]] or F.yards[building.kind][3]) or owner==0 and "Neutral" or owner==state.k and "Palace" or "Rival"
    local info=label(b,"Unit",txt,-6,building and -7 or -15,width+12,15,12,building and gold or white)
    info.BackgroundTransparency=.07 info.BackgroundColor3=hex(owner==0 and "514831" or owner==state.k and "07548C" or "9A2E43")
   end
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
  local header=plate(base,"Turn",8,3,w-16,54)
  local mine=state.active==state.k
  label(header,"Round",state.r.mode.."  ·  "..state.turn.."/"..state.r.Turns.."  ·  "..state.count.."/12 villages  ·  "..n.."×"..n,9,2,w-99,25,16,gold)
  label(header,"Balance",state.gold.." gold   "..state.wood.." wood   "..state.stone.." stone   "..state.diamonds.." ◆   "..state.metal.." metal   "..state.food.." food   "..state.stars.." ★",9,25,w-99,23,15,mint)
  clock=label(header,"Timer",mine and "Ready" or "Rivals",w-92,7,68,38,15,white)
  for _,t in {{"West","‹",7,h/2-33,-1,0},{"East","›",w-52,h/2-33,1,0},{"North","↑",w/2-22,61,0,-1},{"South","↓",w/2-22,h-179,0,1}} do
   btn(base,t[1],t[2],t[3],t[4],45,40,function() cx+=t[5]*half cy+=t[6]*half a.draw(t[1]) end)
  end
  for j,s in {"−","+"} do btn(base,"Zoom"..j,s,w-110+(j-1)*51,65,46,42,function() zoom=math.clamp(zoom+(j==1 and 1 or -1),-1,c.pref.simple and 1 or 3) a.draw() end) end
  local b=plate(base,"Orders",7,h-136,w-14,132)
  local ww=w-34
  local desc=state.r.Objective=="Defend" and (state.k==1 and "Hold your first keep" or "Seize the defender’s first keep") or "Capture every keep or lead at the limit"
  local id=key(selected) local u=state.units[id] local site=state.sites[id]
  if u then
   local stats=F.types[u.kind]
   desc=u.kind.." · "..u.hp.." HP · "..stats[2].." ATK · "..stats[3].." range · "..(u.k~=state.k and "Rival" or u.spent and "Acted" or "Ready")
  elseif state.cities[id] then desc=state.cities[id]==state.k and "Recruit here · ready next turn" or "Occupy with a troop to claim"
  elseif site then
   local output,amt=F.yield(site)
   desc=F.yards[site.kind][1].." · "..(site.owner~=state.k and "Take the palace first" or output and "Lv "..site.level.." · +"..amt.." "..output.."/turn" or site.kind=="Barracks" and "Train a troop" or "Heals adjacent troops +4")
  elseif selected then desc=F.cell(state,selected) or "Cloud cover · move closer" end
  label(b,"Info",notice~="" and notice or desc,12,3,ww,24,16,gold)
  label(b,"Report",mine and state.log or state.rival.." is moving",12,27,ww,19,13,mint)
  local function action(j,name,str,fn,hot)
   btn(b,name,str,10+ww*(j-1)/4,49,ww/4-5,36,fn,hot)
  end
  if mine and not u and site and site.owner==state.k and F.yards[site.kind][3] then
   action(1,"Collect",site.stock>0 and "Get "..site.stock.." "..F.yards[site.kind][3] or "Empty",site.stock>0 and function() act("Collect",selected) end or nil,site.stock>0)
   local yard=table.find({"Aurum","Bore","Timber","Facet","Arc"},site.kind)
   if yard and site.level<3 then
    local g,wood,stone=F.cost(site.level)
    action(2,"Upgrade","Upgrade "..g.." g",function() act("Upgrade",selected) end)
    if notice=="" then b.Report.Text="Upgrade · "..g.." gold, "..wood.." wood, "..stone.." stone"..(site.level==2 and ", 1 metal + 1 diamond" or "") end
   end
   action(3,"Ready","Troops",function() ready() a.draw() end)
  elseif mine and not u and (state.cities[id]==state.k or site and site.owner==state.k and site.kind=="Barracks") then
   for j,kind in {"Guard","Archer","Rider"} do action(j,kind,kind.." · "..F.types[kind][5],function() act("Recruit",selected,kind) end,true) end
  else
   action(1,"Ready","Next troop",function() ready() a.draw() end,true)
   action(2,"Home","Keep",function() center(state.home) selected=state.home a.draw() end)
   action(3,"Shelter",state.food>0 and "Heal · 1 food" or "Heal · 1 wood",mine and u and u.hp<F.types[u.kind][1] and u.k==state.k and not u.spent and function() act("Fortify",selected) end or nil)
  end
  action(4,"Map","World",function() ui="Map" a.draw() end)
  for i,t in {{"Leave","Exit",leave},{"Tech","Research",function() ui="Study" a.draw() end},{"End","End turn",mine and function() act("End") end or nil}} do
   btn(b,t[1],t[2],10+ww*(i-1)/3,90,ww/3-5,35,t[3],i==3 and mine)
  end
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
   c.focus(item or "Ready") return
  end
  local width=math.min(490,w-16)
  if ui=="Map" then
   local d=math.min(h-163,width-22)
   local p=panel(width,d+140,"12 villages  ·  "..state.r.Size.."×"..state.r.Size.."  ·  Tap to travel")
   local grid=box(p,"Grid",(width-d)/2,54,d,d,"10293C",nil,"TextButton") grid.Text=""
   local size=state.r.Size local cell=d/size
   -- A coarse relief chart is public. Unit positions, production and owners are private.
   local palette={"8798A6","284F4B","405C47","746249","8D795B","4C455E","235575"}
   for y=0,size/2-1 do
    local x=0
    while x<size/2 do
     local start=x local j=y*size/2+x+1 local b=state.chart:byte(j)
     repeat x+=1 until x>=size/2 or state.chart:byte(j+x-start)~=b
     if b~=48 then box(grid,"Relief",start*2*cell,y*2*cell,(x-start)*2*cell+.5,cell*2+.5,palette[b-48]) end
    end
   end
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
   local p=panel(width,384,"Research · "..state.stars.." stars")
   for i,t in {"Survey","Archery","Riding","Masonry"} do
    local hint=({"Vision +2","Train archers","Train riders","Guard keeps"})[i]
    btn(p,t,t.." · "..hint.."   /   "..(state.tech[t] and "Learned" or F.tech[t].." stars"),16,55+(i-1)*53,width-32,46,
     not state.tech[t] and state.k==state.active and function() act("Study",nil,t) end or nil)
   end
   label(p,"Need",notice~="" and notice or "Each keep earns a star each round.",10,272,width-20,26,15,gold)
   btn(p,"Back","Back",17,315,width-34,49,a.back)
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
  c.focus()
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
