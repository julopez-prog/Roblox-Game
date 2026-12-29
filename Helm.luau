local playerGui=game.Players.LocalPlayer:WaitForChild("PlayerGui")
if not playerGui:GetAttribute("Naval") then playerGui:GetAttributeChangedSignal("Naval"):Wait() end
local rs=game:GetService("ReplicatedStorage")
local input=game:GetService("UserInputService")
local player=game.Players.LocalPlayer
local G=require(rs:WaitForChild("Voyage"))
local C=require(rs:WaitForChild("Chart"))
local remote=rs:WaitForChild("HarborOrders")
local s=remote:InvokeServer()
game:GetService("GuiService").TouchControlsEnabled=false
local board=C.build(s)
local gui=Instance.new("ScreenGui")
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
gui.Name="TidewatchHUD" gui.ResetOnSpawn=false gui.DisplayOrder=10
gui.Parent=player:WaitForChild("PlayerGui")
-- Board targets and command buttons share the same safe-area coordinates.
local cam=workspace.CurrentCamera
local ring=require(rs:WaitForChild("HarborMedia"))(gui)
local audio=gui.Audio
local hex=Color3.fromHex
local navy,panel,edge,cream,muted=hex("081F32"),hex("102E44"),hex("29516A"),hex("FFF4DD"),hex("AFCCD5")
local mint,coral,gold=hex("43E6C5"),hex("FF8270"),hex("FFC566")
local colors={[0]=gold,mint,coral}
local names={"Kestrel","Marlin","Osprey"}
local sites={68,136,189}
local function coord(id)
 return string.char(65+(id-1)%16)..math.ceil(id/16)
end
local function rect(o,x,y,w,h)
 o.Position=UDim2.fromOffset(math.round(x),math.round(y))
 o.Size=UDim2.fromOffset(math.round(w),math.round(h))
end
local function box(parent,name,str,bg,fg,size,active)
 local b=Instance.new(active and "TextButton" or "TextLabel")
 b.Name=name b.Text=str b.Font=Enum.Font.GothamBold b.TextWrapped=true
 b.TextColor3=fg b.TextSize=size b.BorderSizePixel=0
 if bg then
  b.BackgroundColor3=bg
  Instance.new("UICorner",b).CornerRadius=UDim.new(0,9)
 else b.BackgroundTransparency=1 end
 b.Parent=parent
 return b
end
local function outline(b,c)
 local u=Instance.new("UIStroke")
 u.ApplyStrokeMode=Enum.ApplyStrokeMode.Border u.Color=c u.Thickness=1.4 u.Parent=b
 return u
end
local function button(name,str,bg,fg)
 return box(gui,name,str,bg or panel,fg or cream,14,true)
end
local function label(name,str,fg)
 return box(gui,name,str,nil,fg or cream,14)
end
local sea=button("Sea","")
sea.BackgroundTransparency=1 sea.AutoButtonColor=false sea.ZIndex=-1
sea.Size=UDim2.fromScale(1,1)
local head=box(gui,"Round","",navy,cream,16)
local score=box(gui,"Signals","",navy,mint,16)
local info=box(gui,"Orders","",navy,cream,15)
local action=button("Action","",mint,navy)
local endTurn=button("EndTurn","END TURN",gold,navy)
local focus=button("Focus","Zoom in")
local mode=button("Mode","")
local motion=board:GetAttribute("Quality")=="high"
local fx=button("Blur","Zoom FX",panel,muted)
fx.Visible=motion
local help=button("Help","How to play",panel,gold)
audio.BackgroundColor3=panel audio.TextColor3=muted
for _,b in {mode,help,focus,audio} do outline(b,edge) end
local fleetTitle=label("FleetTitle","YOUR FLEET",mint)
local objective=label("Objective","BEACONS",gold)
local goal=label("Goal","",muted)
local fleet,markers,pins={},{},{}
for i,name in names do
 local b=button("Ship"..i,"")
 local tag=box(b,"Key",tostring(i),mint,navy,15)
 local title=box(b,"Nameplate",name,nil,cream,16)
 local status=box(b,"Status","",nil,muted,12)
 local bar=box(b,"Track","",edge,cream,1)
 local fill=box(bar,"Health","",mint,cream,1)
 title.TextXAlignment=Enum.TextXAlignment.Left
 status.TextXAlignment=Enum.TextXAlignment.Left
 fleet[i]={card=b,tag=tag,title=title,status=status,bar=bar,fill=fill,line=outline(b,edge)}
 markers[i]=button("Beacon"..i,"",navy,gold)
 outline(markers[i],edge)
 pins[i]=button("Site"..i,coord(sites[i]),navy,gold)
 pins[i].TextSize=11
