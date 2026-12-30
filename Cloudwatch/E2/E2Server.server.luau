local rs=game.ReplicatedStorage
local Reach=require(rs:WaitForChild("Reach"))
local G=require(rs:WaitForChild("Watershed"))
local W=require(rs:WaitForChild("VillageWorld"))
local studio=game:GetService("RunService"):IsStudio()
local trial=studio and script:GetAttribute("Trial")
local mode=studio and "Studio" or "Cloud"
local offline=studio and game.GameId==0
local ds,legacy
if offline then mode="Session"
else
 local data=game:GetService("DataStoreService")
 ds=data:GetDataStore(trial and "Cloudmarch_E2_Checks" or studio and "Cloudmarch_E2_Studio" or "Cloudmarch_E2")
 if not trial then legacy=data:GetDataStore(studio and "Cloudmarch_E1_Studio" or "Cloudmarch_E1") end
end
local sessions={}
local rand=Random.new()
local function result(s,receipt,why,again)
 local state
 if s then state=Reach.public(s) end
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
  slot=pref.slot=="Home" and "Home" or "Reach"
 end
 local mini=slot=="Reach"
 local key=(trial or "E2").."_"..slot.."_"..p.UserId
 local s=entry[slot]
 if q=="Load" then
  if ds then
   local options=Instance.new("DataStoreGetOptions") options.UseCache=false
   s=ds:GetAsync(key,options)
   if s then entry[slot.."Saved"]=true else assert(not entry[slot.."Saved"],"Missing checkpoint") end
   if not s and legacy and not mini then
    s=legacy:GetAsync("Sunward_"..p.UserId,options)
   end
  end
  if mini and not s then
   local initial=W.open(nil,true,trial and script:GetAttribute("TestSeed") or rand:NextInteger(1,1000000))
   if ds then
    s=ds:UpdateAsync(key,function(old) return old or initial end)
    entry[slot.."Saved"]=true
   else s=initial end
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
 local nextState,receipt,again=W.order(s,q,roll)
 if not nextState then return result(s,nil,receipt) end
 if again then return result(s,receipt,nil,true) end
 if ds then
  local current,problem,duplicate
  local saved=ds:UpdateAsync(key,function(old)
   if old==nil then
    assert(not entry[slot.."Saved"],"Missing checkpoint")
    old=s
   end
   current=W.open(old,mini)
   local updated,r,replayed=W.order(current,q,roll)
   problem,duplicate,receipt=not updated,replayed,r
   if problem or replayed then return nil end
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
 if trial and script:GetAttribute("DropGather") and q.op=="Gather" then
  script:SetAttribute("DropGather",nil)
  return result(nil,nil,"Confirmation lost")
 end
 return result(nextState,receipt)
end
local rpc=Instance.new("RemoteFunction")
rpc.Name="VillageOrders"
rpc.OnServerInvoke=function(p,slot,q)
 if slot~="Home" and slot~="Reach" and not (slot=="Resume" and q=="Load") then return result(nil,nil,"Unknown world") end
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
 for _,name in {"quiet","large","still","paused","skip","contrast","musicOff","sfxOff","ambientOff","captionsOff","simple"} do v[name]=q[name]==true end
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
