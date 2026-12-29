local rs=game:GetService("ReplicatedStorage")
local R=require(rs:WaitForChild("Realm"))
local sessions={}
game.Players.PlayerRemoving:Connect(function(player) sessions[player]=nil end)
local remote=Instance.new("RemoteFunction")
remote.Name="CloudOrders"
remote.OnServerInvoke=function(player,rev,op,a,b)
 local session=sessions[player]
 if not session then session={best=0} sessions[player]=session end
 local s=session.state
 if op=="New" and (not s or s.rev==rev) then
  local fresh=R.new()
  fresh.rev=s and s.rev+1 or 1
  s=fresh session.state=s
 elseif s and type(op)=="string" then
  R.apply(s,rev,op,a,b)
 end
 if not s then return nil,session.best end
 if s.over then session.best=math.max(session.best,R.score(s,1)) end
 return R.view(s),session.best
end
remote.Parent=rs
