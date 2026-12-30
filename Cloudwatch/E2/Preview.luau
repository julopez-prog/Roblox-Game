-- Populate the remaining empty field tiles and preserve the original Phoenix and clouds.
assert(game:GetService("RunService"):IsEdit())
local root=workspace:FindFirstChild("Tribes of Cloudmarch")
assert(root and root:GetAttribute("CloudmarchPreview"))
local rs=game.ReplicatedStorage
local tmp=Instance.new("Folder")
tmp.Name="PreviewBuild" tmp.Parent=game.ServerStorage
rs.Highlands:Clone().Parent=tmp
rs.Atlas:Clone().Parent=tmp
rs.LanternAtlas:Clone().Parent=tmp
local atlas=require(tmp.Atlas)
for k,v in require(tmp.LanternAtlas) do atlas[k]=v end
local V=require(tmp.Highlands)
V.forceProxy=true
local display=Instance.new("Model") display.Name="Lantern Reach"
local function put(name,x,z,scale,angle)
 local m=V.place(display,name,Vector3.new(x,.05,z),"FF813A",angle,"Focus")
 m:ScaleTo(scale)
end
put("Mira",0,8,1.23,.42)
put("Foundry",8,0,.9,.35)
put("Skyglass",-4,-4,1.03,.35)
local old=root:FindFirstChild(display.Name)
if old and old:GetAttribute("E2") then old:Destroy() end
display:SetAttribute("E2",true)
display.Parent=root
tmp:Destroy()
game:GetService("ChangeHistoryService"):SetWaypoint("Cloudmarch E2 village and preview")
return #display:GetDescendants()
