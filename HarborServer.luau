local rs=game:GetService("ReplicatedStorage")
local players=game:GetService("Players")
local G=require(rs.Voyage)
local preview=workspace:FindFirstChild("Tidewatch")
if preview then preview:Destroy() end
local games={}
players.PlayerRemoving:Connect(function(player) games[player]=nil end)
local remote=Instance.new("RemoteFunction")
remote.Name="HarborOrders"
remote.OnServerInvoke=function(player,rev,op,k,id)
 local s=games[player]
 if not s then s=G.new() games[player]=s end
 if rev~=s.rev then return s end
 if op=="Restart" and s.result then
  local fresh=G.new()
  fresh.rev=s.rev+1
  games[player]=fresh
  return fresh
 end
 if s.result then return s end
 if op=="Mode" and s.turn==1 then
  s.practice=not s.practice
  s.rev+=1
 elseif op=="End" then G.finish(s)
 elseif op=="Order" and type(k)=="number" and k>=1 and k<=3 and k%1==0
  and type(id)=="number" and id>=1 and id<=256 and id%1==0 then
  G.act(s,1,k,id)
 end
 return s
end
remote.Parent=rs