end
local modal=button("Guide","",navy,cream)
modal.Visible=false modal.ZIndex=20
local shade=button("Shade","",navy)
shade.BackgroundTransparency=.4 shade.ZIndex=19 shade.Size=UDim2.fromScale(1,1)
shade.Visible=false
modal:GetPropertyChangedSignal("Visible"):Connect(function() shade.Visible=modal.Visible end)
shade.Activated:Connect(function() modal.Visible=false end)
outline(modal,gold)
local guideTitle=box(modal,"Title","CAPTAIN'S GUIDE",nil,gold,18)
local guideText=box(modal,"Instructions","",nil,cream,14)
local dismiss=box(modal,"Close","BACK TO THE BOARD",mint,navy,13)
guideText.TextXAlignment=Enum.TextXAlignment.Left
guideText.Text="1   Select a mint ship or its fleet card. Keys 1–3 also work.\n\n2   Tap a mint dot to sail up to 3 spaces. The gold dot is a suggestion. Islands block routes. Reefs close at high tide.\n\n3   Stop on a lighthouse. Next turn, choose LIGHT to claim it.\n\n4   Tap an adjacent enemy to preview, then FIRE. You can shoot after sailing.\n\n5   End Turn lets coral act. Most beacons after 30 turns wins. HP breaks ties. Sprint needs 2 beacons for 3 high tides."
local destination
local selected,pending,close,busy=nil,nil,false,false
local options,targets={},{}
local suggested,notice
local compact,portrait=false,false
local redraw,choose,order,send
local cache,revision={},-1
local function moves(k)
 if revision~=s.rev then cache={} revision=s.rev end
 if not cache[k] then cache[k]=G.options(s,k) end
 return cache[k]
end
local function ready(k)
 return next(moves(k))~=nil
end
local function nextShip()
 for k=1,3 do if moves(k)[s.fleet[k].tile]=="Light" then return k end end
 for i=1,3 do
  local k=((selected or 0)+i-1)%3+1
  if ready(k) then return k end
 end
end
-- Prefer capture and combat. A suggested sail is only a shortcut to a legal tile.
local function recommend()
 local best,cost=nil,math.huge
 for id,op in options do
  local c=op=="Light" and -2 or op=="Fire" and -1 or 999
  if op=="Sail" then
   local a=s.tiles[id]
   for _,site in sites do
    local b=s.tiles[site]
    if site==destination or (not destination and b.owner~=1) then c=math.min(c,math.abs(a.x-b.x)+math.abs(a.y-b.y)) end
   end
  end
  if c<cost or (c==cost and id<best) then best,cost=id,c end
 end
 return best
