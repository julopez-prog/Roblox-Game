local M={}
local D=require(script.Parent.Astrolabe).design.instruments
local hex=Color3.fromHex
local function plate(p,name,x,y,w,h,c)
 local b=Instance.new("Frame") b.Name=name b.BorderSizePixel=0
 b.Size=UDim2.fromOffset(w,h) b.Position=UDim2.fromOffset(x,y)
 b.BackgroundColor3=hex(c) b.Parent=p return b
end
local function rim(o,col,depth)
 local edge=Instance.new("UIStroke",o) edge.Color=hex(col)
 edge.Thickness=depth edge.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
 local g=Instance.new("UIGradient",edge)
 g.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,hex("FFFFFF")),ColorSequenceKeypoint.new(.32,hex("926547")),ColorSequenceKeypoint.new(.65,hex("FFE6BD")),ColorSequenceKeypoint.new(1,hex("77553A"))})
 g.Rotation=90
end
local function studs(o)
 for _,x in {0,1} do for _,y in {0,1} do
  local a=plate(o,"Brass",0,0,5,5,D.bezel)
  a.Position=UDim2.new(x,x==1 and -6 or 1,y,y==1 and -6 or 1)
  a.Rotation=45 a.ZIndex=3
 end end
end
-- Small vector icons share swatches with the editable interface kit.
local function icon(p,i)
 local root=plate(p,"Symbol",0,0,22,22,"162731")
 root.BackgroundTransparency=1
 local function bit(x,y,w,h,tint,angle,r)
  local a=plate(root,"Facet",x,y,w,h,tint)
  a.Rotation=angle or 0
  local arc=Instance.new("UICorner",a) arc.CornerRadius=UDim.new(0,r or 2)
 end
 local c=D.ready[i-1]
 if i==2 then
  bit(1,2,20,20,"8D4E16",0,10) bit(1,0,20,20,c,0,10)
  bit(4,3,14,14,"DE861A",0,8) bit(6,4,11,11,"FABB3F",0,7)
  bit(9,5,4,9,"FFF2AA",27,2)
 elseif i==3 then
  for _,a in {{2,4},{4,12}} do
   bit(a[1],a[2],15,8,"81472A",-21,3)
   bit(a[1],a[2],14,5,"BD6936",-21)
   bit(a[1]+10,a[2]-2,7,8,c,-21,4)
   bit(a[1]+12,a[2],3,4,"8C4D2A",-21)
  end
 elseif i==4 then
  bit(3,4,13,15,"697D97",38,3) bit(3,3,12,10,c,38,3)
  bit(10,10,11,11,"8197AD",25,3) bit(10,10,10,6,"EBF3FF",25,2)
 elseif i==5 then
  bit(3,3,16,16,"2D8CAE",45,3) bit(4,2,14,14,c,45,2)
  bit(6,4,7,7,"CBFFFF",45) bit(10,10,6,6,"18B8C7",45)
 elseif i==6 then
  bit(3,4,16,16,"6E164D",45,3) bit(3,2,15,15,c,45,3)
  bit(4,4,9,9,"FC3862",45) bit(11,9,7,8,"8529BF",45) bit(6,4,4,5,"FFB5C5",45)
  for n,a in {{17,4},{3,16}} do
   for k=1,2 do
    local q=plate(root,"Spark"..n,a[1]-(k==1 and 0 or 3),a[2]-(k==1 and 3 or 0),k==1 and 2 or 8,k==1 and 8 or 2,"FFF4D7")
    q.Rotation=12
   end
  end
 elseif i==7 then
  bit(0,5,21,15,"843432",-28,7) bit(0,3,21,15,"FFDBAC",-28,7)
  bit(1,4,18,12,c,-29,6) bit(3,8,8,8,"BD4235",0,5)
  bit(10,3,8,8,"D4523D",0,5) bit(12,5,5,5,"FFF0C9",0,4)
  bit(6,8,2,5,"FFA383",-24)
 end
 return root
end
M.icon=icon
function M.setup(top,panel,objective,head)
 for _,p in {top,panel} do
  p.Edge.Thickness=2.6
  local g=Instance.new("UIGradient",p.Edge)
  g.Rotation=81 g.Color=ColorSequence.new(hex("FFF4C9"),hex("986643"))
  studs(p)
 end
 objective.BackgroundColor3=hex(D.glass) objective.BackgroundTransparency=.05
 rim(objective,D.bezel,2) studs(objective)
 for i=1,8 do plate(objective,"Meter"..i,0,0,20,3,D.shade) end
 for i,o in head do
  if i>=2 and i<=7 then
   icon(o,i)
   local dot=plate(o,"Ready",0,0,8,8,"89FFE3")
   Instance.new("UICorner",dot).CornerRadius=UDim.new(1,0)
   dot.Visible=false
  end
  local s=plate(o,"Divider",0,8,1,34,D.shade) s.Position=UDim2.new(1,-4,0,8)
  local t=Instance.new("TextLabel",o) t.Name="Dial" t.Text=D.gauges[i] t.TextColor3=hex("D6BC8B")
  t.Font=Enum.Font.GothamBold t.TextSize=10 t.BackgroundTransparency=1
  t.Size=UDim2.new(1,-20,0,15) t.Position=UDim2.fromOffset(10,2)
  Instance.new("UIPadding",o).Name="Inset"
 end
