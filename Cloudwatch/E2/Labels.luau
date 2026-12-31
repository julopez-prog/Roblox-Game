-- Avoid confusing the label plane with the feet of an adjacent piece.
local hardware=require(script.Parent.Instruments)
return function(board,marks,view,ui,bounds)
 board:layout()
 local size=view.AbsoluteSize
 local seen,sorted={},{}
 local guide=ui.step and ui.mapCue
 local goal=guide and board.targets[guide]
 if goal then
  local anchor=board:screen(goal.point)
  if anchor.X<48 or anchor.Y<75 or anchor.X>size.X-48 or anchor.Y>size.Y-78 then
   local point=goal.point
   board.center=Vector2.new(point.X,point.Z)
   board.zoom=math.min(board.zoom,1)
   board:layout()
  end
 end
 if board.full then seen={{0,0,size.X,48},{0,size.Y-54,size.X,size.Y}} end
 -- Reserve the wreck itself, including the flame above it. Adjacent unit
 -- labels would otherwise sit across the keep when an attacker gets close.
 for _,name in {"Fort","Works1","Works2","Works3"} do
  local m=board.fx and board.fx:FindFirstChild(name)
  if m and m:GetAttribute("State")=="Destroyed" then
   local p=board:screen(m:GetPivot().Position)
   local radius=math.clamp(board.unit*m:GetScale(),9,42)
   table.insert(seen,{p.X-radius,p.Y-radius*1.8,p.X+radius,p.Y+radius*.64})
  end
 end
 for key,t in board.targets do
  t.pick=nil
  if not t.raw then table.insert(sorted,{key,t}) end
 end
 local function rank(t)
  if goal==t then return -1 end
  if t.style=="friend" or t.style=="move" or t.style=="red" then return 0 end
  if t.offer or t.style=="lost" then return .5 end
  if t.style then return 1 end
  return 2
 end
 table.sort(sorted,function(a,b)
  local p,q=rank(a[2]),rank(b[2])
  if p==q then return tostring(a[1])<tostring(b[1]) end
  return p<q
 end)
 for _,row in sorted do
  local key,t=row[1],row[2]
  local o=marks:FindFirstChild("Pin"..key)
  if not o then continue end
  local p=board:screen(t.point)
  local small=size.X<490 or size.Y<300
  local str=t.text
  if small and board.full then
   if t.health then str=str:gsub(" · Ruins "," "):gsub("Diamond mine","Diamonds"):gsub("Gold mine","Pit") end
   str=str:gsub("Warrior · ","W  "):gsub("Archer · ","A  "):gsub(" · Acted","  ✓"):gsub("Rainvale · ","Rain  "):gsub("Rosethorn · ","Rose  ")
  end
  local w=str=="" and 19 or math.clamp(13+utf8.len(str)*(small and 6.1 or 7.45),34,214)
  local h=small and 20 or 24
  if t.offer then str="" w=57 h=30 end
  o.Text=str o.TextSize=small and 10 or 12
  o.Visible=false
  if t==goal then
   w=math.min(w,math.max(1,size.X-4))
   p=Vector2.new(math.clamp(p.X,0,size.X),math.clamp(p.Y,math.min(72,size.Y*.5),math.max(size.Y-72,size.Y*.5)))
  elseif p.X<0 or p.Y<0 or p.X>size.X or p.Y>size.Y then continue end
  local l=math.clamp(p.X-w/2,1,math.max(1,size.X-w-1))
  for _,dy in (str=="" and not t.offer and {0} or t.below and {1,2,-2,3,-3,-1,0,4,-4} or t.health and {-1,1,-2,2,0,-3,3,-4,4} or {-1,1,-2,2,0,-3,3}) do
   local top=p.Y-h/2+dy*(h+(t.offer and 6 or 3))
   if top<0 or top+h>size.Y then continue end
   local ok=true
   for _,rect in seen do
    if not (t==goal and dy==0) and l<rect[3]+2 and l+w+2>rect[1] and top<rect[4]+2 and top+h+2>rect[2] then ok=false break end
   end
   if ok then
    bounds(o,l,top,w,h)
    hardware.tether(o,p.X-l,p.Y-top,w,h)
    o.Visible=true
    t.pick=Vector2.new(l+w/2,top+h/2) t.width=w
    table.insert(seen,{l,top,l+w,top+h})
    break
   end
  end
 end
end