end
local function layout()
 local w,h=gui.AbsoluteSize.X,gui.AbsoluteSize.Y
 if w<100 or h<100 then return end
 portrait=w<h*.94 or w<540
 compact=h<510 or w<900
 local gap=compact and 5 or 10
 local side=portrait and 0 or math.clamp(math.floor(w*.18),112,208)
 local top=compact and 34 or 50
 local bottom=compact and 46 or 66
 local wide=w-2*gap
 local mid=math.floor(w/2)
 local headerW=math.min(mid-gap*2,compact and 206 or 278)
 rect(head,mid-headerW-3,3,headerW,top-5)
 rect(score,mid+3,3,headerW,top-5)
 head.TextSize=compact and 12 or 16 score.TextSize=head.TextSize
 local inset=gap
 local bw=portrait and (wide-gap*2)/3 or side-gap*2
 local ch=portrait and 53 or math.clamp((h-top-bottom-(compact and 110 or 165))/3,31,82)
 local row=portrait and top+4 or math.max(top+4,(h-ch*3-gap*2)/2-(compact and 42 or 62))
 rect(fleetTitle,inset,row-30,bw,23)
 fleetTitle.Visible=not portrait and row>=top+25
 for i,f in fleet do
  rect(f.card,portrait and gap+(i-1)*(bw+gap) or inset,portrait and row or row+(i-1)*(ch+gap),bw,ch)
  local icon=bw>147 and 32 or 0
  f.tag.Visible=icon>0
  rect(f.tag,8,(ch-32)/2,32,32)
  local left=icon>0 and 49 or 7
  rect(f.title,left,ch*.12,bw-left-3,ch*.34)
  rect(f.status,left,ch*.46,bw-left-3,ch*.32)
  f.title.TextSize=compact and 13 or 16 f.status.TextSize=bw<145 and 10 or 12
  f.title.Text=(icon==0 and i.."  " or "")..names[i]
  rect(f.bar,7,ch-7,bw-14,4)
 end
 local right=w-side+gap
 local bh=compact and math.clamp((h-200)/3,28,34) or 44
 local by=math.max(top+18,h/2-bh*2.5-gap*2-(compact and 12 or 24))
 local showSites=not portrait and h>=310
 objective.Visible=showSites goal.Visible=not portrait and h>=530
 rect(objective,right,by-26,bw,22)
 rect(goal,right,by+3*(bh+gap),bw,52)
 for i,b in markers do
  b.Visible=showSites b.TextSize=compact and 12 or 14
  rect(b,right,by+(bh+gap)*(i-1),bw,bh)
 end
 local controls=portrait and top+ch+9 or h-bottom-bh*2-gap*2
 for i,b in {mode,help,focus,audio} do
  b.TextSize=compact and 11 or 14
  if portrait then
   local cw=(wide-gap*3)/4
   rect(b,gap+(i-1)*(cw+gap),controls,cw,35)
  else
   local start=i<=2 and math.min(row+3*(ch+gap)+gap,h-bottom-bh*2-gap*2) or controls
   rect(b,i<=2 and inset or right,start+((i-1)%2)*(bh+gap),bw,bh)
  end
 end
 local ew=portrait and wide*.4 or math.clamp(w*.15,102,170)
 local aw=portrait and wide-ew-gap or math.clamp(w*.2,126,215)
 rect(endTurn,w-gap-ew,h-bottom,ew,bottom-gap)
 rect(action,w-gap*2-ew-aw,h-bottom,aw,bottom-gap)
 rect(info,gap,portrait and h-bottom-53 or h-bottom,portrait and wide or wide-aw-ew-gap*2,portrait and 48 or bottom-gap)
 info.TextSize=compact and 12 or 15
 action.TextSize=compact and 12 or 15 endTurn.TextSize=action.TextSize
 local mw,mh=math.min(w-14,490),math.min(h-10,440)
 rect(modal,(w-mw)/2,(h-mh)/2,mw,mh)
 rect(guideTitle,0,4,mw,30)
 rect(guideText,16,34,mw-32,mh-82)
 guideText.TextScaled=true
 if not guideText:FindFirstChildOfClass("UITextSizeConstraint") then Instance.new("UITextSizeConstraint",guideText).MaxTextSize=16 end
 rect(dismiss,12,mh-45,mw-24,36)
 local upper=portrait and controls+40 or top
 local lower=h-bottom-(portrait and 55 or 0)
 local vp=cam.ViewportSize
 local pixels=vp.Y/(2*math.tan(math.rad(13)))
 local dist=math.max(75/math.max(100,w-side*2),68/math.max(100,lower-upper))*pixels
 local target=Vector3.new(100,20,0)
 if close and selected then target=C.pos(s.fleet[selected].tile) end
 dist*=close and (compact and .44 or .56) or 1
 local base=CFrame.lookAt(target+Vector3.new(0,.89,.46).Unit*dist,target)
 cam.CameraType=Enum.CameraType.Scriptable cam.FieldOfView=26
 cam.CFrame=base
 local center=cam:WorldToScreenPoint(target)
 cam.CFrame=base*CFrame.new((center.X-mid)*dist/pixels,((upper+lower)/2-center.Y)*dist/pixels,0)
 cam.Focus=CFrame.new(target)
 fx.Visible=board:GetAttribute("Quality")=="high" and not portrait
 rect(fx,right,top+4,bw,32)
 fx.Text=motion and "Zoom blur   /   On" or "Zoom blur   /   Off"
 C.focus(board,(cam.CFrame.Position-(selected and C.pos(s.fleet[selected].tile) or target)).Magnitude,motion)
 for i,id in sites do
  local v,on=cam:WorldToScreenPoint(C.pos(id))
  local pin=pins[i]
  pin.Visible=on and not s.result and not G.at(s,id) and not selected and not close and v.Y>upper+20
  pin.TextColor3=colors[s.tiles[id].owner]
  local offset=compact and 13 or 27
  rect(pin,v.X-17,v.Y-offset-9,34,18)
 end
 for id,t in targets do
  local p=C.pos(id)
  local v,on=cam:WorldToScreenPoint(p)
  local step=(cam:WorldToScreenPoint(p+Vector3.new(4,0,0))-v).Magnitude
  local size=step*.92
  t.b.Visible=on and v.Y>upper-5 and v.Y<lower+4 and (portrait or v.X>side-4 and v.X<w-side+4)
  if t.ship then
   local height=math.max(17,step*.99)
   local width=math.max(17,step*.98)
   rect(t.b,v.X-width/2,v.Y-height+step*.38,width,height)
   local badgeH=math.clamp(step*.42,10,17)
   rect(t.dot,0,0,width,badgeH)
   t.dot.TextSize=math.clamp(badgeH-2,9,13)
   t.dot.Text=step>=34 and t.hp.." HP" or tostring(t.hp)
  else
   rect(t.b,v.X-size/2,v.Y-size*.44,size,size*.88)
   local dot=math.clamp(step*.3,6,16)
   rect(t.dot,(size-dot)/2,(size*.88-dot)/2,dot,dot)
  end
 end
