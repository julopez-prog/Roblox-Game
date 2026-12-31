local remote=game.ReplicatedStorage:WaitForChild("SkyHarbour")
local log=game.ReplicatedStorage:WaitForChild("TrialLog")
local function call(...)
 task.wait(.23)
 return remote:InvokeServer(...)
end
local ok,out=pcall(function()
 local v=call("Start",{mode="Dominion",Opponents="PvP",Size=60})
 while v.waiting do v=call("Poll") end
 assert(v.k and v.r.ranked and v.r.Size==60 and #v.villages==12,"Missing match")
 local id=v.match
 local function order(k,i,j)
  local res=call("Order",{op=k,i=i,j=j,rev=v.rev,match=id})
  assert(res.rev>v.rev and not res.problem,res.problem or "No commit")
  v=res
 end
 while v.k~=v.active do v=call("Poll") end
 local home=v.home
 local first=next(v.options)
 local nextTile=next(v.options[first])
 assert(first and nextTile)
 order("March",tonumber(first),tonumber(nextTile))
 assert(v.autoCollect and v.autoResearch and v.sites[tostring(home+v.r.Size*2)].stock==0 and v.gold>=10,"Missing initial auto-collection")
 order("Upgrade",home+v.r.Size*2)
 assert(v.sites[tostring(home+v.r.Size*2)].level==2)
 order("End")
 if v.k==2 then
  assert(call("Leave").closed)
  local p=call("League")
  assert(p.score==0 and p.games==1,"Loss not settled")
  return "2 played, upgraded, conceded, verified protection"
 end
 repeat v=call("Poll") until v.winner and v.receipt~="Saving result…"
 assert(v.winner==1)
 local profile=call("League")
 assert(profile.score==40 and profile.wins==1,tostring(profile.score))
 return "1 played, upgraded and won +40"
end)
log:FireServer(ok,out)
