-- Execute only in Studio Edit, where procedural Part geometry survives a file save.
assert(game:GetService("RunService"):IsEdit())
local server=game.ServerStorage
local archive=server:FindFirstChild("LegacyPreview") or Instance.new("Folder")
archive.Name="LegacyPreview" archive.Parent=server
local M=game.ReplicatedStorage.Highlands:Clone()
M.Parent=game.ReplicatedStorage
local V=require(M)
V.forceProxy=true
local root=Instance.new("Model") root.Name="Tribes of Cloudmarch"
local vec=Vector3.new
V.scene(root,1)
for i=1,30 do
 local a=i*math.pi/15
 local r=12+math.sin(i*14)*1.4
 local p=vec(math.sin(a)*r,-2.8+math.cos(i*9)*.53,math.cos(a)*r)
 local m=V.place(root,"Cloud",p,nil,a)
 m:ScaleTo(1.32)
end
local cam=workspace.CurrentCamera
for _,o in workspace:GetChildren() do
 if o.Name=="Tidewatch" and o:IsA("Model") then o.Parent=archive
 elseif o.Name==root.Name and o:GetAttribute("CloudmarchPreview") then o:Destroy() end
end
local spawn=workspace:FindFirstChild("Spawn")
if spawn and spawn:IsA("SpawnLocation") then spawn.Transparency=1 for _,o in spawn:GetChildren() do if o:IsA("Decal") then o.Transparency=1 end end end
root:SetAttribute("CloudmarchPreview",true) root.Parent=workspace
cam.FieldOfView=35 cam.CFrame=CFrame.lookAt(vec(17,21,32),vec(0,.5,0)) cam.Focus=CFrame.new(0,1,0)
local light=game.Lighting
light.ClockTime=15 light.Brightness=2.3 light.Ambient=Color3.fromHex("617080") light.OutdoorAmbient=Color3.fromHex("98A9BE")
light.GlobalShadows=true
M:Destroy()
return {#root:GetDescendants(),#archive:GetChildren()}
