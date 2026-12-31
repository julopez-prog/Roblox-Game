local M=require(script.Parent.Marchlands)
local B=require(script.Parent.VillageBook)
local V=require(script.Parent.Highlands)
local T=require(script.Parent.Reach)
local Stage=require(script.Parent.RangeStage)
local A=require(script.Parent.FieldArmy)
local S=require(script.Parent.Siege)
local D=require(script.Parent.Bastion)
local C={}
function C.menu(ui,advice,nav,cmd,add,icon)
 local p,s=ui.page,ui.s
 local r=s.route local g=r.region local h=g.iris local c=r.cart local u=g.scout
 local function tab(page,title,desc,key) nav(page,title,desc) icon(key) end
 local function act(op,name,desc,detail,key) cmd(op,name,desc,detail) icon(key) end
 local status="Empty cart"
 if c then
  local eta=math.max(0,c.due-s.turn)
  status="#"..c.id.." · "..c.qty.." "..(c.material or "wood").." · "..(M.blocked(r) or (eta==0 and "Free space" or (c.port and "Port " or "Road ")..B.time(eta)))
 end
 local a,b=M.price(g)
 local function backHome()
  add("ReturnHome","Battlefield",s.village,function() ui:root("Lesson") end) icon("Aureole")
 end
 if p=="Crossing" then
  advice("Iris → "..s.village.." · T"..s.turn,"Iris "..r.stock.."/12 · Home "..s.wood.."/24 wood. "..status)
  if not r.open then act("MendRoad","Repair bridge","2 stone","Spend 2 stone here to reconnect Iris. Due cargo enters open stores.","Starbridge")
  elseif not c then
   local n=M.load(s)
   act("SendTimber","Send timber",n.." wood","Move "..n.." wood in one turn. Iris keeps "..g.reserve.." for local use.","Timber2")
  elseif not c.port and c.due>s.turn then act("CloseRoad","Simulate raid","Break bridge","Close the road and strand the cart until repair or detour.","Starbridge")
  else tab("Ship","Shipment",status,"Market") end
  if c and M.blocked(r) and not c.port then act("UsePort","Port detour","+2 turns","Reserve the berth. The existing cargo stays in the same cart.","Waylight")
  else tab("Port","Port",g.port and "Open" or "Closed","Wharf") end
  tab("Iris","Iris village","Lv. "..h.level.." · "..h.work,"Haven2")
  tab("Boundary","East gate",g.gate and "Open" or "Closed","Aureole")
  tab("Region","Economy","Bank & lines","MintHall")
  tab("Patrol","Explore","Dawn · "..u.moves.."/2","SunwardGuard")
 elseif p=="Region" then
  advice("Regional economy","Market +"..M.market(s).." gold/turn. Bank gold, diamonds or Mythos. Materials travel by cart.")
  tab("Vaults","Treasury",s.tech.Banking and g.bank.gold.." gold" or "Banking","MintHall")
  tab("Lines","Machines",s.auto and "Powered" or "Manual","Arc2")
  tab("Schedule","Dispatch",g.auto and "Standing" or "Manual","Timber2")
  tab("Ship","Shipments",c and "In transit" or "Receipts","LogCart")
  tab("Research","Research","Tech tree","Waylight")
  tab("Ledger","Home stores","Inventory","Granary")
 elseif p=="Ship" then
  advice("Shipment ledger",status..". "..g.last..". Gate spent "..g.consumed.." wood.")
  if c then
   if not M.blocked(r) and c.due<=s.turn then cmd("UnloadCart","Unload cart",c.qty.." "..(c.material or "wood"),"Transfer the full load into local stores.") end
   add("Follow","Follow cart",ui.follow and "Following" or "Center map",function() ui.follow=true ui:draw() end)
  end
  tab("Crossing","Road",r.open and "Open" or "Repair","Starbridge")
  tab("Boundary","East gate",g.gate and "Open" or "Closed","Aureole")
  tab("Port","Docks",g.port and "Open" or "Closed","Waylight")
 elseif p=="Iris" then
  advice("Iris · Lv. "..h.level.." · "..h.pop.." people",h.gold.." gold · "..h.stone.." stone · "..h.food.." food · "..r.stock.." wood. "..h.work.." +"..((h.level+h.pop-2)*(h.work=="Farm" and 2 or 1)).."/turn.")
  for j,k in {"Timber","Stone","Farm","Gold"} do
   act("CrewIris:"..k,k,h.work==k and "Active" or "Assign crew","Move the local crew to "..k..". Production changes next turn.",({"Timber2","Bore2","TerraceFarm","Aurum1"})[j])
  end
  act("ImproveIris","Upgrade yard",a.." local + "..b.." bank","Pay "..a.." Iris gold and "..b.." bank gold for +1 base production.","Haven2")
  act("FeedIris","Grow Iris","4 Iris food","Spend 4 local food to add a resident and raise output.","TerraceFarm")
 elseif p=="Boundary" then
  advice("East gate · T"..s.turn,(g.consumed>0 and "Reinforced" or s.wood.." of 10 wood here")..". "..status..". "..(g.gate and "Road entry open." or "Sea detour available."))
  act("ToggleGate",g.gate and "Close gate" or "Open gate","No turn cost","Road arrivals require a bridge and open gate. Port cargo bypasses the gate.","Palisade")
  if g.consumed==0 then act("RestoreGate","Reinforce","10 wood","Spend ten wood once to reinforce the gate and restore up to 4 keep HP.","Aureole") end
  tab("Ship","Cart",status,"Market") tab("Crossing","Road",r.open and "Open" or "Repair","Starbridge")
  backHome()
 elseif p=="Vaults" then
  local key=ui.currency or "gold" local side=ui.branch or "Home"
  local name=key=="diamonds" and "diamond" or key
  advice("Bank · "..name,"Home "..s[key].." · Iris "..h[key].." · Bank "..g.bank[key]..". "..(s.tech.Banking and "Transfer from "..side.."." or "Research Banking first."))
  add("Currency","Currency",name,function() ui.currency=({gold="diamonds",diamonds="mythos",mythos="gold"})[key] ui:draw() end) icon("Lode")
  add("Branch","Branch",side,function() ui.branch=side=="Iris" and "Home" or "Iris" ui:draw() end) icon("Haven2")
  for _,op in {"Deposit","Withdraw"} do
   cmd(op..":"..key..":"..side,op,"1 "..name,op.." 1 "..name.." at "..side..".")
   if key=="gold" and side=="Home" then cmd(op..":gold:Eight",op.." 8","Home gold",op.." 8 gold at home.") end
  end
 elseif p=="Schedule" then
  advice("Standing dispatch","Keep "..g.reserve.." of "..r.stock.." wood. Request 6 · cart 8 · room "..M.room(s,"wood")..". Next load "..M.load(s)..".")
  act("Standing",g.auto and "Stop dispatch" or "Auto send","Dispatch","Send spare wood after production when the crossing is clear and the cart is free.","Starbridge")
  act("Reserve","Local reserve",g.reserve.." → "..(g.reserve==6 and 10 or 6),"Set aside "..(g.reserve==6 and 10 or 6).." wood for Iris before exporting.","Timber2")
  tab("Ship","Last receipt",status,"Market") tab("Research","Research","Dispatch","Waylight")
 elseif p=="Lines" then
  advice("Production lines",g.halt and g.halt~="" and "Last turn · "..g.halt:match("^[^/]+") or "One cycle per site. Manual work takes priority. Lines pause if storage fills.")
  act("SwitchGrid",s.auto and "Power off" or "Power on","Workshop","Power affects connected machines only. Workers remain available when stopped.","Arc2")
  for j,key in {"wood","stone","metal"} do
   local d=M.lines[key] local why=M.reason(s,key)
   act("Machine:"..key,d[1]..(g.lines[key] and " · on" or " · off"),why or "+"..d[2].." "..key,(g.lines[key] and "Return to manual. " or "Connect to power. ")..(why or "Yield "..d[2].." "..key.." per turn."),({"Timber2","Bore2","Arc2"})[j])
  end
  tab("Research","Research","Power & tools","Waylight") tab("Build","Construction","Production sites","Granary")
 elseif p=="Port" then
  advice("Iris harbor",u.voyage and (u.voyage.waiting or "Dawn aboard. Wait for a clear landing or return.") or status..". Sea freight takes 3 turns.")
  act("TogglePort",g.port and "Close port" or "Open port","Both docks","A closed dock holds sea arrivals. An occupied berth cannot be double booked.","Waylight")
  act("SendStone","Send stone",h.stone.." at Iris","Ship up to 4 stone to free home storage.","Bore2")
  act("SendFood","Send food",h.food.." at Iris","Ship up to 4 food to the home granary.","TerraceFarm")
  if u.voyage then cmd("ReturnShip","Return","Next turn","Return to the original dock.")
  else act("Sail","Sail with Dawn","2 movement","Start at either village. Land next turn. Move the following turn.","SunwardGuard") end
  tab("Crossing","Road","Bridge status","Starbridge")
 elseif p=="Patrol" then
  advice("Dawn · "..u.hp.." HP · T"..s.turn,u.voyage and (u.voyage.waiting or "Aboard until turn "..u.voyage.due..". Check the port.") or "Moves "..u.moves.."/2 · Attack "..(u.attack and "ready" or "used")..". Roads cost 1, trails 2. Watch ruins north of home.")
  for _,d in {"North","South","West","East"} do
   local op="MoveScout:"..d
   local _,why=require(script.Parent.VillageWorld).preview(s,op)
   cmd(op,d,why and (u.moves==0 and "Next turn" or "See route") or "Move","Travel "..d:lower().." and reveal nearby terrain.")
  end
  tab("Survey","Scout report",g.patrol and "Rival sighted" or "Visibility","Waylight")
  tab("Port","Sail","Port travel","Starbridge")
 elseif p=="Survey" then
  local n=0 for _,v in g.map do if v[3]>0 then n+=1 end end
  advice("Survey · "..g.size.." × "..g.size,n.." remembered tiles · dim terrain is last seen. "..(g.find and "Ruins claimed." or "Ruins 2 north of home. Light 2 south of Iris."))
  if g.lit~=nil then cmd("Light",g.lit and "Darken light" or "Relight","Coastal sight","Switch lighthouse coverage.") end
  if g.patrol then cmd("Volley","Drive off rival","Range 2","Spend your attack to clear the pass.") end
  tab("Patrol","Dawn","Move scout","SunwardGuard")
  tab("Crossing","Road","Return to trade","Starbridge")
 end
