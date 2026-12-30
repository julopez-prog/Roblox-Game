-- Avoid confusing the label plane with the feet of an adjacent piece.
return function(board,marks,view,ui,bounds)
 board:layout()
 local size=view.AbsoluteSize
 local seen,sorted={},{}
 if board.full then seen={{0,0,size.X,48},{0,size.Y-54,size.X,size.Y}} end
 for key,t in board.targets do
  t.pick=nil
  table.insert(sorted,{key,t})
 end
 local function rank(t)
  if t.style=="friend" or t.style=="move" or t.style=="red" then return 0 end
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
   str=str:gsub("Warrior · ","W  "):gsub("Archer · ","A  "):gsub(" · Acted","  ✓"):gsub("Rainvale · ","Rain  "):gsub("Rosethorn · ","Rose  ")
  end
  local w=str=="" and 19 or math.clamp(13+utf8.len(str)*(small and 6.1 or 7.45),34,214)
  local h=small and 20 or 24
  o.Text=str o.TextSize=small and 10 or 12
  o.Visible=false
  if p.X<0 or p.Y<0 or p.X>size.X or p.Y>size.Y then continue end
  local l=math.clamp(p.X-w/2,1,math.max(1,size.X-w-1))
  for _,dy in {0,-1,1,-2,2,-3,3} do
   local top=p.Y-h/2+dy*(h+3)
   if top<0 or top+h>size.Y then continue end
   local ok=true
   for _,rect in seen do
    if l<rect[3]+2 and l+w+2>rect[1] and top<rect[4]+2 and top+h+2>rect[2] then ok=false break end
   end
   if ok then
    bounds(o,l,top,w,h)
    o.Visible=true
    t.pick=Vector2.new(l+w/2,top+h/2) t.width=w
    table.insert(seen,{l,top,l+w,top+h})
    break
   end
  end
 end
end