end
local function target(id,k)
 local op=options[id]
 local b=button("Tile"..id,"")
 b.BackgroundTransparency=1 b.ZIndex=k and 1 or 0
 local t={b=b,ship=k}
 targets[id]=t
 if k then
  local u=s.fleet[k]
  local c=selected==k and gold or colors[u.team]
  t.hp=u.hp
  t.dot=box(b,"HP","",navy,c,12)
  outline(t.dot,c)
  if selected==k or op=="Fire" then outline(b,c) end
 else
  t.dot=box(b,"Point","",suggested==id and gold or navy,cream,1)
  if suggested==id then outline(t.dot,navy) end
 end
 b.Activated:Connect(function()
  if busy or modal.Visible then return end
  if op then order(id)
  elseif k<=3 then choose(k)
  else
   notice="Coral at "..coord(id).."   /   "..s.fleet[k].hp.." HP   •   Sail alongside to attack."
   pending=nil redraw()
  end
 end)
end
redraw=function()
 head.Text=("TURN  %02d / 30     %s TIDE"):format(s.turn,s.turn%2==0 and "HIGH" or "LOW")
 local a,b=G.count(s,1),G.count(s,2)
 score.Text=s.practice and ("MINT   %d    /    %d   CORAL"):format(a,b) or ("Lit %d–%d   •   Streak %d–%d"):format(a,b,s.streak[1],s.streak[2])
 goal.Text=selected and "Choose a beacon to\nplan a sail." or s.practice and "Hold the most beacons\nafter turn 30." or "Hold 2 beacons for\n3 high tides."
 mode.Text=(s.turn==1 and "Mode  /  " or "")..(s.practice and "30 turns" or "Sprint")
 focus.Text=close and "Zoom out" or "Zoom in"
 endTurn.Text=s.result and "REPLAY" or "END TURN"
 for i,id in sites do
  local owner=s.tiles[id].owner
  markers[i].Text=coord(id).."    "..({[0]="Neutral","Mint","Coral"})[owner]
  markers[i].TextColor3=colors[owner]
  markers[i].UIStroke.Color=destination==id and gold or edge
 end
 for i,f in fleet do
  local u=s.fleet[i]
  local status=u.hp<=0 and "Sunk" or not ready(i) and "Done" or u.moved and "Fire" or "Ready"
  f.status.Text=u.hp.." HP  /  "..status
  f.card.BackgroundColor3=selected==i and hex("214C5C") or panel
  f.line.Color=selected==i and gold or edge
  f.tag.BackgroundColor3=selected==i and gold or status=="Ready" and mint or muted
  f.fill.Size=UDim2.fromScale(u.hp/u.max,1)
  f.fill.BackgroundColor3=u.hp<=3 and coral or mint
 end
 options=selected and moves(selected) or {}
 suggested=pending or recommend()
 local op=options[suggested]
 action.BackgroundColor3=mint
 local nextK=nextShip()
 if s.result then
  info.Text=s.result.."   •   "..a.." to "..b.." beacons"
  action.Text="MATCH REPORT"
 elseif pending then
  local v=G.preview(s,selected,pending)
  info.Text=("Deal %d damage   /   Take %d in return"):format(v.hit,v.counter)
  action.Text="FIRE  •  "..coord(pending) action.BackgroundColor3=coral
 elseif op=="Light" then
  info.Text="Claim the beacon here or choose another order."
  action.Text="LIGHT  •  "..coord(suggested)
 elseif op=="Fire" then
  info.Text="Enemy in range. Preview the attack before firing."
  action.Text="AIM  •  "..coord(suggested)
 elseif op=="Sail" then
  info.Text=names[selected].."   /   Tap a dot to sail. Gold marks the suggested route."
  action.Text="SAIL  •  "..coord(suggested)
 else
  info.Text=nextK and "Choose a mint ship or a fleet card to sail." or "No orders left. End your turn."
  action.Text=nextK and "SELECT  "..string.upper(names[nextK]) or "HOW TO PLAY"
 end
 if notice and not pending then info.Text=notice end
 C.draw(board,s,selected,options)
 for _,t in targets do t.b:Destroy() end
 targets={}
 if not s.result then
  for k,u in s.fleet do if u.hp>0 then target(u.tile,k) end end
  for id,kind in options do if kind=="Sail" then target(id) end end
 end
 layout()
