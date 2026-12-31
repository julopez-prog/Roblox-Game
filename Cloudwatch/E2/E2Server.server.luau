-- The campaign uses a scriptable camera. Never start the avatar respawn loop.
game:GetService("Players").CharacterAutoLoads=false
local rs=game.ReplicatedStorage
local Reach=require(rs:WaitForChild("Reach"))
local G=require(rs:WaitForChild("Watershed"))
local W=require(rs:WaitForChild("VillageWorld"))
local studio=game:GetService("RunService"):IsStudio()
local trial=studio and script:GetAttribute("Trial")
local mode=studio and "Studio" or "Cloud"
local offline=studio and game.GameId==0
require(rs:WaitForChild("HarbourService")).start(trial,offline)
local ds,legacy
if offline then mode="Session"
else
 local data=game:GetService("DataStoreService")
 ds=data:GetDataStore(trial and "Cloudmarch_E2_Checks" or studio and "Cloudmarch_E2_Studio" or "Cloudmarch_E2")
 if not trial then legacy=data:GetDataStore(studio and "Cloudmarch_E1_Studio" or "Cloudmarch_E1") end
end
local function cycle()
 return 1+math.floor((os.time()-345600)/604800)%1000000
end
local function standings(week)
 return game:GetService("DataStoreService"):GetOrderedDataStore(trial and "KeepScoresQA" or studio and "KeepScoresStudio" or "KeepScores", (trial or "Week").."_"..week)
end
local sessions={}
local fx=Instance.new("RemoteEvent")
fx.Name="PlayWorldFX" fx.Parent=rs
local stages={"First hire","First delivery","Beacon","First victory","Next island"}
local function milestones(p,entry,s,after,op)
 if not entry.preferences or not entry.preferences.analytics then return end
 local achieved={op=="Hire" or op:match("^HireJob:")~=nil,after.wood>s.wood and op:match("^Harvest:")~=nil or op=="End" and s.tasks.wood and not after.tasks.wood,
  after.battle.standard and not s.battle.standard,after.battle.result=="Victory" and s.battle.result~="Victory",after.era>s.era}
 entry.logged=entry.logged or {}
 for n=1,5 do
  if not achieved[n] or entry.logged[n] then continue end
  entry.logged[n]=true
  if studio then script:SetAttribute("TestMilestone",n)
  else task.defer(function()
   pcall(function() game:GetService("AnalyticsService"):LogOnboardingFunnelStepEvent(p,n,stages[n]) end)
  end) end
 end
end
local rand=Random.new()
local function result(s,receipt,why,again)
 local state
 if s then state=W.public(s) end
 return {state=state,receipt=receipt,problem=why,duplicate=again,mode=mode}
end
local function profile(p)
 return (trial or "E2").."_Prefs_"..p.UserId
end
local function process(p,entry,slot,q)
 if slot=="Resume" then
  local opt=Instance.new("DataStoreGetOptions") opt.UseCache=false
  local pref=ds and ds:GetAsync(profile(p),opt) or entry.preferences or {}
  entry.preferences=pref
  slot="Reach"
 end
 local mini=true
 local key=(trial or "E2").."_Campaign_"..p.UserId
 local s=entry[slot]
 if q=="Load" then
  if ds then
   local options=Instance.new("DataStoreGetOptions") options.UseCache=false
   s=ds:GetAsync(key,options)
   if s then entry[slot.."Saved"]=true else assert(not entry[slot.."Saved"],"Missing checkpoint") end
  end
  if not s then
   local home,reach
   if legacy then
    local opt=Instance.new("DataStoreGetOptions") opt.UseCache=false
    home=ds:GetAsync("E2_Home_"..p.UserId,opt) or legacy:GetAsync("Sunward_"..p.UserId,opt)
    if not home then reach=ds:GetAsync("E2_Reach_"..p.UserId,opt) end
   end
   local initial=W.campaign(home,reach,trial and script:GetAttribute("TestSeed") or cycle())
   initial.week=cycle()
   if ds then
    s=ds:UpdateAsync(key,function(old) return old or initial end)
    entry[slot.."Saved"]=true
   else s=initial end
  end
  if ds and s.lastOrderAt and os.time()-s.lastOrderAt>=3600 then
   local now,roll=os.time(),rand:NextNumber()
   local updated=ds:UpdateAsync(key,function(old) return W.caravan(old,now,roll) end)
   local check=Instance.new("DataStoreGetOptions") check.UseCache=false
   s=updated or ds:GetAsync(key,check)
   assert(s,"Missing campaign")
  end
  s=W.open(s,mini)
  if mini and s.battle.keep then assert(G.get(s.battle.seed).signature==s.battle.signature,"World version mismatch") end
  assert(W.valid(s),"Unknown settlement data")
  entry[slot]=s
  local r=result(s)
  r.preferences=table.clone(entry.preferences or {})
  r.preferences.restore=r.preferences.match==(s.battle and s.battle.signature or 0)
  r.preferences.match=nil
  return r
 end
 if not s then return result(nil,nil,"Reload your settlement.") end
 -- Draw once, outside UpdateAsync. Retries of the transform resolve to the same outcome.
 local roll=rand:NextNumber()
 if trial and script:GetAttribute("TestMisses") and s.attempts<3 and type(q)=="table" and q.op=="End" then roll=.90 end
 local week=cycle()
 if type(q)=="table" and (q.op=="Restart" or q.op=="Ascend") then s=table.clone(s) s.week=week end
 local nextState,receipt,again=W.order(s,q,roll)
 if not nextState then return result(s,nil,receipt) end
 if again then return result(s,receipt,nil,true) end

 if ds then
  local now=os.time()
  local current,problem,duplicate
  local saved=ds:UpdateAsync(key,function(old)
   if old==nil then
    assert(not entry[slot.."Saved"],"Missing checkpoint")
    old=s
   end
   current=W.open(old,mini)
   if q.op=="Restart" or q.op=="Ascend" then current=table.clone(current) current.week=week end
   local updated,r,replayed=W.order(current,q,roll)
   problem,duplicate,receipt=not updated,replayed,r
   if problem or replayed then return nil end
   updated.lastOrderAt=now updated.caravan=nil
   return updated
  end)
  if duplicate or problem then
   entry[slot]=current
   if problem then return result(current,nil,receipt) end
   return result(current,receipt,nil,true)
  end
  assert(saved and saved.revision==nextState.revision,"Write interrupted")
  entry[slot.."Saved"]=true nextState=saved
 end
 entry[slot]=nextState
 milestones(p,entry,s,nextState,q.op)
 fx:FireClient(p,nextState.revision,q.op:match("^%w+"))
 if q.op=="End" and nextState.battle.result=="Victory" and nextState.week==week and entry.preferences and entry.preferences.ranked then
  local score=W.points(nextState)
  entry.best=math.max(entry.best or 0,score)
  if ds then
   local ok=pcall(function()
    standings(week):UpdateAsync("User_"..p.UserId,function(x) return math.max(x or 0,score) end)
   end)
   entry.scorePending=not ok
  end
 end
 if trial and script:GetAttribute("DropGather") and q.op=="Gather" then
  script:SetAttribute("DropGather",nil)
  return result(nil,nil,"Confirmation lost")
 end
 return result(nextState,receipt)
