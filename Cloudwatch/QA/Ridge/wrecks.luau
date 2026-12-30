local rs=game.ReplicatedStorage local I=require(rs.Islands)
local t={fx=Instance.new("Model")} local b={hp=0,maxHp=14,posts={["1"]=0,["2"]=0,["3"]=0}}
local n=0
local all=table.clone(require(rs.WreckAtlas))
for id,d in require(rs.FrontierAtlas) do if id:match("^Wreck") then all[id]=d end end
for id in all do
 local key=id:match("^Wreck(.+)_Focus$")
 local j=key:match("^Aurum") and 1 or key:match("^Facet") and 2 or key:match("^Timber") and 3 or 0
 local obj=I.structure(t,b,j,key,Vector3.zero,1)
 assert(obj:GetAttribute("Geometry")=="Blender" and obj:GetAttribute("HP")==0 and obj:GetAttribute("Design")==id,id)
 assert(obj.Sovereignty.OutlineColor==Color3.fromHex("FF453E") and obj:FindFirstChildWhichIsA("Fire",true) and obj:FindFirstChildWhichIsA("Smoke",true))
 n+=1
end
t.motionOff=true
local still=I.structure(t,b,1,"Aurum2",Vector3.zero,1)
assert(not still:FindFirstChildWhichIsA("Fire",true) and still:FindFirstChild("Ember"))
b.posts["1"]=3
local raid=I.structure(t,b,1,"Aurum2",Vector3.zero,1)
assert(raid:GetAttribute("State")=="Captured" and raid:GetAttribute("Design")=="Aurum2_Focus" and raid.Sovereignty.OutlineColor==Color3.fromHex("FF453E"))
t.fx:Destroy()
return {burning=n,still=true,raid=true}
