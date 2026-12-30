-- Keep the R4 Phoenix, clouds, camera and board. Reuse empty foreground tiles for E1 examples.
assert(game:GetService("RunService"):IsEdit())
local root=workspace:FindFirstChild("Tribes of Cloudmarch")
assert(root and root:GetAttribute("CloudmarchPreview"))
local rs=game.ReplicatedStorage
local tmp=Instance.new("Folder")
tmp.Name="PreviewBuild" tmp.Parent=game.ServerStorage
rs.Highlands:Clone().Parent=tmp
rs.Atlas:Clone().Parent=tmp
rs.E1Atlas:Clone().Parent=tmp
local atlas=require(tmp.Atlas)
for k,v in require(tmp.E1Atlas) do atlas[k]=v end
local V=require(tmp.Highlands)
V.forceProxy=true
local display=Instance.new("Model") display.Name="First settlement"
local function put(name,x,z,scale,angle)
 local m=V.place(display,name,Vector3.new(x,.05,z),"FF813A",angle,"Focus")
 m:ScaleTo(scale)
end
put("Forester",-4,4,.97,-.38)
put("Storehouse",4,4,.91,.1)
local old=root:FindFirstChild(display.Name)
if old and old:GetAttribute("E1") then old:Destroy() end
display:SetAttribute("E1",true)
display.Parent=root
tmp:Destroy()
game:GetService("ChangeHistoryService"):SetWaypoint("Cloudmarch E1 village and preview")
return #display:GetDescendants()