end
local ladder=Instance.new("RemoteFunction")
ladder.Name="SkyScores"
ladder.OnServerInvoke=function(p)
 local t=sessions[p]
 if not t or not t.Reach then return {} end
 if t.fetched and os.clock()-t.fetched<6 then return t.ranks or {} end
 t.fetched=os.clock()
 local data={week=cycle(),rows={},pending=t.scorePending,total=0}
 if ds then
  local ok,rows=pcall(function() return standings(data.week):GetSortedAsync(false,5):GetCurrentPage() end)
  if ok then
   for _,row in rows do table.insert(data.rows,{points=row.value,mine=row.key=="User_"..p.UserId}) end
  else data.offline=true end
 elseif t.best then data.rows={{points=t.best,mine=true}} end
 for _,row in data.rows do data.total+=row.points end
 t.ranks=data
 return data
end
ladder.Parent=rs
local rpc=Instance.new("RemoteFunction")
rpc.Name="VillageOrders"
rpc.OnServerInvoke=function(p,slot,q)
 if slot~="Reach" and not (slot=="Resume" and q=="Load") then return result(nil,nil,"Unknown world") end
 local t=sessions[p] or {last=-1}
 sessions[p]=t
 if t.busy or os.clock()-t.last<.13 then return result(t[slot],nil,"Please wait a moment") end
 t.last=os.clock() t.busy=true
 local ok,r=pcall(process,p,t,slot,q)
 t.busy=false
 if not ok then
  warn("Cloudmarch E2",r)
  return result(nil,nil,"Could not verify the save. Reload to continue.")
 end
 return r
end
local prefs=Instance.new("RemoteEvent") prefs.Name="SkyPreferences"
local function flush(p,t)
 if not ds or t.writing then return end
 t.writing=true
 while t.dirty do
  local payload=t.preferences
  t.dirty=false
  local ok=pcall(function() ds:UpdateAsync(profile(p),function() return payload end) end)
  if not ok then t.dirty=true warn("Preferences will retry") break end
 end
 t.writing=false
end
prefs.OnServerEvent:Connect(function(p,q)
 local t=sessions[p]
 if not t or type(q)~="table" or (q.slot~="Reach" and q.slot~="Home") or not t[q.slot] then return end
 local v={slot=q.slot}
 for _,name in {"ranked","metrics","analytics","quiet","large","still","paused","skip","contrast","musicOff","sfxOff","ambientOff","captionsOff","simple","static"} do v[name]=q[name]==true end
 for _,key in {"x","z","zoom","last","actor"} do
  local n=q[key]
  if type(n)=="number" and n==n then v[key]=math.clamp(n,-4096,4096) end
 end
 v.match=t[q.slot].battle and t[q.slot].battle.signature or 0
 v.schema=1
 t.preferences=v t.dirty=true
 if not t.timer then t.timer=true task.delay(2,function() t.timer=false if sessions[p]==t then flush(p,t) end end) end
end)
game.Players.PlayerRemoving:Connect(function(p) local t=sessions[p] sessions[p]=nil if t then flush(p,t) end end)
game:BindToClose(function() for p,t in sessions do flush(p,t) end end)
prefs.Parent=rs
rpc.Parent=rs
