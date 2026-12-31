local m=Instance.new("Model") m.Name="ImpactCheck" m.WorldPivot=CFrame.new() m.Parent=workspace
local D=require(game.ReplicatedStorage.Bastion)
local peak=0
for j=1,20 do
 D.burst(m,nil,j%2==0)
 peak=math.max(peak,#m:GetDescendants()) task.wait(.11)
end
task.wait(1)
local n=#m:GetDescendants() m:Destroy() assert(n==0)
return {impacts=20,peak=peak,residue=n}
