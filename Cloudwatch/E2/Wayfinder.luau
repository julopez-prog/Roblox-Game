-- Native strokes for navigation, real island models for actionable objects.
local V=require(script.Parent.Highlands)
local I=require(script.Parent.Instruments)
local W={}
local off,hex=UDim2.fromOffset,Color3.fromHex
local keys={
 Continue="play",Play="flag",Campaign="map",Settings="gear",Credits="info",Back="back",
 Next="play",Start="play",Skip="play",Menu="menu",Orders="book",Tasks="tasks",Map="map",Journal="book",
 End="check",Tech="study",Leave="back",Stay="play",Return="back",Forfeit="flag",Train="shield",
 Zoom1="minus",Zoom2="plus",East="right",West="back",North="up",South="down",Close="close",
 musicOff="note",sfxOff="sound",simple="map",large="type",still="pause",static="flag",Survey="survey",
 Opponents="shield",Bots="shield",Tribe="flag",Size="map",Ground="map",Fog="survey",Speed="play",
 Objective="flag",Turns="clock",Clock="clock",Tab1="shield",Tab2="tasks",Tab3="shield",
 Research="study",Overview="map",Eras="flag",More="book",Upgrade="up",Done="check",
 Study="study",Seed="gear",Vision="survey",Income="gold",Army="shield",Notifications="tasks",
 Shield="shield",Pause="pause",Resume="play",NextPage="right",PrevPage="back",World="book",
 Log="book",Title="back",Automation="gear",Guide="info",Access="gear",Sound="sound",Display="map",Privacy="shield",
 Guidance="info",Stats="tasks",Confirm="check",PauseGuide="pause",SkipGuide="play",Plus="plus",Minus="minus",
}
local models={Island="Aureole",Lesson="Aureole",Legacy="SunwardGuard",Dominion="SunwardGuard",
 Sandbox="Alpine",Guard="SunwardGuard",Archer="Longbow",Rider="Lancer",Ready="SunwardGuard",
 Home="Aureole",Riding="Lancer",Archery="Longbow",Masonry="Outpost",Shelter="TerraceFarm"}
local function shape(p,n,x,y,w,h,col,r,a)
 local f=Instance.new("Frame") f.Name=n f.Position=off(x,y) f.Size=off(w,h) f.BorderSizePixel=0
 f.BackgroundTransparency=col and 0 or 1 f.BackgroundColor3=hex(col or "FFFFFF") f.Rotation=a or 0
 if r then Instance.new("UICorner",f).CornerRadius=UDim.new(0,r) end
 f.Parent=p return f
end
function W.symbol(parent,key,x,y,size,tint)
 local root=shape(parent,"Illustration",x,y,24,24)
 Instance.new("UIScale",root).Scale=size/24
 local color=tint or "FFD48B"
 local function bit(x,y,w,h,r,a) return shape(root,"Stroke",x,y,w,h,color,r or 1,a) end
 local function ring(x,y,r)
  local f=shape(root,"Ring",x-r,y-r,r*2,r*2,nil,r)
  local e=Instance.new("UIStroke",f) e.Color=hex(color) e.Thickness=2
 end
 local resource=({gold=2,wood=3,stone=4,diamonds=5,food=7})[key]
 if resource then I.icon(root,resource).Position=off(1,1)
 elseif key=="gear" then
  ring(12,12,7) bit(9,9,6,6,3)
  for i=0,7 do local a=i*math.pi/4 bit(10+9*math.sin(a),10-9*math.cos(a),4,4,1,i*45) end
 elseif key=="info" then ring(12,12,9) bit(10.5,6,3,3,2) bit(10.5,11,3,7)
 elseif key=="clock" then ring(12,12,9) bit(11,5,2,8) bit(11,13,6,2,1,30)
 elseif key=="flag" then bit(4,2,2,21) bit(7,3,8,9) bit(14,5,6,9)
 elseif key=="play" then for i=0,6 do bit(6+i*2,3+i*1.2,3,18-i*2.4) end
 elseif key=="pause" then bit(6,4,4,16) bit(14,4,4,16)
 elseif key=="map" then
  for j=0,2 do bit(2+j*7,4+j%2*2,5,15,1,j==1 and 10 or 0) end
 elseif key=="tasks" or key=="menu" then
  for j=0,2 do
   bit(key=="tasks" and 8 or 3,5+6*j,key=="tasks" and 13 or 18,2)
   if key=="tasks" then bit(2,4+6*j,4,4,2) end
  end
 elseif key=="book" or key=="study" then
  for j=0,1 do bit(2+11*j,5,9,13,2,8-16*j) bit(3+10*j,19,8,1,1,8-16*j) end
 elseif key=="shield" then bit(4,4,16,10,3) bit(6,8,12,12,2,45)
 elseif key=="check" then bit(2,13,10,3,1,45) bit(6,10,17,3,1,-45)
 elseif key=="survey" then ring(10,10,7) bit(14,17,9,3,1,45)
 elseif key=="note" or key=="sound" then
  bit(3,14,8,7,4) bit(9,4,2,14) bit(9,4,11,3,1,-12) bit(18,4,2,12) bit(12,12,8,7,4)
 elseif key=="type" then bit(2,5,19,3) bit(10,6,3,14)
 elseif key=="minus" or key=="plus" or key=="close" then
  bit(3,10.5,18,3) if key~="minus" then bit(10.5,3,3,18) end
  if key=="close" then root.Rotation=45 end
 else
  bit(5,7,14,3,1,45) bit(5,15,14,3,1,-45)
  root.Rotation=({back=180,up=-90,down=90})[key] or 0
 end
 return root
end
function W.portrait(parent,name,x,y,d)
 local root=shape(parent,"Miniature",x,y,d,d,"102439",d)
 local e=Instance.new("UIStroke",root) e.Color=hex("E6B975") e.Thickness=1.3
 local vf=Instance.new("ViewportFrame",root)
 vf.BackgroundTransparency=1 vf.Size=UDim2.fromScale(1,1) vf.Ambient=hex("C3D7EB")
 vf.LightColor=hex("FFF0CE") vf.LightDirection=Vector3.new(-.4,-.7,-.6)
 local cam=Instance.new("Camera",vf) cam.FieldOfView=32 vf.CurrentCamera=cam
 local m=V.place(vf,name,Vector3.zero,"319DFF",.16,"Focus")
 local r,sz=m:GetBoundingBox()
 cam.CFrame=CFrame.lookAt(r.Position+Vector3.new(.39,.61,1).Unit*math.max(sz.X,sz.Y,sz.Z)*2.22,r.Position)
end
function W.button(b,id,w,h,hot,enabled,picture,iconOnly)
 local model=picture or models[id]
 local k=keys[id]
 if not model and not k then return end
 local d=math.min(model and 38 or 22,h-12)
 local x=iconOnly and (w-d)/2 or w>=155 and 14 or 7
 if model then W.portrait(b,model,x,(h-d)/2,d)
 else W.symbol(b,k,x,(h-d)/2,d,not enabled and "789199" or hot and "644220" or "FFE1A3") end
 local t=b.Caption
 if iconOnly then t.Visible=false return end
 t.Position=off(x+d+5,2) t.Size=off(w-x-d-12,h-4)
 if w>=235 then t.TextXAlignment=Enum.TextXAlignment.Left t.Position+=off(6,0) t.Size-=off(6,0) end
end
function W.small(b,id)
 local k=keys[id] if not k then return end
 local root=shape(b,"Medal",0,0,34,34,"132737",18)
 W.symbol(root,k,7,7,20)
end
return W
