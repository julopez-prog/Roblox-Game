local rs=game.ReplicatedStorage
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
 if s then state=table.clone(s) state.receipts=nil end
 return {state=state,receipt=receipt,problem=why,duplicate=again,mode=mode}
end
local function process(p,entry,slot,q)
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
  s=W.open(s,mini)
  assert(W.valid(s),"Unknown settlement data")
  entry[slot]=s
  return result(s)
 end
 if not s then return result(nil,nil,"Reload your settlement.") end
 -- Draw once, outside UpdateAsync. Retries of the transform resolve to the same outcome.
 local roll=rand:NextNumber()
 if trial and script:GetAttribute("TestMisses") and s.attempts<3 then roll=.90 end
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
 return result(nextState,receipt)
end
local rpc=Instance.new("RemoteFunction")
rpc.Name="VillageOrders"
rpc.OnServerInvoke=function(p,slot,q)
 if slot~="Home" and slot~="Reach" then return result(nil,nil,"Unknown world") end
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
game.Players.PlayerRemoving:Connect(function(p) sessions[p]=nil end)
rpc.Parent=rs
