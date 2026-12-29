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
gui.Name="TidewatchHUD" gui.ResetOnSpawn=false gui.DisplayOrder=10
gui.Parent=player:WaitForChild("PlayerGui")
local function box(name,str,active)
 local b=Instance.new(active and "TextButton" or "TextLabel")
 b.Name=name b.Text=str b.Font=Enum.Font.GothamBold b.TextWrapped=true
 b.TextColor3=Color3.fromHex(active and "10283E" or "FFF2D3")
 b.BackgroundColor3=Color3.fromHex(active and "FFBD58" or "10283E")
 b.BorderSizePixel=0 b.Parent=gui
 Instance.new("UICorner",b).CornerRadius=UDim.new(0,10)
 return b
end
local ring=require(rs:WaitForChild("HarborMedia"))(gui)
local head=box("Round","")
local score=box("Signals","")
local info=box("Orders","")
local nextTurn=box("EndTurn","END TURN",true)
local zoom=box("Focus","+",true)
local mode=box("Mode","",true)
local cam=workspace.CurrentCamera
local selected,pending,busy,close=nil,nil,false,false
local options={}
local function layout()
 local w,h=gui.AbsoluteSize.X,gui.AbsoluteSize.Y
 if w<1 or h<1 then return end
 local small=w<700 or h<500
 local a=small and 36 or 46
 local endW=small and 90 or 144
 for _,b in {head,score,info,nextTurn,zoom} do b.TextSize=small and 12 or 16 end
 head.Position=UDim2.fromOffset(7,4) head.Size=UDim2.fromOffset(math.min(w*.47,260),a)
 score.Position=UDim2.new(1,-7,0,4) score.AnchorPoint=Vector2.new(1,0)
 score.Size=UDim2.fromOffset(math.min(w*.48,300),a)
 nextTurn.Position=UDim2.new(1,-endW-7,1,-a-11) nextTurn.Size=UDim2.fromOffset(endW,a+6)
 info.Position=UDim2.new(0,7,1,-a-11) info.Size=UDim2.new(1,-endW-21,0,a+6)
 zoom.Position=UDim2.new(1,-47,.5,-20) zoom.Size=UDim2.fromOffset(40,40)
 mode.Position=UDim2.new(0,7,.5,-20) mode.Size=UDim2.fromOffset(58,40) mode.TextSize=12
 zoom.Text=close and "−" or "+"
 local target=Vector3.new(100,20,0)
 if close and selected then target=C.pos(s.fleet[selected].tile) end
 local vp=cam.ViewportSize
 local d=math.max(38*vp.Y/w,35*vp.Y/math.max(100,h-2*a-30))/math.tan(math.rad(13))
 cam.CameraType=Enum.CameraType.Scriptable cam.FieldOfView=26
 cam.CFrame=CFrame.lookAt(target+Vector3.new(0,.89,.46).Unit*d*(close and .54 or 1),target)
 cam.Focus=CFrame.new(target)
end
local function redraw()
 head.Text=("TIDEWATCH   %02d/30   %s"):format(s.turn,s.turn%2==0 and "HIGH" or "LOW")
 score.Text=("Lit  %d : %d    •    Streak  %d : %d / 3"):format(G.count(s,1),G.count(s,2),s.streak[1],s.streak[2])
 mode.Visible=s.turn==1 and not selected
 mode.Text=s.practice and "30 turns" or "Sprint"
 if s.practice then score.Text=("Mint  %d    /    Coral  %d"):format(G.count(s,1),G.count(s,2)) end
 options=selected and G.options(s,selected) or {}
 if s.result then
  info.Text=s.result.."   •   Voyage complete" nextTurn.Text="REPLAY"
 elseif pending then
  local v=G.preview(s,selected,pending)
  info.Text=("Hit %d  /  Return %d   •   Tap enemy again to fire"):format(v.hit,v.counter)
 elseif selected then
  local u=s.fleet[selected]
  info.Text=options[u.tile] and "Tap this ship again to light the beacon" or next(options) and "Mint to sail   •   Red to preview fire" or "Orders complete   •   Pick another ship"
 info.Text=u.hp.." HP  •  "..info.Text
 else info.Text=s.practice and "Tap a mint ship. Control the most beacons on turn 30." or "Hold 2 beacons for 3 high tides." end
 C.draw(board,s,selected,options)
 layout()
end
local function send(op,id)
 if busy then return end
 busy=true
 local ok,state=pcall(function() return remote:InvokeServer(s.rev,op,selected,id) end)
 busy=false
 if not ok then info.Text="Connection interrupted. Retry." return end
 if op=="End" and state.rev>s.rev then ring() end
 s=state pending=nil
 if op~="Order" or s.fleet[selected].spent or s.fleet[selected].hp==0 then selected=nil close=false end
 redraw()
end
local function tap(pos)
 if not gui.Enabled or busy or s.result then return end
 local ray=cam:ViewportPointToRay(pos.X,pos.Y)
 local p=ray.Origin+ray.Direction*((20-ray.Origin.Y)/ray.Direction.Y)
 local x,y=math.floor((p.X-68)/4),math.floor((p.Z+32)/4)
 if x<0 or x>15 or y<0 or y>15 then return end
 local id=y*16+x+1
 local k=G.at(s,id)
 if options[id]=="Fire" and pending~=id then pending=id
 elseif options[id] then send("Order",id) return
 else selected=k and k<=3 and k or nil pending=nil if not selected then close=false end end
 redraw()
end
input.InputBegan:Connect(function(i,used)
 if not used and (i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch) then tap(i.Position) end
end)
mode.Activated:Connect(function() send("Mode") end)
nextTurn.Activated:Connect(function() send(s.result and "Restart" or "End") end)
zoom.Activated:Connect(function() close=not close layout() end)
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
cam:GetPropertyChangedSignal("ViewportSize"):Connect(layout)
player.CharacterAdded:Connect(function() task.delay(.5,layout) end)
redraw()
task.delay(.6,layout)