end
choose=function(k)
 if busy or s.result or modal.Visible then return end
 local u=s.fleet[k]
 destination=nil pending=nil notice=nil
 if u.hp<=0 then notice=names[k].." was sunk." selected=nil close=false
 else
  selected=k
  if compact then close=true end
  if not ready(k) then notice=names[k].." has finished this turn. Choose another ship or end turn." end
 end
 redraw()
end
send=function(op,id)
 if busy or modal.Visible then return end
 local prior=s
 local k=selected
 local kind=options[id]
 busy=true
 local ok,state=pcall(function() return remote:InvokeServer(s.rev,op,k,id) end)
 busy=false
 if not ok then info.Text="Connection interrupted. Retry." return end
 s=state pending=nil notice=nil destination=nil
 if op=="End" and state.rev>prior.rev then
  ring()
  local damage=0
  for i=1,3 do damage+=prior.fleet[i].hp-s.fleet[i].hp end
  notice=damage>0 and ("Coral dealt "..damage.." damage. Choose a ship.") or "Your turn. Choose a ship or light a beacon."
  for i=1,3 do
   local u=s.fleet[i]
   if moves(i)[u.tile]=="Light" then notice=names[i].." can light "..coord(u.tile)..". Select it to claim the beacon." break end
  end
 elseif op=="Order" then
  if s.rev==prior.rev then notice="Order unavailable. Select a new target."
  elseif kind=="Sail" and s.tiles[id].owner and s.tiles[id].owner~=1 then
   notice="On the beacon! End turn, then light it next turn."
  elseif kind=="Fire" then
   local victim=G.at(prior,id)
   notice=("Hit for %d   /   Took %d"):format(prior.fleet[victim].hp-s.fleet[victim].hp,prior.fleet[k].hp-s.fleet[k].hp)
  elseif kind=="Light" then notice="Beacon "..coord(id).." now belongs to Mint." end
 end
 if op~="Order" or not ready(k) then selected=nil close=false end
 if s.result then notice=nil end
 redraw()
