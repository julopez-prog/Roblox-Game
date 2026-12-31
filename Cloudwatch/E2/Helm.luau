-- Keyboard + gamepad navigation shares the exact button callbacks with touch.
local input=game:GetService("UserInputService")
local gs=game:GetService("GuiService")
local T=require(script.Parent.Reach)
local Star=require(script.Parent.Starfield)
return function(ui,gui,grid,bind,board,refresh,zoom,home,audioStart)
 local marker=Instance.new("Frame") marker.Name="Cursor" marker.BackgroundTransparency=1
 marker.Size=UDim2.fromOffset(44,44) marker.AnchorPoint=Vector2.new(.5,.5)
 local edge=Instance.new("UIStroke") edge.Color=Color3.fromHex("8FFFE9") edge.Thickness=3 edge.Parent=marker
 marker.Visible=false marker.Parent=gui
 local tile=nil local lastName=""
 local function pick(o)
  if not o or not o.Visible then return end
  marker.Visible=false tile=nil
  gs.SelectedObject=o
  if o.Parent==grid then
   local y=o.Position.Y.Offset
   local current=grid.CanvasPosition.Y
   if y<current or y+o.AbsoluteSize.Y>current+grid.AbsoluteSize.Y then grid.CanvasPosition=Vector2.new(0,y) end
  end
 end
 local function first()
  if ui.page=="Research" then return gui.Observatory:FindFirstChild("Study_"..(ui.studyFocus or "Forestry"),true) or gui.Observatory:FindFirstChild("Close",true) end
  if ui.step then
   if ui.step.id=="End" then return gui.Card.End end
   if ui.step.id=="Back" then return gui.Card.Back end
   if not ui.step.id and ui.step.tile then return nil end
  end
  if grid.Visible==false then return gui.World end
  return grid:FindFirstChild(ui.cue or "") or grid:GetChildren()[1] or gui.Card.End
 end
 local function focus()
  if ui.harbour then return end
  tile=nil marker.Visible=false
  if ui.step and not ui.step.id and ui.step.tile then gs.SelectedObject=nil return end
  if not ui.busy and input.PreferredInput==Enum.PreferredInput.Gamepad then pick(first()) end
 end
 bind(gui:GetAttributeChangedSignal("Mode"),function() task.defer(focus) end)
 bind(gui:GetAttributeChangedSignal("LessonTarget"),function() task.defer(focus) end)
 bind(input:GetPropertyChangedSignal("PreferredInput"),focus)
 local function cycle()
  if not ui.s.battle or ui.s.battle.result~="" then return end
  if ui.step then
   if ui.step.kind=="troop" and ui.page=="Lesson" then ui:select(ui.step.tile)
   else ui:mistake("Changing troops would skip a step.") end
   return
  end
  local army=ui.s.battle.army
  for j=1,#army do
   local n=((ui.actor or 0)+j-1)%#army+1 local u=army[n]
   if u.k==1 and u.hp>0 and not u.used then ui.actor=n ui:go("Tactics") pick(first()) return end
  end
 end
 local function cursor(dx,dy)
  local b=ui.s.battle
  if not board.full or not b or b.result~="" then return end
  local u=b.army[ui.actor or 1]
  local i=tile or (u and u.hp>0 and u.i or b.keep)
  local j=i+dx+dy*64
  if b.cells[tostring(j)] and b.cells[tostring(j)][4]==0 then i=j end
  tile=i gs.SelectedObject=nil
  local p=Star.point(b,i)
  local q=board:screen(p)
  if q.X<24 or q.Y<24 or q.X>board.view.AbsoluteSize.X-24 or q.Y>board.view.AbsoluteSize.Y-24 then
   board.center=Vector2.new(p.X,p.Z) refresh() q=board:screen(p)
  end
  marker.Position=UDim2.fromOffset(q.X+board.view.Position.X.Offset,q.Y+board.view.Position.Y.Offset)
  marker.Visible=true
 end
 local function back()
  if tile then tile=nil marker.Visible=false return end
  if #ui.history>0 then ui:back() end
 end
 local function activate()
  if tile then
   local i=tile tile=nil marker.Visible=false
   if board.targets[i] then ui:select(i) end
  else
   if ui.step and ui.step.tile and not ui.step.id and not gs.SelectedObject then ui:select(ui.step.tile) return end
   local o=gs.SelectedObject
   if not o then pick(first()) return end
   if o:IsDescendantOf(gui) and (o.Parent~=grid or grid.Visible) and o.Visible and ui.handlers[o] then ui.handlers[o]() end
  end
 end
 bind(input.InputBegan,function(o,processed)
  if ui.harbour or ui.busy or input:GetFocusedTextBox() then return end
  local k=o.KeyCode.Name
  if processed then return end
  if k=="Escape" or k=="ButtonB" or o.UserInputType==Enum.UserInputType.MouseButton2 then back() return end
  if ui.page=="Error" or ui.page=="Reconcile" then return end
  if k=="E" or k=="ButtonY" then pick(gui.Card.End)
  elseif k=="Tab" then
   local list=grid.Visible and grid:GetChildren() or {}
   for _,btn in {gui.Card.Back,gui.Card.End,gui.World,gui.Tasks,gui.Journal,gui.Treasury.Menu} do if btn.Visible then table.insert(list,btn) end end
   if #list>0 then pick(list[(table.find(list,gs.SelectedObject) or 0)%#list+1]) end
  elseif k=="Return" or k=="ButtonA" then activate()
  elseif ui.page=="Confirm" then return
  elseif k=="Space" or k=="ButtonR1" then audioStart() cycle()
  elseif k=="ButtonX" and gui.World.Visible then ui.handlers[gui.World]()
  elseif k=="ButtonL1" then cursor(0,0)
  elseif k=="ButtonL2" then zoom(.84)
  elseif k=="ButtonR2" then zoom(1.19)
  elseif k=="Home" then home()
  elseif k=="DPadRight" and not tile then pick(gui.Card.End)
  elseif k=="DPadLeft" and not tile then pick(first())
  elseif k=="DPadDown" and not tile and not grid.Visible then pick(gui.World)
  elseif k=="DPadDown" and not tile then pick(gs.SelectedObject==grid:FindFirstChild("Defense") and grid:FindFirstChild("More") or grid:FindFirstChild("Defense"))
  elseif k=="Left" or k=="DPadLeft" then cursor(-1,0)
  elseif k=="Right" or k=="DPadRight" then cursor(1,0)
  elseif k=="Up" or k=="DPadUp" then cursor(0,-1)
  elseif k=="Down" or k=="DPadDown" then cursor(0,1) end
 end)
 bind(input.InputChanged,function(o,processed)
  if not ui.harbour and not processed and o.KeyCode==Enum.KeyCode.Thumbstick1 and o.Position.Magnitude>.24 and not ui.busy then
   local p=board.center+Vector2.new(o.Position.X,-o.Position.Y)
   board.center=Vector2.new(math.clamp(p.X,-20,20),math.clamp(p.Y,-20,20)) refresh()
  end
 end)
end