end
function M.gauge(o,w,h,i,large)
 local tall=w>=96
 local thin=w<62
 local hasIcon=i>=2 and i<=7
 o.Dial.Visible=tall or not hasIcon
 o.Font=Enum.Font.GothamBold
 o.Dial.TextSize=tall and 10 or 9
 o.TextSize=math.min(tall and 17 or 14,math.floor(w*.23))*large
 local scale=math.clamp((w-2)/80,.6,1)
 local pad=o.Inset
 pad.PaddingTop=UDim.new(0,(tall or not hasIcon) and 13 or 0)
 pad.PaddingLeft=UDim.new(0,hasIcon and math.floor(20*scale) or 0)
 pad.PaddingRight=UDim.new(0,6)
 o.Dial.Size=UDim2.new(1,0,0,14)
 o.Dial.Position=UDim2.fromOffset(0,-9)
 if hasIcon then
  local a=o.Symbol
  local sc=a:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",a)
  sc.Scale=scale
  a.Position=UDim2.fromOffset(-math.floor(20*scale)+(tall and 9 or 2),math.floor((h-22*scale)/2)-(tall and 13 or 0))
  if thin then
   pad.PaddingLeft=UDim.new(0,0) pad.PaddingTop=UDim.new(0,15)
   pad.PaddingRight=UDim.new(0,2)
   a.Position=UDim2.fromOffset((w-22*scale)/2,-11)
  end
  o.Ready.Position=UDim2.new(1,-10,0,tall and -7 or 3)
 end
 o.Divider.Position=UDim2.new(1,2,0,(h-34)/2-((tall or not hasIcon) and 13 or 0))
end
function M.objective(o,s,w)
 local n=s.battle and math.min(8,s.turn-(s.battle.offset or 0)) or 0
 o.TextSize=w<300 and 12 or 14
 for i=1,8 do
  local m=o["Meter"..i] local dx=(w-22)/8
  m.Position=UDim2.fromOffset(11+dx*(i-1),31) m.Size=UDim2.fromOffset(math.max(1,dx-3),2)
  m.BackgroundColor3=hex(i<=n and D.bezel or D.shade)
 end
end
function M.pin(o,t)
 if t.style=="move" then return end
 local lead=plate(o,"Leader",0,0,1,1,D.bezel) lead.AnchorPoint=Vector2.new(.5,.5)
 o.ClipsDescendants=false
 local g=Instance.new("UIGradient",o) g.Rotation=90 g.Color=ColorSequence.new(hex("FFFBEA"),hex("CEDBDD"))
 local hp=tonumber(t.text:match("(%d+) HP"))
 if t.offer then
  local sym=icon(o,t.offer.index)
  sym.Position=UDim2.new(0,4,.5,-12)
  local tip=plate(o,"Pointer",0,0,8,8,"FFCF73")
  tip.Position=UDim2.new(.5,-4,1,-3) tip.Rotation=45
  o:SetAttribute("Ready",t.offer.kind)
  o:SetAttribute("Amount",t.offer.amount)
  local amount=Instance.new("TextLabel",o)
  amount.Name="Amount" amount.BackgroundTransparency=1
  amount.Text="+"..t.offer.amount amount.TextSize=13 amount.Font=Enum.Font.GothamBold
  amount.TextColor3=hex("FFF4D1") amount.Size=UDim2.new(1,-23,1,-2)
  amount.Position=UDim2.fromOffset(22,-1)
 end
 if t.health then
  local track=plate(o,"StructureHealth",0,0,1,5,"081931")
  track.Position=UDim2.new(.065,0,1,-2) track.Size=UDim2.new(.87,0,0,5)
  local stroke=Instance.new("UIStroke",track) stroke.Thickness=1 stroke.Color=hex("68C5FF")
  local fill=plate(track,"Blue",0,0,1,5,"2D9CFF")
  fill.Size=UDim2.fromScale(math.clamp(t.health/t.maxHp,0,1),1)
  fill.Visible=t.health>0
 elseif hp then
  local max=math.max(1,t.maxHp or hp)
  for j=1,8 do
   local h=plate(o,"Health",0,0,1,3,j<=math.ceil(8*hp/max) and "94E7A8" or "914944")
   h.Position=UDim2.new(.055+.112*(j-1),0,1,-1) h.Size=UDim2.new(.106,0,0,3)
  end
 end
end
function M.tether(o,x,y,w,h)
 local a=o:FindFirstChild("Leader")
 if not a then return end
 local origin=Vector2.new(w*.5,y>h*.5 and h+3 or -3)
 local delta=Vector2.new(x,y)-origin
 a.Visible=(y>h+4 or y< -4) and delta.Magnitude>4
 if not a.Visible then return end
 local p=origin+delta*.5
 a.Position=UDim2.fromOffset(p.X,p.Y) a.Rotation=math.deg(math.atan2(delta.Y,delta.X))
 a.Size=UDim2.fromOffset(delta.Magnitude,1.5)
end
return M
