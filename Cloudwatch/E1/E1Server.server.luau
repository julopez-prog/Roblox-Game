local RS=game:GetService("ReplicatedStorage")
local players=game:GetService("Players")
local studio=game:GetService("RunService"):IsStudio()
local rules=require(RS:WaitForChild("Settlement"))
local ds,storeName
local offline=studio and game.GameId==0
if not offline then
 storeName=studio and "Cloudmarch_E1_Studio" or "Cloudmarch_E1"
 if studio and script:GetAttribute("Trial") then storeName="Cloudmarch_E1_StudioChecks" end
 ds=game:GetService("DataStoreService"):GetDataStore(storeName)
end
local sessions={}
local function key(p)
 local trial=studio and script:GetAttribute("Trial")
 return (trial or "Sunward").."_"..p.UserId
end
local function send(s,receipt,why,retry)
 local view
 if s then view=table.clone(s) view.receipts=nil end
 return {state=view,receipt=receipt,problem=why,duplicate=retry,mode=offline and "Session only" or studio and "Studio cloud" or "Cloud"}
end
local function process(p,t,q)
 if q=="Load" then
  local s=t.state
  if ds then
   local options=Instance.new("DataStoreGetOptions")
   options.UseCache=false
   s=ds:GetAsync(key(p),options)
  end
  if s==nil then s=rules.new() end
  if not rules.valid(s) then t.state=nil return send(nil,nil,"Unrecognized save. No data changed.") end
  t.state=s
  return send(s)
 end
 if not t.state then return send(nil,nil,"Load Saffron first") end
 local proposal,result,retry=rules.order(t.state,q)
 if not proposal then return send(t.state,nil,result) end
 if retry then return send(t.state,result,nil,true) end
 if ds then
  local seen,receipt,replayed,rejected
  local saved=ds:UpdateAsync(key(p),function(record)
   if record==nil then record=rules.new() end
   assert(rules.valid(record),"Unknown world version")
   seen=record
   local nextState,r,again=rules.order(record,q)
   receipt,replayed,rejected=r,again,not nextState
   if again or rejected then return nil end
   return nextState
  end)
  if rejected or replayed then
   t.state=seen
   if rejected then return send(seen,nil,receipt) end
   return send(seen,receipt,nil,true)
  end
  assert(saved and saved.revision==proposal.revision,"Save was not confirmed")
  proposal=saved result=receipt
 end
 t.state=proposal
 return send(proposal,result)
end
local remote=Instance.new("RemoteFunction")
remote.Name="SaffronOrders"
remote.OnServerInvoke=function(p,q)
 local t=sessions[p] or {last=-1}
 sessions[p]=t
 if t.busy or os.clock()-t.last<.15 then return send(t.state,nil,"Please wait a moment") end
 t.busy=true t.last=os.clock()
 local ok,response=pcall(process,p,t,q)
 t.busy=false
 if not ok then
  warn("Saffron storage",response)
  return send(nil,nil,"Save unavailable. Reload to check the last confirmed order.")
 end
 return response
end
players.PlayerRemoving:Connect(function(p) sessions[p]=nil end)
remote.Parent=RS
