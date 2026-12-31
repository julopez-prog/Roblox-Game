-- Local 3D world. A transparent UI rectangle only defines safe input bounds.
local Stage={}
local Run=game:GetService("RunService")
local light=game:GetService("Lighting")
local V=require(script.Parent.Highlands)
local v,cf=Vector3.new,CFrame.new
-- A single surface pass for both the battlefield and the regional map.
-- The baked face colours already carry variation. Preserve those tints.
local wood={Granary=true,TimberMill=true,TerraceFarm=true,Wharf=true,LogCart=true,Starbridge=true,Market=true,Palisade=true}
function Stage.finish(model,key)
 local wet=key=="Torrent"
 local vapor=key=="Mist"
 local timber=wood[key] or key:match("^Timber") or key:match("^Bore") or key:match("^Aurum")
 model:SetAttribute("Design",key)
 for _,o in model:GetDescendants() do
  if o:IsA("BasePart") then
   local c=o.Color
   if wet then
    o.Material=Enum.Material.Glass o.Reflectance=.04 o.Transparency=.04
   elseif vapor then
    o.CastShadow=false
   elseif timber and c.R>c.B*1.24 and c.R>=c.G then
    o.Material=Enum.Material.Wood
   elseif c.B>c.R*1.6 and c.G>c.R*1.4 then
    o.Material=Enum.Material.Metal
   else o.Material=Enum.Material.Slate end
  end
 end
 return model
end
function Stage.open(self)
 self.scene=Instance.new("Model") self.scene.Name="CloudmarchWorld"
 self.scene.Parent=workspace
 self.view.ImageTransparency=1
 self.archived={}
 for _,o in workspace:GetChildren() do
  if o.Name=="Tribes of Cloudmarch" or o.Name=="Spawn" then
   table.insert(self.archived,o) o.Parent=nil
  end
 end
 self.camera=workspace.CurrentCamera
 local c=self.camera
 self.oldCamera={c.CameraType,c.CFrame,c.FieldOfView,c.Focus}
 self.oldLight={}
 for k,val in {ClockTime=15.1,Ambient=Color3.fromRGB(100,110,130),OutdoorAmbient=Color3.fromRGB(139,151,165),Brightness=2.35,GlobalShadows=true,EnvironmentDiffuseScale=.5,EnvironmentSpecularScale=.65,FogStart=135,FogEnd=350,FogColor=Color3.fromRGB(119,165,181)} do
  self.oldLight[k]=light[k] light[k]=val
 end
 local deck=V.box(self.scene,v(0,-26,0),v(1550,2,1550),"285069")
 deck.Material=Enum.Material.Slate deck.CastShadow=false deck.Name="Cloud shadow"
 self.deck=deck
 self.halo=Instance.new("BloomEffect")
 self.halo.Name="Beacon glint" self.halo.Size=15 self.halo.Intensity=.12 self.halo.Threshold=1.28
 self.halo.Parent=light
 self.tone=Instance.new("ColorCorrectionEffect",light)
 self.tone.Name="Evening light" self.tone.Saturation=.045 self.tone.Contrast=.04
 c.CameraType=Enum.CameraType.Scriptable
 self.watch=Run.PreRender:Connect(function()
  local current=workspace.CurrentCamera
  if current and self.desired and not self.inHarbour then
   if current.CameraType~=Enum.CameraType.Scriptable then current.CameraType=Enum.CameraType.Scriptable end
   if current~=self.camera or current.ViewportSize~=self.size then self.camera=current self:layout() end
   if current.CFrame~=self.desired then current.CFrame=self.desired end
   if self.scene.Parent~=workspace then self.scene.Parent=workspace end
   if self.full and self.land and not self.retire and not self.land.Parent then self.land.Parent=self.scene end
  end
 end)
end
function Stage.camera(self,cam)
 local c=workspace.CurrentCamera
 if not c then return end
 local frame=self.view local sz=frame.AbsoluteSize
 local full=c.ViewportSize
 if full.Y<10 or sz.Y<10 then return end
 self.size=full
 local focus=self.chartFocus or v(self.center.X,self.full and -1.12 or .42,self.center.Y)
 local d=(cam.CFrame.Position-focus).Magnitude
 local ratio=math.tan(math.rad(cam.FieldOfView*.5))*full.Y/sz.Y
 local fov=math.clamp(math.deg(math.atan(ratio))*2,5,108)
 local offset=frame.AbsolutePosition-frame.Parent.AbsolutePosition+sz*.5-full*.5-Vector2.new(0,math.min(49,sz.Y*.068))
 local px=2*d*math.tan(math.rad(fov*.5))/full.Y
 local pose=cam.CFrame*cf(-offset.X*px,offset.Y*px,0)
 self.desired=pose
 c.CameraType=Enum.CameraType.Scriptable c.FieldOfView=fov c.CFrame=pose c.Focus=cf(focus)
 self.unit=1/px
end
function Stage.close(self)
 self.watch:Disconnect()
 self.scene:Destroy()
 for _,o in self.archived do o.Parent=workspace end
 self.halo:Destroy() self.tone:Destroy()
 for k,val in self.oldLight do light[k]=val end
 local c=workspace.CurrentCamera
 if c then c.CameraType,c.CFrame,c.FieldOfView,c.Focus=table.unpack(self.oldCamera) end
end
return Stage