end
local v=Vector3.new
local color=Color3.fromHex
local function make(p,k,id)
 local o=Instance.new(k) o.Name=id o.Parent=p return o
end
function C.draw(marks,ui,button,board)
 local s=ui.s local r=s.route local g=r.region local p=g.scout
 local pane=make(marks,"Frame","IrisRoad")
 pane.Size=UDim2.fromScale(1,1) pane.Active=true pane.BackgroundTransparency=1
 -- Put this region on the same ocean, out of range of the tactical island.
 local origin=v(256,0,0)
 local m=Instance.new("Model") m.Name="Regional terrain" m.WorldPivot=CFrame.new()
 local owned={Aureole=true,Granary=true,MintHall=true,Wharf=true,TerraceFarm=true,Market=true,TimberMill=true,Haven1=true,Haven2=true,Haven3=true,Aurum1=true,Bore1=true}
 local c=s.corps
 local field=A.views[ui.page] or ui.page=="Confirm" and ui.quote and A.ops[ui.quote.op:split(":")[1]]
 local siege=S.views[ui.page] or ui.page=="Confirm" and ui.quote and S.ops[ui.quote.op:split(":")[1]]
 local selected=c and c.men[ui.soldier or ""]
 local scout=ui.page=="Patrol" or ui.page=="Survey"
 local cx,cy=siege and 2 or 0,0
 if scout then cx=p.x cy=p.y end
 if field and selected and selected.state=="active" and (ui.page=="Company" or ui.page=="March" or ui.page=="Forecast") then cx=selected.x cy=selected.y end
 local center=v(cx*4,0,cy*4)
 local function put(key,pos,size,angle)
  local model=V.place(m,key,pos,T.colors[1],math.rad(angle or 0),"Focus")
  model:ScaleTo(size or 1)
  Stage.finish(model,key)
  if owned[key] then
   local line=make(model,"Highlight","Sovereignty")
   line.Adornee=model line.DepthMode=Enum.HighlightDepthMode.Occluded
   line.FillColor=color("1878DE") line.FillTransparency=.88 line.OutlineColor=color("44ADFF")
  end
  return model
 end
 local function box(pos,w,h,d,col)
  return V.box(m,pos,v(w,h,d),col)
 end
 local lite=ui.pref.simple
 for j=1,32 do
  local a=j*math.pi/16
  local edge=center+v(math.sin(a)*17.7,-4.44+.55*math.sin(j*1.88),math.cos(a)*14.3)
  if not lite or j%2==0 then put("Mist",edge,1.3+.28*math.sin(j*4),j*11) end
 end
 for x=cx-4,cx+4 do for y=cy-3,cy+3 do
  local pos=v(x*4,0,y*4)
  local t=g.map[x..","..y]
  if siege and y==-3 and x~=0 then t=nil end
  if siege and x>=3 and math.abs(y)<=2 then t={"Grass",2,0,(x+y+3)%4} end
  if not t then
   local bias=math.noise(x*.63,y*.68)
   if y==cy-3 and x~=0 or x==cx-4 and y<=cy then
    put("Alpine",pos+v(.54*bias,-1.36+bias,.27*bias),1.33+.4*math.sin(x*3+y*1.67),x*81+y*33)
   elseif scout then put("Mist",pos+v(0,-2.7+bias,0),.89+bias*.25,x*47) end
   continue
  end
  local k,h,age,rot=table.unpack(t)
  local wet=k=="Span" or k=="Ford" or k=="River" or k=="Sea"
  local west=x<0 and x>=-4 and math.abs(y)<=2
  local terrace=west and (x<=-3 and .32 or x==-2 and .14 or 0) or 0
  local z=wet and -.28 or (h-2)*.28+terrace
  pos+=v(0,z,0)
  local ground=put(wet and "Torrent" or (k=="Dunes" or west and (x<=-2 or y<=-1)) and "Mesa" or k=="Marsh" and "Fen" or "Meadow",pos,1,rot*90)
  if age>0 then
   for _,part in ground:GetChildren() do
    if part:IsA("BasePart") then part.Color=color("75899F") end
   end
   if k=="Ridge" then put("Alpine",pos,.7) elseif k=="Grove" then put("Forestbank",pos,.66) end
   continue
  end
  if wet then
   for j=1,4 do
    local f=box(pos+v(1.55*math.cos(y+j),.115,j*.77-1.98),.44+.29*math.sin(j+y),.021,.052,"BAE5DE")
    f.Name="Ripple"
   end
  elseif not lite and k~="Road" then
   put((k=="Dunes" or west) and "Goldgrass" or "Rushes",pos+v(0,.032,0),.89,rot*90)
  end
  if siege and x>=3 then
   if x==6 or y==-2 and x>=5 then put("Forestbank",pos,.84,rot*90) end
  elseif c and y==-2 and x==1 then put("Barracks",pos,.84)
  elseif c and y==-2 and x==3 and c.post>0 then put("Outpost",pos,.66+c.post*.1)
  elseif c and y==2 and x==2 and c.ward>0 then
   if not (siege and s.siege and s.siege.fused) then put(c.broken and "BayClosed" or A.beds(c)>0 and "BayActive" or "Infirmary",pos,.88) end
  elseif c and y==2 and x==3 and c.air then put("Kestrel",pos,.85)
  elseif c and y==2 and x==-3 and c.tower then put("SignalTower",pos,.85)
  elseif c and y==-2 and x==-1 and s.rail then put("RailBattery",pos,.78,90)
  elseif k=="Span" then
   if r.open then put("Starbridge",pos+v(0,.5,0),1,90)
   else for _,j in {-1,1} do box(pos+v(j*1.61,.49,0),.68,.35,1.75,"A0603F") end end
  elseif k=="Road" then
   for j=-2,2 do
    local tile=box(pos+v(j*.8,.09,.064*math.sin(j+x)),.79,.13,1.65+.14*math.sin(j),j%2==0 and "B59D79" or "AC926C")
    tile.Material=Enum.Material.Cobblestone
   end
   if x==1 and not g.gate then put("Palisade",pos,.83,90) end
  elseif k=="Iris" then put("Haven"..g.iris.level,pos)
  elseif k=="Home" then put("Aureole",pos,1.1)
  elseif k=="Ruin" then put(g.find and "WreckMarket" or "Outpost",pos,.74)
  elseif k=="Light" then put("Waylight",pos,.79)
  elseif k=="Ridge" then put("Alpine",pos,1,rot*90)
  elseif k=="Gold" then put("Aurum1",pos,.8)
  elseif k=="Stone" then put("Bore1",pos,.75)
  elseif k=="Grove" then put("Forestbank",pos,1,rot*90)
  elseif k=="Marsh" then put("Rushes",pos,.8)
  elseif k=="Ford" then
   if s.turn%4~=0 then for j=-1,1 do box(pos+v(j*1.3,.38,0),1,.32,1,"B5B5A4") end end
  elseif k=="Dock" then
   put("Wharf",pos-v(x*1.45,0,0),.88,90*x)
   if not g.port then put("Palisade",pos+v(x,0,0),.63,90) end
  elseif x==2 and y==-1 then put("MintHall",pos,.87)
  elseif x==-2 and y==-1 then put("TimberMill",pos,.93)
  elseif x==-2 and y==1 then put("TerraceFarm",pos,.97)
  elseif x==2 and y==1 then put("Market",pos,.8)
  elseif x==1 and y==2 then put("Granary",pos,.94)
  elseif not wet and k~="Marsh" and (x+y)%3==1 then put("Forestbank",pos,.55,rot*90) end
 end end
 local cart=v(-4,.55,r.cart and r.cart.port and 4 or 0)
 if r.cart then
  if (r.cart.material or "wood")=="wood" then put("LogCart",cart-v(0,.42,0),.82,90)
  else box(cart,1.85,.86,1.34,r.cart.material=="stone" and "A7C8DC" or "FFCE74") end
 end
 local unit=p.voyage and v(0,.35,4) or v(p.x*4+.78,.32,p.y*4+1)
 if p.voyage then box(unit-v(0,.22,0),2.2,.48,1.4,"925337") end
 if not siege and (scout or p.x~=2 or p.y~=0) then put("SunwardGuard",unit,.87) end
 if g.patrol then V.place(m,"SunwardGuard",v(g.patrol.x*4,.35,g.patrol.y*4),T.colors[4],0,"Focus") end
 local pins={}
 local function mark(id,title,page,pos)
  local o=button(marks,id,title,function()
   if id:match("^Field%d") then ui.soldier=id:sub(6) end
   if page=="Ship" then ui.follow=true end
   if page=="Boundary" then ui.follow=false end
   ui:go(page)
  end)
  o.TextSize=12 o.AnchorPoint=Vector2.new(.5,.5) o.Size=UDim2.fromOffset(id=="WestPort" and 53 or id=="Harbor" and 54 or 68,25)
  o.BackgroundColor3=color("10365B")
  table.insert(pins,{o,pos}) return o
 end
 if siege then D.draw(ui,put,box,mark)
 elseif c then
  local function actor(u,enemy)
   if math.abs(cx-u.x)>4 or math.abs(cy-u.y)>3 then return end
   local pos=v(u.x*4,.5,u.y*4)
   if u.x==2 or u.x==-2 or u.y~=0 then pos+=v(.8,0,1.28) end
   local key=A.roles[u.role][9]
   local model=V.place(m,key,pos,T.colors[enemy and 4 or 1],math.rad(enemy and -90 or 90),"Focus")
   model:ScaleTo(.78) Stage.finish(model,key)
   local line=make(model,"Highlight","Field colors")
   line.Adornee=model line.FillTransparency=.8 line.OutlineColor=color(enemy and "FB6856" or "43CAFF") line.FillColor=line.OutlineColor
   if field and ui.page~="Confirm" then
    local pin=mark(enemy and "Enemy" or "Field"..u.id,(enemy and "Rival" or "#"..u.id).." · "..u.hp,enemy and "Forecast" or "Company",pos+v(0,2.65,0))
    if enemy then pin.BackgroundColor3=color("902D38") end
   end
  end
  for _,u in c.men do if u.state=="active" then actor(u,false) end end
  if c.foe then actor(c.foe,true) end
  if c.foe and c.foe.sortie then
   for x=-2,2 do box(v(x*4,.47,0),3.4,.075,.25,"FF6F45") end
   if field and ui.page~="Confirm" then mark("AirAlert","Air T"..c.foe.sortie,"Forecast",v(0,2,-1.55)) end
  end
  if c.charge then
   for x=c.charge.x,2 do box(v(x*4,.43,0),3.55,.055,.21,"FF733D") end
   if field and ui.page~="Confirm" then mark("RailAlert",s.auto and "Rail T"..c.charge.due or "Rail off","Airpower",v(0,2,-1.55)) end
  end
  if field and ui.page~="Confirm" then
   mark("ArmyBase","Base","Enlist",v(4,3.6,-8))
   mark("FieldPost",c.post>0 and "Post "..c.post or "Outpost","Fortify",v(12,3.6,-8))
   local n,limit,w=A.beds(c)
   mark("WardBadge",w>0 and w.." urgent" or n.."/"..limit.." beds","Hospital",v(8,3.2,8))
  end
 end
 if not siege and not field and not scout and ui.page~="Confirm" then
  mark("WestPort","Iris","Iris",v(-8,4.4,-.45))
  mark("EastGate",g.gate and "East gate" or "Shut gate","Boundary",v(8,5.1,-.65))
  if r.cart then mark("Cart","Cart #"..r.cart.id,"Ship",cart+v(1,2.55,-.6)) end
  mark("Harbor","Port","Port",v(-.2,0,8.7))
 end
 local mode=siege and "siege" or field and "army" or scout and "scout" or "road"
 ui.cameras=ui.cameras or {}
 local q=ui.cameras[mode] or {x=0,y=0,zoom=1}
 ui.cameras[mode]=q
 m:PivotTo(CFrame.new(origin-center))
 m.Parent=board.scene board.chart=m
 local function fit()
  if board.chart~=m then return end
  local size=pane.AbsoluteSize
  if size.Y<1 or size.X<1 then return end
  local focus=(ui.follow and r.cart and not siege and not scout and not field) and cart or center+v(q.x,0,q.y)
  board.chartFocus=origin-center+focus-v(0,1.12,0)
  board.chartScale=q.zoom
  board:layout()
  for _,pair in pins do
   local o,pos=table.unpack(pair)
   local screen=board:screen(origin-center+pos)
   local x,y=screen.X,screen.Y
   o.Visible=x>=43 and x<=size.X-43 and y>=23 and y<=size.Y-20
   o.Position=UDim2.fromOffset(x,y)
  end
 end
 fit()
 if ui.gateHit and siege and not ui.pref.still and not lite then
  local hit=board:screen(origin-center+v(14,1,0))
  if hit.X>0 and hit.Y>0 and hit.X<pane.AbsoluteSize.X and hit.Y<pane.AbsoluteSize.Y then D.burst(m,box,false) end
 end
 ui.gateHit=nil
 pane:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
 local drag,last
 pane.InputBegan:Connect(function(o)
  if o.UserInputType==Enum.UserInputType.MouseButton1 or o.UserInputType==Enum.UserInputType.Touch then drag=o last=o.Position end
 end)
 pane.InputEnded:Connect(function(o) if o==drag then drag=nil end end)
 pane.InputChanged:Connect(function(o)
  if drag and (o==drag or o.UserInputType==Enum.UserInputType.MouseMovement) then
   local delta=o.Position-last last=o.Position
   ui.follow=false
   local ratio=30/math.max(1,pane.AbsoluteSize.Y)/q.zoom
   q.x=math.clamp(q.x-delta.X*ratio,-9,9) q.y=math.clamp(q.y-delta.Y*ratio,-6,6) fit()
  end
 end)
 ui.chartZoom=function(f) q.zoom=math.clamp(q.zoom*f,.85,1.65) fit() end
end
return C
