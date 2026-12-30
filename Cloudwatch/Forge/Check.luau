-- In a disposable Studio edit session, run once from the Command Bar.
-- The expected result is 128 designs, an empty failure list, 65868 triangles and true.
local rs=game.ReplicatedStorage
local code=rs.Highlands:Clone()
code.Parent=rs
local v=require(code)
local f=Instance.new("Folder")
local total,failed,tri=0,{},0
for k,vv in require(rs.Atlas) do
 local i,name,lod=k:match("^(%d?)(.-)_(%w+)$")
 local m=v.place(f,name,Vector3.zero,({"FF813A","B87BF7","328BF9","EF4162"})[tonumber(i) or 1],0,lod)
 if m:GetAttribute('Geometry')~="Blender" or m:GetAttribute('Design')~=k then table.insert(failed,k) end
 total+=1 tri+=vv[1] m:Destroy()
end
v.forceProxy=true
local bike=v.place(f,'Rider',Vector3.zero,'FF813A',0,'Focus')
local fallback=bike:GetAttribute('Geometry')=='Proxy' and bike:GetExtentsSize().X<3.2
f:Destroy() code:Destroy()
print(total, #failed, tri, fallback)
return {total,failed,tri,fallback}