end
order=function(id)
 if options[id]=="Fire" and pending~=id then
  pending=id notice=nil redraw()
 else send("Order",id) end
end
sea.Activated:Connect(function()
 if busy or modal.Visible or s.result then return end
 if selected or close then
  selected=nil pending=nil destination=nil close=false notice=nil
  redraw()
 else
  info.Text="Select a numbered ship card or choose a beacon to plot a course."
 end
end)
local function primary()
 if busy or modal.Visible then return end
 if s.result then
  local p={0,0}
  for _,u in s.fleet do p[u.team]+=u.hp end
  info.Text=s.result.."   /   HP "..p[1].."–"..p[2].."   /   Beacons "..G.count(s,1).."–"..G.count(s,2)
 elseif suggested then order(suggested)
 elseif nextShip() then choose(nextShip())
 else modal.Visible=true end
end
-- Beacon buttons propose a single legal step. Only an order can move a ship.
local function chartCourse(id)
 if busy or modal.Visible or s.result then return end
 local b=s.tiles[id]
 local function distance(t)
  return math.abs(t.x-b.x)+math.abs(t.y-b.y)
 end
 local k=selected
 if not k or not ready(k) then
  k=nil
  local best=math.huge
  for i=1,3 do
   local d=distance(s.tiles[s.fleet[i].tile])
   if ready(i) and d<best then best=d k=i end
  end
 end
 if not k then info.Text="No orders left. End your turn." return end
 choose(k)
 destination=id
 suggested=recommend()
 local op=options[suggested]
 if op=="Sail" then
  if distance(s.tiles[suggested])>=distance(s.tiles[s.fleet[k].tile]) then
   notice="No closer tile available. Choose a detour or another ship."
  else notice=names[k].." toward "..coord(id).."   /   Confirm sail or tap another dot." end
 elseif op=="Fire" then
  notice="Enemy alongside. Aim to preview, or tap a dot to sail."
 end
 redraw()
end
for i,id in sites do
 markers[i].Activated:Connect(function() chartCourse(id) end)
 pins[i].Activated:Connect(function() chartCourse(id) end)
end
for i,f in fleet do f.card.Activated:Connect(function() choose(i) end) end
action.Activated:Connect(primary)
endTurn.Activated:Connect(function() send(s.result and "Restart" or "End") end)
mode.Activated:Connect(function()
 if s.turn==1 then send("Mode") else info.Text="Choose a mode on turn 1 of a new match." end
end)
focus.Activated:Connect(function()
 if busy or s.result then return end
 local zooming=not close
 if not selected and zooming and nextShip() then choose(nextShip()) end
 close=zooming layout()
end)
fx.Activated:Connect(function() motion=not motion layout() end)
help.Activated:Connect(function() modal.Visible=true end)
modal.Activated:Connect(function() modal.Visible=false end)
local keys={[Enum.KeyCode.One]=1,[Enum.KeyCode.Two]=2,[Enum.KeyCode.Three]=3}
input.InputBegan:Connect(function(i,used)
 if used or not gui.Enabled or busy or modal.Visible or input:GetFocusedTextBox() then return end
 if keys[i.KeyCode] then choose(keys[i.KeyCode]) end
end)
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
cam:GetPropertyChangedSignal("ViewportSize"):Connect(layout)
player.CharacterAdded:Connect(function() task.delay(.5,layout) end)
redraw()
task.delay(.6,layout)
