-- Studio preview. Replace both URIs with approved asset IDs for a published build.
local art="rbxasset://textures/TidewatchM1/Harbor.png"
local audio="rbxasset://sounds/TidewatchM1/TurnBell.wav"
local function make(class,parent,props)
 local o=Instance.new(class)
 for key,value in props do o[key]=value end
 o.Parent=parent
 return o
end
local U=UDim2.new
local rgb=Color3.fromHex
local navy=rgb("092336")
local amber=rgb("FFBF57")
local white=rgb("FFF4D7")
return function(hud)
 local bell=make("AudioPlayer",hud,{Name="TurnBell",Asset=audio,Volume=.6})
 local speakers=make("AudioDeviceOutput",hud,{Name="Speakers"})
 make("Wire",bell,{SourceInstance=bell,TargetInstance=speakers})
 local function ring()
  if bell.IsReady and bell.Volume>0 then
   bell:Stop()
   bell.TimePosition=0
   bell:Play()
  end
 end
 local function button(parent,name,text,pos,size)
  local b=make("TextButton",parent,{Name=name,Text=text,Position=pos,Size=size,Font=Enum.Font.GothamBold,
   TextColor3=navy,BackgroundColor3=amber,TextSize=15,BorderSizePixel=0})
  make("UICorner",b,{CornerRadius=UDim.new(0,10)})
  return b
 end
 local toggle=button(hud,"Audio","Bell on",U(1,-72,.5,31),U(0,65,0,35))
 toggle.TextSize=12
 toggle.Activated:Connect(function()
  bell.Volume=bell.Volume==0 and .6 or 0
  toggle.Text=bell.Volume==0 and "Muted" or "Bell on"
  ring()
 end)
 local cover=make("ScreenGui",hud.Parent,{Name="HarborTitle",DisplayOrder=15,ResetOnSpawn=false,ScreenInsets=Enum.ScreenInsets.None})
 local bg=make("ImageLabel",cover,{Name="Harbor",Image=art,ScaleType=Enum.ScaleType.Crop,Size=U(1,0,1,0),BackgroundColor3=navy,BorderSizePixel=0,Active=true})
 local shade=make("Frame",bg,{Size=U(1,0,1,0),BackgroundColor3=navy,BorderSizePixel=0})
 make("UIGradient",shade,{Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.02),NumberSequenceKeypoint.new(.4,.26),NumberSequenceKeypoint.new(.78,1),NumberSequenceKeypoint.new(1,1)})})
 local function line(name,text,y,h,color)
  local t=make("TextLabel",shade,{Name=name,Text=text,BackgroundTransparency=1,Position=U(.105,0,y,0),Size=U(.46,0,h,0),TextColor3=color,Font=Enum.Font.GothamBold,TextXAlignment=Enum.TextXAlignment.Left,TextScaled=true})
  return t
 end
 local tag=line("Log","THE   REEF   CAMPAIGN     /     01",.285,.039,amber)
 make("UITextSizeConstraint",tag,{MaxTextSize=17})
 line("Title","TIDEWATCH",.345,.14,white)
 local sub=line("Mission","Three beacons. Two fleets. One tide.",.49,.055,white)
 make("UITextSizeConstraint",sub,{MaxTextSize=23})
 local play=button(shade,"Launch","SET SAIL",U(.105,0,.625,0),U(.25,0,.12,0))
 make("UISizeConstraint",play,{MinSize=Vector2.new(130,40),MaxSize=Vector2.new(235,58)})
 hud.Enabled=false
 play.Activated:Connect(function()
  cover:Destroy()
  hud.Enabled=true
  ring()
 end)
 return ring
end
