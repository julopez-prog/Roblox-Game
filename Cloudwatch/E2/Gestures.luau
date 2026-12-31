local input=game:GetService("UserInputService")
local xy=Vector2.new
local Audio=require(script.Parent.CloudAudio)
return function(ui,gui,view,board,zoom,refresh,bind,controls,audioStart)
 local pointer,origin,last,moved,scale
 local function point(o) return xy(o.Position.X,o.Position.Y) end
 local function inside(z)
  if ui.harbour then return false end
  local q=z-view.AbsolutePosition local size=view.AbsoluteSize
  if q.X<0 or q.Y<0 or q.X>size.X or q.Y>size.Y then return false end
  if ui.chartZoom then return false end
  if ui.page=="Codex" or ui.page=="Confirm" or ui.page=="Menu" or ui.page=="Access" or ui.page=="Sound" or ui.page=="Eras" or ui.page=="Crests" or ui.page=="Record" or ui.page=="Reconcile" or ui.page=="Stats" or ui.page=="Research" or ui.page=="Invest" or ui.page=="Overview" then return false end
  for _,a in controls do
   local d=z-a.AbsolutePosition
   if a.Visible and d.X>=0 and d.Y>=0 and d.X<=a.AbsoluteSize.X and d.Y<=a.AbsoluteSize.Y then return false end
  end
  return true
 end
 local right=Enum.UserInputType.MouseButton2
 local touch,mouse=Enum.UserInputType.Touch,Enum.UserInputType.MouseButton1
 bind(input.InputBegan,function(o)
  if ui.busy or (o.UserInputType~=touch and o.UserInputType~=mouse and o.UserInputType~=right) or not inside(point(o)) then return end
  if pointer then moved=true return end
  pointer=o origin=point(o) last=origin moved=false
 end)
 bind(input.InputChanged,function(o)
  if o.UserInputType==Enum.UserInputType.MouseWheel and inside(point(o)) then zoom(1.12^o.Position.Z) return end
  if not pointer or scale or not (o==pointer or pointer.UserInputType~=touch and o.UserInputType==Enum.UserInputType.MouseMovement) then return end
  local z=point(o)
  if (z-origin).Magnitude>8 then moved=true end
  if moved then
   local delta=(z-last)/math.max(1,board.unit)
   local cap=board.full and 36 or 9
   local dx,dz=delta.X,delta.Y*1.24
   if board.full then dx,dz=.883*dx+.468*dz,.883*dz-.468*dx end
   board.center=xy(math.clamp(board.center.X-dx,-cap,cap),math.clamp(board.center.Y-dz,-cap,cap))
   last=z refresh()
  end
 end)
 bind(input.TouchPinch,function(touches,factor,_,state)
  if state==Enum.UserInputState.End or state==Enum.UserInputState.Cancel then scale=nil return end
  if pointer then
   moved=true scale=scale or board.zoom
   local old=board.zoom
   zoom(factor*scale/old)
   if #touches>=2 and board.full then
    local d=((touches[1]+touches[2])*.5-view.AbsolutePosition-view.AbsoluteSize*.5)/math.max(1,board.unit)*(board.zoom/old-1)
    local p=board.center+xy(.883*d.X+.58*d.Y,.883*1.24*d.Y-.468*d.X)
    board.center=xy(math.clamp(p.X,-36,36),math.clamp(p.Y,-36,36)) refresh()
   end
  end
 end)
 bind(input.InputEnded,function(o)
  if pointer~=o then return end
  pointer=nil
  if moved then ui:settings() end
  if o.UserInputType==right or ui.busy or moved or (point(o)-origin).Magnitude>8 or not inside(point(o)) then return end
  local tap=point(o)-view.AbsolutePosition
  local best,bestD,onPin=nil,math.huge,false
  for k,t in board.targets do
   if t.pick and math.abs(tap.X-t.pick.X)<=t.width/2 and math.abs(tap.Y-t.pick.Y)<=(t.offer and 19 or 12) then best=k onPin=true break end
   local px=board:screen(t.point)
   local d=(tap-px).Magnitude
   if board.mode=="Village" then d=math.min(d,(tap-board:screen(Vector3.new(t.point.X,1,t.point.Z))).Magnitude) end
   if board.mode=="Battle" and t.point.Y>1 then d=math.min(d,(tap-board:screen(t.point-Vector3.new(0,1.53,0))).Magnitude) end
   if d<=math.max(25,t.rad*board.unit) and d<bestD then best=k bestD=d end
  end
  if best then audioStart() Audio.cue("Select") ui:select(best,onPin)
  elseif ui.step then ui:mistake("That square is empty.") end
 end)
 return function() return pointer~=nil or scale~=nil end
end
