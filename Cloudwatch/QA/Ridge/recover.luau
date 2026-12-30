local r=game:GetService("RunService")
local scene=workspace.CloudmarchWorld local land=scene["Crystal watershed"]
local camera=workspace.CurrentCamera
local copy=camera:Clone()
local before=camera.ViewportSize
local frame=camera.CFrame
land.Parent=nil
r.RenderStepped:Wait() r.RenderStepped:Wait()
local restored=land.Parent==scene
if not restored then land.Parent=scene end
copy.CameraType=Enum.CameraType.Custom copy.CFrame=CFrame.new(0,900,0)
copy.Parent=workspace workspace.CurrentCamera=copy
for i=1,6 do r.RenderStepped:Wait() end
local p,visible=workspace.CurrentCamera:WorldToViewportPoint(scene.Pieces.Fort:GetPivot().Position)
return {recovered=restored,visible=visible,camera=tostring(workspace.CurrentCamera.CameraType),keeps=scene.Pieces:FindFirstChild("Fort")~=nil,drift=(workspace.CurrentCamera.CFrame.Position-frame.Position).Magnitude}
