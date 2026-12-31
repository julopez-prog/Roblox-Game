-- Server-only matchmaking and season settlement. Test, Studio and production never share a ladder.
local F=require(script.Parent.Fronts)
local L=require(script.Parent.League)
local H={}
local players=game:GetService("Players")
local data=game:GetService("DataStoreService")
local studio=game:GetService("RunService"):IsStudio()
local now=function() return workspace:GetServerTimeNow() end
function H.start(trial,offline)
 assert(game:GetService("RunService"):IsServer())
 local prefix=trial and "Test"..trial or studio and "Studio" or "Live"
 local ds=not offline and data:GetDataStore("SkyLedger_1",prefix)
 local function ordered(season) return data:GetOrderedDataStore("SkyRatings_1",prefix.."_"..season) end
 local matches,queue,busy,last,profiles,queueKeys={},{},{},{},{},{}
 local cache,refreshing=nil,false
 local function leaders(season)
  if not ds then return end
  if cache and cache.season==season and os.clock()<cache.untilTime then return cache end
  if refreshing then return cache and cache.season==season and cache or nil end
  refreshing=true
  local ok,res=pcall(function()
   local rows,ranks={},{}
   local pages=ordered(season):GetSortedAsync(false,100)
   local n=0
   for page=1,5 do
    for _,entry in pages:GetCurrentPage() do
     n+=1 ranks[entry.key]=n
     if n<=10 then table.insert(rows,{n,entry.key,entry.value}) end
    end
    if pages.IsFinished or page==5 then break end
    pages:AdvanceToNextPageAsync()
   end
   if #rows>0 then
    local ids={} for _,row in rows do table.insert(ids,tonumber(row[2])) end
    local names={}
    pcall(function()
     for _,info in game:GetService("UserService"):GetUserInfosByUserIdsAsync(ids) do names[tostring(info.Id)]=info.Username end
    end)
    for _,row in rows do row[2]=names[row[2]] or "Commander "..row[2] end
   end
   return {rows=rows,ranks=ranks,season=season,untilTime=os.clock()+60}
  end)
  refreshing=false
  if ok then cache=res return cache end
 end
 local function profile(p)
  local key=tostring(p.UserId) local season=L.season()
  local a=profiles[p]
  if not a or a.season~=season then
   a=ds and ds:UpdateAsync(key,function(old) return L.refresh(old,season) end) or L.fresh(season)
   profiles[p]=a
  end
  local list=leaders(season)
  local rank=list and list.ranks[key]
  local tier,div=L.rank(a.score,rank)
  if tier==8 and a.peak<8 then
   a=ds:UpdateAsync(key,function(old)
    if old.season==season and old.score>=4000 then old.peak=8 end
    return old
   end)
   profiles[p]=a
  end
  return {score=a.score,peak=a.peak,tier=tier,division=div,rank=rank,top=list and list.rows,season=season,
   games=a.games,wins=a.wins,gold=a.gold,wood=a.wood,crates=a.crates,laurels=a.laurels,offline=not ds}
 end
 local saving=0
 local function settle(gameState)
  local m=gameState.model
  if not m.winner or gameState.done then return end
  gameState.done=true
  if not m.r.ranked then return end
  for k,p in gameState.humans do
   local key=tostring(p.UserId)
   local loot={gold=20,wood=20}
   local season=gameState.season
   gameState.receipts[p]="Saving result…"
   saving+=1
   task.spawn(function()
    for attempt=1,4 do
     local ok,value=pcall(function()
      local function apply(old) return L.settle(old,season,gameState.id,k==m.winner,m.winner==0,loot) end
      local a=ds and ds:UpdateAsync(key,apply) or apply(profiles[p])
      if ds and a.season==season then ordered(season):SetAsync(key,a.score) end
      return a
     end)
     if ok then
      cache=nil
      if p.Parent then profiles[p]=value end
      gameState.receipts[p]=(ds and "Rating saved · " or "Session rating · ")..value.score
      break
     end
     if attempt==4 then gameState.receipts[p]="Could not confirm rating. Check Leagues."
     else task.wait(attempt*1.5) end
    end
    saving-=1
   end)
  end
 end
 local function clock(m)
  m.due=m.r.Clock>0 and now()+m.r.Clock or nil
  if m.r.Bots>0 and m.k~=1 then m.due=now()+(m.r.Speed=="Fast" and .08 or .64) end
 end
 local function start(r,a,b,lesson)
  local m=F.new(r,math.random(1,1000000),lesson)
  local g={model=m,humans={a,b},season=L.season(),id=game:GetService("HttpService"):GenerateGUID(false),receipts={}}
  matches[a]=g
  if b then matches[b]=g end
  clock(m)
 end
 local function clear(p)
  local key=queueKeys[p]
  if key and queue[key]==p then queue[key]=nil end
  queueKeys[p]=nil
 end
 local function leave(p)
  clear(p)
  local g=matches[p]
  if not g then return end
  local m=g.model
  if not m.winner then m.winner=g.humans[1]==p and 2 or 1 m.rev+=1 end
  settle(g) matches[p]=nil
 end
 local function handle(p,op,a)
  if op=="League" then return profile(p) end
  if op=="Leave" then leave(p) return {closed=true} end
  if op=="Start" and not matches[p] and not queueKeys[p] and type(a)=="table" then
   local r=F.rules(a.mode,a)
   if not r then return {error="Choose valid rules."} end
   if r.Opponents=="PvP" then
    local key=F.signature(r)
    local other=queue[key]
    if other and other~=p and other.Parent==players then
     clear(other)
     if math.random(2)==1 then start(r,other,p) else start(r,p,other) end
    else queue[key]=p queueKeys[p]=key end
   else start(r,p,nil,a.lesson==true) end
  end
  local g=matches[p]
  if not g then return queueKeys[p] and {waiting=true} or {closed=true} end
  local m=g.model local k=g.humans[1]==p and 1 or 2
  local problem
  if op=="Order" and type(a)=="table" then
   if a.rev~=m.rev or a.match~=g.id then problem="Board changed. Select again."
   else
    local turn,round=m.k,m.turn
    local ok,why=F.order(m,k,a.op,a.i,a.j)
    if not ok then problem=why end
    if turn~=m.k or round~=m.turn then clock(m) end
    settle(g)
   end
  end
  if op=="Poll" and a==m.rev and not m.winner then return {same=true} end
  local v=F.view(m,k) v.problem=problem v.match=g.id v.receipt=g.receipts[p]
  v.rival=g.humans[3-k] and g.humans[3-k].Name or "AI"
  return v
 end
 local rpc=Instance.new("RemoteFunction") rpc.Name="SkyHarbour"
 rpc.OnServerInvoke=function(p,op,a)
  if busy[p] or os.clock()-(last[p] or -10)<.07 then return {retry=true} end
  last[p]=os.clock() busy[p]=true
  local ok,value=pcall(handle,p,op,a)
  busy[p]=nil
  if ok then return value end
  warn("SkyHarbour",value)
  return {error="Connection interrupted. Retry."}
 end
 rpc.Parent=script.Parent
 players.PlayerRemoving:Connect(function(p)
  leave(p) profiles[p]=nil last[p]=nil busy[p]=nil
 end)
 task.spawn(function()
  while task.wait(.1) do
   local seen={}
   for _,g in matches do
    local m=g.model
    if seen[g] or m.winner or not m.due or now()<m.due then continue end
    seen[g]=true
    if m.r.Bots>0 and m.k~=1 then F.bot(m) else F.order(m,m.k,"End") end
    clock(m) settle(g)
   end
  end
 end)
 game:BindToClose(function()
  local deadline=os.clock()+20
  while saving>0 and os.clock()<deadline do task.wait(.1) end
 end)
end
return H
