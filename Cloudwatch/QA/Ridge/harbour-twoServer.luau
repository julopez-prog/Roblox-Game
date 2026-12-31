local ss=game:GetService("StudioTestService")
local t={}
local log=Instance.new("RemoteEvent")
log.Name="TrialLog"
log.OnServerEvent:Connect(function(p,ok,s)
 table.insert(t,p.Name.." "..tostring(ok).." "..tostring(s))
 if #t>=2 then ss:EndTest(table.concat(t," / ")) end
end)
log.Parent=game.ReplicatedStorage
task.delay(55,function() ss:EndTest("timeout "..table.concat(t," / ")) end)
