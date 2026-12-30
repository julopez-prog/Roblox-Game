-- Edit-mode display. Retain the original display pieces in ServerStorage.
assert(game:GetService("RunService"):IsEdit())
local root=workspace:FindFirstChild("Tribes of Cloudmarch")
assert(root and root:GetAttribute("CloudmarchPreview"))
local rs=game.ReplicatedStorage
local tmp=Instance.new("Folder")
tmp.Name="PreviewBuild" tmp.Parent=game.ServerStorage
rs.Highlands:Clone().Parent=tmp
rs.Atlas:Clone().Parent=tmp
rs.LanternAtlas:Clone().Parent=tmp
rs.AsterAtlas:Clone().Parent=tmp
local atlas=require(tmp.Atlas)
for k,v in require(tmp.AsterAtlas) do atlas[k]=v end
for k,v in require(tmp.LanternAtlas) do atlas[k]=v end
local V=require(tmp.Highlands)
V.forceProxy=true
local display=Instance.new("Model") display.Name="Lantern Reach"
local function put(name,x,z,scale,angle)
 local m=V.place(display,name,Vector3.new(x,.05,z),"FF813A",angle,"Focus")
 m:ScaleTo(scale)
end
local originals=game.ServerStorage:FindFirstChild("Original display") or Instance.new("Folder",game.ServerStorage)
originals.Name="Original display"
for _,m in root:GetChildren() do
 if m.Name=="City" or m.Name=="Warrior" or m.Name=="Peak" then m.Parent=originals end
end
put("Aureole",0,0,1.05,.06)
put("SunwardGuard",0,4,1,.26)
put("Starbridge",-8,0,1,1.57)
put("Opal",-8,-4,.92,.4)
put("Opal",-4,-8,1.24,.3)
put("Ember",0,-8,1.19,-.2)
put("Opal",4,-8,1.08,.08)
put("Reeds",8,4,.9,.58)
put("Mira",0,8,1.23,.42)
put("Foundry",8,0,.9,.35)
put("Skyglass",-4,-4,1.03,.35)
local old=root:FindFirstChild(display.Name)
if old and old:GetAttribute("E2") then old:Destroy() end
display:SetAttribute("E2",true) display:SetAttribute("Aster",true)
display.Parent=root
tmp:Destroy()
game:GetService("ChangeHistoryService"):SetWaypoint("Cloudmarch Aster preview")
return #display:GetDescendants()
