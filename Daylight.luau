local L=game:GetService("Lighting")
local T=workspace.Terrain
local tweens=game:GetService("TweenService")
local function effect(kind,props)
 local obj=Instance.new(kind)
 obj.Name="Tidewatch"..kind
 for k,v in props do obj[k]=v end
 obj.Parent=L
 return obj
end
return function(q)
 L.ClockTime=14.3 L.GeographicLatitude=27 L.Brightness=1.72
 L.GlobalShadows=q.shadows L.ShadowSoftness=.36
 L.Ambient=Color3.fromRGB(85,97,113)
 L.OutdoorAmbient=Color3.fromRGB(137,151,161)
 L.EnvironmentDiffuseScale=.55 L.EnvironmentSpecularScale=.8
 effect("Atmosphere",{Density=.19,Haze=1.25,Glare=.19,Color=Color3.fromRGB(203,231,246),Decay=Color3.fromRGB(255,221,168)})
 effect("SunRaysEffect",{Enabled=q.rays,Intensity=.055,Spread=.75})
 local dof=effect("DepthOfFieldEffect",{Enabled=q.dof,FocusDistance=180,InFocusRadius=38,NearIntensity=.04,FarIntensity=.09})
 local blur=effect("BlurEffect",{Size=0})
 local waterArea=CFrame.new(100,16,0)
 local extent=Vector3.new(480,8,400)
 -- Only populate empty terrain in this local sandbox.
 local region=Region3.new(waterArea.Position-extent/2,waterArea.Position+extent/2)
 local _,occupancy=T:ReadVoxels(region,4)
 for _,column in ipairs(occupancy) do
  for _,row in column do
   for _,v in row do if v>0 then return function() end end end
  end
 end
 T.WaterColor=Color3.fromRGB(4,65,84)
 T.WaterTransparency=q.shadows and .88 or .56 T.WaterReflectance=q.shadows and .23 or .12
 T.WaterWaveSize=q.shadows and .065 or .012 T.WaterWaveSpeed=8
 T:FillBlock(waterArea,extent,Enum.Material.Water)
 local last
 return function(dist,motion)
  if not motion then blur.Size=0 end
  if last and math.abs(last-dist)<.05 then return end
  if last and motion and q.blur and math.abs(last-dist)>14 then
   blur.Size=3
   tweens:Create(blur,TweenInfo.new(.16),{Size=0}):Play()
  end
  last=dist
  if q.dof then tweens:Create(dof,TweenInfo.new(.21),{FocusDistance=dist}):Play() end
 end
end
