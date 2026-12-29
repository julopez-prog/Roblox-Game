local rs=game.ReplicatedStorage
local G=require(rs.Voyage)
local remote=rs.HarborOrders
local s=G.new()
local moves,fires,lights=0,0,0
local function verify(a)
 assert(s.rev==a.rev and s.turn==a.turn and a.result==s.result)
 for i,u in s.fleet do
  local other=a.fleet[i]
  assert(other.hp==u.hp and u.tile==other.tile and u.spent==other.spent and u.moved==other.moved)
 end
 for i,t in s.tiles do assert(a.tiles[i].owner==t.owner and a.tiles[i].rock==t.rock and a.tiles[i].reef==t.reef) end
 for i=1,2 do assert(s.streak[i]==a.streak[i]) end
end
verify(remote:InvokeServer())
verify(remote:InvokeServer(0,"Order",4,29))
verify(remote:InvokeServer(0,"Order",1,1))
verify(remote:InvokeServer(-1,"End"))
for turn=1,30 do
 for k=1,3 do
  for step=1,2 do
   local best,cost=nil,1000
   local opts=G.options(s,k)
   for id,op in opts do
    local c=op=="Light" and -20 or op=="Fire" and -10 or 999
    if op=="Sail" then
     local a=s.tiles[id]
     for _,b in s.tiles do
      if b.owner and b.owner~=1 then c=math.min(c,math.abs(a.x-b.x)+math.abs(a.y-b.y)) end
     end
    end
    if c<cost then best,cost=id,c end
   end
   if not best or cost==999 then break end
   local rev=s.rev
   if opts[best]=="Fire" then fires+=1 elseif opts[best]=="Light" then lights+=1 else moves+=1 end
   assert(G.act(s,1,k,best))
   verify(remote:InvokeServer(rev,"Order",k,best))
  end
 end
 local rev=s.rev
 G.finish(s)
 verify(remote:InvokeServer(rev,"End"))
end
assert(s.result and s.turn==30 and lights>0 and fires>0)
return {s.result,s.turn,moves,fires,lights,s.rev}
