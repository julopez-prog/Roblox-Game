local a=game:GetService("AssetService")
local chart=workspace.CloudmarchWorld:FindFirstChild("Regional terrain",true)
local src=chart.WallSpan:FindFirstChildWhichIsA("MeshPart",true)
local step=game:GetService("RunService").RenderStepped
local stats=game:GetService("Stats")
local function measure(unique)
 local folder=Instance.new("Folder") folder.Name="Wall profile" folder.Parent=workspace
 local mem=stats:GetTotalMemoryUsageMb()
 local meshes={}
 local ok,val=pcall(function()
  local start=os.clock()
  for i=0,99 do
   local o
   if unique then
    local mesh=assert(a:CreateEditableMeshAsync(src.MeshContent,{FixedSize=true}))
    table.insert(meshes,mesh)
    o=a:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
   else o=src:Clone() end
   o.Anchored=true o.CanCollide=false o.CanQuery=false o.Size=src.Size*.44
   o.CFrame=src.CFrame*CFrame.new((i%10-5)*1.88,2,math.floor(i/10)-5) o.Parent=folder
  end
  local build=(os.clock()-start)*1000
  task.wait(.3)
  local times={}
  for i=1,40 do times[i]=step:Wait()*1000 end table.sort(times)
  return {count=#folder:GetChildren(),buildMs=build,medianFrameMs=times[20],p95FrameMs=times[38],clientDeltaMB=stats:GetTotalMemoryUsageMb()-mem}
 end)
 folder:Destroy() for _,m in meshes do m:Destroy() end
 if not ok then return {problem=tostring(val)} end
 return val
end
local linked=measure(false)
task.wait(.5)
return {shared=linked,distinct=measure(true)}
