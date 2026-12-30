-- E1, guide pp. 1–10, 138–139. A command changes a copy. Only the persistence layer commits it.
local M={}
local sites={Hire="Palace",Gather="Grove",Collect="Mine",Salvage="Palace",Store="Yard",Upgrade="Mine",End="Palace"}
function M.new()
 return {schema=1,revision=0,village="Saffron",tribe="Sunward",turn=1,gold=12,wood=2,stone=2,pit=0,mine=1,
  worker="",job="",crew="",store=false,carried=0,log={},receipts={},tracks=false}
end
function M.capacity(s) return s.store and 24 or 8 end
function M.bin(s) return s.mine==2 and 18 or 12 end
function M.output(s) return s.mine==2 and 6 or 4 end
function M.valid(s)
 if type(s)~="table" or s.schema~=1 or s.village~="Saffron" or s.tribe~="Sunward" or type(s.log)~="table" or type(s.receipts)~="table" then return false end
 for _,k in {"turn","revision","gold","wood","stone","pit","carried","mine"} do
  local n=s[k]
  if type(n)~="number" or n<0 or n%1~=0 then return false end
 end
 return s.turn>=1 and s.revision>=s.turn-1 and (s.mine==1 or s.mine==2) and s.wood<=M.capacity(s) and s.pit<=M.bin(s)
  and s.carried<=4 and type(s.store)=="boolean" and type(s.tracks)=="boolean" and (s.worker=="" or s.worker=="Lumberjack")
  and (s.job=="" or (s.job=="Gather" and s.worker~="" and s.carried==0))
  and table.find({"","Collect","Salvage","Store","Upgrade"},s.crew)~=nil and (s.crew~="Store" or not s.store)
  and (s.crew~="Upgrade" or s.mine==1) and (s.crew~="Collect" or s.pit>0) and (s.carried==0 or s.worker~="")
end
function M.reason(s,op)
 if not sites[op] then return "Unknown order" end
 if op=="Hire" then
  if s.worker~="" then return "Lumberjack already hired" end
  if s.gold<4 then return "Need 4 gold" end
 elseif op=="Gather" then
  if s.worker=="" then return "Hire a lumberjack at the Palace" end
  if s.job~="" then return "Already gathering" end
  if s.carried>0 then return "Unload the carried wood first" end
  if s.wood>=M.capacity(s) then return "Wood storage full" end
 elseif op~="End" then
  if s.crew~="" then return "Palace crew busy this turn" end
  if op=="Collect" and s.pit==0 then return "First payout at turn end" end
  if op=="Salvage" and s.wood>=M.capacity(s) then return "Wood storage full" end
  if op=="Store" then
   if s.store then return "Storehouse complete" end
   if s.gold<4 or s.wood<6 then return "Need 4 gold and 6 wood" end
  elseif op=="Upgrade" then
   if s.mine==2 then return "Mine at level 2" end
   if s.gold<8 or s.wood<4 then return "Need 8 gold and 4 wood" end
  end
 end
end
local function log(s,text,site)
 table.insert(s.log,1,{turn=s.turn,text=text,site=site})
 if #s.log>36 then table.remove(s.log) end
end
local function settle(s)
 local details={}
 local function add(msg,site)
  log(s,msg,site)
  table.insert(details,msg)
 end
 if s.crew=="Collect" then
  local n=math.min(4,s.pit)
  s.gold+=n s.pit-=n add("Delivered "..n.." gold","Mine")
 end
 local production=math.min(M.output(s),M.bin(s)-s.pit)
 s.pit+=production
 add(production>0 and ("Pit produced "..production.." gold") or "Pit full","Mine")
 local wood=s.carried+(s.job=="Gather" and 4 or 0)
 if s.crew=="Salvage" then
  local n=math.min(2,M.capacity(s)-s.wood)
  s.wood+=n add("Salvaged "..n.." wood","Palace")
 end
 if s.crew=="Store" then s.store=true add("Storehouse ready","Yard")
 elseif s.crew=="Upgrade" then s.mine=2 add("Mine level 2 ready","Mine") end
 if wood>0 then
  local unload=math.min(wood,M.capacity(s)-s.wood)
  s.wood+=unload s.carried=wood-unload
  if unload>0 then add("Delivered "..unload.." wood","Grove") end
  if s.carried>0 then add("Carrying "..s.carried.." wood","Grove") end
 end
 if s.turn==3 then s.tracks=true add("Tracks at the eastern pass","Gate") end
 s.turn+=1 s.crew="" s.job=""
 return table.concat(details,"  /  ")
end
function M.order(old,req)
 if type(req)~="table" or type(req.id)~="string" or #req.id<1 or #req.id>48 or not req.id:match("^[%w_%-]+$") or
  type(req.op)~="string" or not sites[req.op] or type(req.rev)~="number" or req.rev<0 or req.rev%1~=0 then return nil,"Invalid order" end
 for k in pairs(req) do if k~="op" and k~="rev" and k~="id" then return nil,"Unexpected field" end end
 for _,r in old.receipts do
  if r.id==req.id then
   if r.op~=req.op or r.rev~=req.rev then return nil,"Request ID already used" end
   return old,r,true
  end
 end
 if req.rev~=old.revision then return nil,"Village changed. Review your order." end
 local op=req.op
 local problem=M.reason(old,op)
 if problem then return nil,problem end
 local s=table.clone(old)
 s.log=table.clone(old.log) s.receipts=table.clone(old.receipts)
 local msg
 if op=="Hire" then
  s.gold-=4 s.worker="Lumberjack" msg="Hired lumberjack   "..old.gold.." - 4 = "..s.gold.." gold"
 elseif op=="Gather" then
  s.job="Gather" msg="Grove route confirmed"
 elseif op=="End" then
  msg=settle(s)
 else
  s.crew=op
  if op=="Store" then s.gold-=4 s.wood-=6 msg="Storehouse   -4 gold, -6 wood"
  elseif op=="Upgrade" then s.gold-=8 s.wood-=4 msg="Mine upgrade   -8 gold, -4 wood"
  elseif op=="Collect" then msg="Crew dispatched to mine"
  else msg="Crew sent to salvage" end
 end
 if op~="End" then log(s,msg,sites[op]) end
 s.revision+=1
 local receipt={id=req.id,op=op,rev=req.rev,msg=msg}
 table.insert(s.receipts,1,receipt)
 if #s.receipts>64 then table.remove(s.receipts) end
 assert(M.valid(s),"Invalid next settlement")
 return s,receipt,false
end
return M
