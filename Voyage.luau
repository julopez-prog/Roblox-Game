local R=require(script.Parent.TideRules)
local G={}
function G.new()
 local s={tiles={},fleet={},practice=true,turn=1,streak={0,0},rev=0}
 local rng=Random.new(782)
 for i=1,256 do
  local x,y=(i-1)%16+1,math.ceil(i/16)
  local v=rng:NextNumber()
  local lane=x==4 or x==8 or x==13 or y==5 or y==9 or y==12
  s.tiles[i]={id=i,x=x,y=y,rock=not lane and v<.18,reef=not lane and v>=.18 and v<.28}
 end
 for _,i in {68,136,189} do s.tiles[i].owner=0 end
 for k,i in {180,200,221,45,56,20} do
  local t=s.tiles[i]
  t.rock=false t.reef=false
  s.fleet[k]={tile=i,start=i,hp=10,max=10,power=2,guard=2,range=1,team=k<=3 and 1 or 2}
 end
 return s
end
function G.at(s,id)
 for k,u in s.fleet do if u.tile==id and u.hp>0 then return k end end
end
local function dist(a,b) return math.abs(a.x-b.x)+math.abs(a.y-b.y) end
function G.options(s,k)
 local u=s.fleet[k]
 local out={}
 if not u or u.hp<=0 or u.spent or s.result then return out end
 local t=s.tiles[u.tile]
 if t.owner and t.owner~=u.team and u.start==u.tile then out[u.tile]="Light" end
 local board={}
 for i,p in s.tiles do board[i]=table.clone(p) board[i].occupied=G.at(s,i) end
 for j,e in s.fleet do
  if e.team~=u.team and e.hp>0 then
   for i,p in board do
    if dist(p,board[e.tile])==1 then p.control=e.team end
   end
   if dist(t,board[e.tile])==1 then out[e.tile]="Fire" end
  end
 end
 if u.moved then return out end
 local q={{u.tile,3}}
 local seen={[u.tile]=true}
 for _,pair in ipairs(q) do
  local i,b=pair[1],pair[2]
  for _,id in {i-16,i+16,i-1,i+1} do
   if not seen[id] then
    local pos,left=R.route(board,i,{id},b,s.turn,u.team)
    if pos then
     seen[id]=true out[id]="Sail"
     if left>0 then table.insert(q,{id,left}) end
    end
   end
  end
 end
 return out
end
function G.preview(s,k,id)
 return R.exchange(s.fleet[k],s.fleet[G.at(s,id)],1,1)
end
function G.act(s,team,k,id)
 local u=s.fleet[k]
 if not u or u.team~=team then return false end
 local op=G.options(s,k)[id]
 if not op then return false end
 if op=="Sail" then u.tile=id u.moved=true
 elseif op=="Fire" then
  local e=s.fleet[G.at(s,id)]
  local v=G.preview(s,k,id)
  u.hp=v.attacker e.hp=v.defender u.spent=true
 else s.tiles[id],s.fleet[k]=R.capture(u,s.tiles[id]) end
 s.rev+=1
 return true
end
function G.count(s,team)
 local n=0
 for _,t in s.tiles do if t.owner==team then n+=1 end end
 return n
end
local function ai(s,k)
 local u=s.fleet[k]
 for step=1,2 do
  local best,cost=nil,1000
  for id,op in G.options(s,k) do
   local c=op=="Light" and -20 or op=="Fire" and -10 or 999
   if op=="Sail" then
    for _,t in s.tiles do
     if t.owner and t.owner~=2 then c=math.min(c,dist(s.tiles[id],t)) end
    end
   end
   if c<cost or (c==cost and id<(best or 257)) then best,cost=id,c end
  end
  if not best or cost==999 then break end
  G.act(s,2,k,best)
 end
end
function G.finish(s)
 if s.result then return end
 for k=4,6 do ai(s,k) end
 local points={0,0}
 for team=1,2 do
  local n=G.count(s,team)
  s.streak[team]=R.signal(s.streak[team],n,s.turn)
  points[team]=n*100
  if s.streak[team]>=3 and not s.practice then s.result=team==1 and "Victory" or "Defeat" end
 end
 for _,u in s.fleet do
  points[u.team]+=u.hp
  u.start=u.tile u.spent=false u.moved=false
 end
 if s.turn==30 then
  s.result=s.result or (points[1]==points[2] and "Draw" or points[1]>points[2] and "Victory" or "Defeat")
 elseif not s.result then s.turn+=1 end
 s.rev+=1
end
return G
