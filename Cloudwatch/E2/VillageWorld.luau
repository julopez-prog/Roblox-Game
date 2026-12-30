local B=require(script.Parent.VillageBook)
local Reach=require(script.Parent.Reach)
local Old=require(script.Parent.Settlement)
local W={}
local function copy(t)
 if type(t)~="table" then return t end
 local a={}
 for k,v in t do a[k]=copy(v) end
 return a
end
local function fresh(mini)
 local s=Old.new()
 s.schema=2 s.seed=1755 s.mini=mini
 s.ore=0 s.metal=0 s.diamonds=0 s.mythos=0 s.logiae=0
 s.stonekeeper=false s.smith=false s.hall=1 s.plots={} s.queues={} s.frame=0
 s.population=5 s.food=0 s.shortage=0 s.cargo={} s.tasks={} s.tech={} s.study=""
 s.seam=0 s.gemBin=0 s.attempts=0 s.found=false s.ridge=0 s.remaining=4 s.rail=false
 s.auto=false s.log={} s.searchResult=""
 if mini then s.battle=Reach.start() s.village="Lantern Reach" s.seed=3883 end
 return s
end
function W.open(record,mini,seed)
 if not record then
  local s=fresh(mini)
  if mini and seed then Reach.setup(s,seed) end
  return s
 end
 if record.schema==2 then
  assert(record.mini==mini and W.valid(record),"Unsupported save")
  return record
 end
 assert(not mini and Old.valid(record),"Unknown legacy save")
 local s=fresh(false)
 for _,k in {"turn","revision","gold","wood","stone","pit","mine","worker","store","tracks","log","receipts"} do s[k]=copy(record[k]) end
 if s.store then table.insert(s.plots,{slot=7,kind="Store",rot=0}) end
 if record.carried>0 then s.cargo.wood=record.carried end
 if record.job=="Gather" then s.tasks.wood={left=1,qty=4} end
 if record.crew~="" then
  local op=record.crew=="Upgrade" and "Mine2" or record.crew
  table.insert(s.queues,{kind=op,left=1,slot=op=="Store" and 7 or 0,rot=0,cost=op=="Store" and copy(B.plan.Store[3]) or copy(B.prices[op] or {})})
 end
 s.job="" s.crew="" s.carried=0
 return s
end
-- Fork a campaign from one verified record. Neither source key is overwritten.
function W.campaign(home,reach,seed)
 local s
 if home then s=copy(W.open(home,false))
 elseif reach then s=copy(W.open(reach,true))
 else s=fresh(false) end
 s.era=1 s.mini=true s.village="Saffron" s.crowns=0 s.ascents=0 s.crest=1
 if not s.battle or not s.battle.keep or s.battle.result~="" then
  s.battle=Reach.start() Reach.setup(s,seed)
 end
 return s
end
function W.points(s)
 return s.era*10000+math.min(99,s.battle.hp)*100+math.max(0,9-Reach.round(s))
end
function W.valid(s)
 if type(s)~="table" or s.schema~=2 or type(s.mini)~="boolean" or s.tribe~="Sunward" then return false end
 for _,name in {"queues","tasks","log","tech","receipts","plots","cargo"} do if type(s[name])~="table" then return false end end
 local function whole(n) return type(n)=="number" and n>=0 and n%1==0 end
 for _,k in B.resources do
  if not whole(s[k]) or not whole(s.cargo[k] or 0) or s[k]>B.limit(s,k) then return false end
 end
 for _,k in {"revision","turn","mine","hall","pit","gemBin","seam","attempts","population","food","remaining","frame","ridge"} do if not whole(s[k]) then return false end end
 for _,name in {"rail","auto","smith","stonekeeper","tracks"} do if type(s[name])~="boolean" then return false end end
 if s.study~="" and not B.tech[s.study] then return false end
 if type(s.village)~="string" or type(s.searchResult)~="string" or not whole(s.shortage) then return false end
 for _,t in s.tasks do if not whole(t.left) or t.left==0 or not whole(t.qty) then return false end end
 for _,b in s.plots do if not B.plan[b.kind] or not whole(b.slot) or b.slot<1 or b.slot>20 or not whole(b.rot) or b.rot>3 then return false end end
 if s.era and (not whole(s.era) or s.era<1 or s.era>5 or not whole(s.crowns) or s.crowns>s.era) then return false end
 if s.mini and (type(s.battle)~="table" or type(s.battle.army)~="table" or not whole(s.battle.hp) or not whole(s.battle.kills) or #s.battle.army<3 or type(s.battle.result)~="string") then return false end
 if s.battle and s.battle.profile then
  local b=s.battle
  if b.profile~=2 or type(b.memory)~="table" or not whole(b.seed) or not whole(b.keep) then return false end
  local taken={}
  for _,u in b.army do
   if not whole(u.i) or u.i<1 or u.i>4096 or not whole(u.hp) then return false end
   if u.hp>0 then if taken[u.i] then return false end taken[u.i]=true end
  end
 end
 if s.turn<1 or s.mine<1 or s.mine>4 or s.pit>B.output[s.mine]*3 or s.hall<1 or s.hall>4 or #s.queues>(s.hall>1 and 2 or 1) or s.gemBin>3 then return false end
 for _,j in s.queues do
  if not whole(j.left) or j.left==0 or type(j.cost)~="table" then return false end
  for k,n in j.cost do if not whole(n) or not table.find(B.resources,k) then return false end end
 end
 return type(s.store)=="boolean" and (s.worker=="" or s.worker=="Lumberjack") and type(s.found)=="boolean"
end
function W.reserved(s)
 local t={}
 for _,j in s.queues do for k,n in j.cost do t[k]=(t[k] or 0)+n end end
 return t
end
local function deliver(s,k,n)
 local free=math.max(0,B.limit(s,k)-s[k]-(W.reserved(s)[k] or 0))
 local load=math.min(free,n)
 s[k]+=load
 if n>load then s.cargo[k]=(s.cargo[k] or 0)+n-load end
 return load
end
local function note(s,msg,site)
 table.insert(s.log,1,{turn=s.turn,text=msg,site=site or "Palace"})
 if #s.log>60 then table.remove(s.log) end
end
local function settle(s,roll,away)
 local function log(msg,site) note(s,msg,site) end
 local before=s.turn
 local harvest=B.output[s.mine]+(s.tech.Vault and 1 or 0)
 -- Consume this stage before unloading. Only unspent stages still need refund space.
 for _,j in s.queues do
  if j.left==1 then j.cost={} elseif j.kind=="Workshop" then j.cost={wood=4,stone=2} end
 end
 for _,k in B.resources do
  local q=s.cargo[k] or 0
  if q>0 then s.cargo[k]=0 deliver(s,k,q) end
 end
 for _,j in s.queues do
  if j.kind=="Collect" then
   local amount=math.min(s.tech.Dispatch and 8 or 4,s.pit)
   s.gold+=amount s.pit-=amount log("Delivered "..amount.." gold","Mine")
  elseif j.kind=="Gems" then
   log("Delivered "..s.gemBin.." diamonds","Seam") s.diamonds+=s.gemBin s.gemBin=0
  elseif j.kind=="Salvage" then deliver(s,"wood",2) log("Salvaged 2 wood")
  elseif j.kind=="Search" then
   s.attempts+=1
   if roll<.15 or (not s.found and s.attempts>=3) then
    s.mythos+=1 s.found=true s.searchResult="Found 1 Mythos"
   else s.searchResult="No find" end
   log("Search "..s.attempts.." / "..s.searchResult,"Mine")
  end
 end
 s.pit=math.min(B.output[s.mine]*3,s.pit+harvest)
 if s.seam==2 then s.gemBin=math.min(3,s.gemBin+1) end
 local food,mill=B.neighborOutput(s)
 s.shortage=math.max(0,s.population-s.food-food)
 s.food=math.max(0,s.food+food-s.population)
 if s.food>=4 then s.food-=4 s.population+=1 log("Population grew to "..s.population,"District") end
 local ore=B.count(s,"Ore")*(s.tech.Kiln and 4 or 3)
 if ore>0 then s.ore+=math.min(ore,B.limit(s,"ore")-s.ore) end
 for _,k in {"wood","stone","metal"} do
  local t=s.tasks[k]
  if t then
   t.left-=1
   if t.left<=0 then
    local n=deliver(s,k,t.qty)
    s.tasks[k]=nil log("Delivered "..n.." "..k,k=="wood" and "Grove" or "District")
   end
  elseif s.auto and not ((s.cargo[k] or 0)>0) then
   if k=="wood" and B.count(s,"Mill")>0 and s.wood<B.limit(s,k) then deliver(s,k,3)
   elseif k=="stone" and s.stonekeeper and s.stone<B.limit(s,k) then deliver(s,k,2)
   elseif k=="metal" and B.count(s,"Forge")>0 and s.ore>=2 and s.metal<B.limit(s,k) then s.ore-=2 deliver(s,k,2) end
  end
 end
 local keep={}
 for _,j in s.queues do
  local k=j.kind
  j.left-=1
  if j.left>0 then
   if k=="Workshop" then
    s.frame=j.slot table.insert(s.plots,{slot=j.slot,rot=j.rot,kind=k,frame=true})
    log("Workshop frame built","District")
   end
   table.insert(keep,j)
  elseif B.plan[k] then
   if k=="Workshop" and s.frame>0 then B.at(s,s.frame).frame=nil s.frame=0
   else table.insert(s.plots,{kind=k,slot=j.slot,rot=j.rot}) end
   if k=="Store" then s.store=true end
   log(B.plan[k][2].." ready","District")
  elseif k:sub(1,4)=="Mine" then s.mine+=1 log("Mine level "..s.mine,"Mine")
  elseif k:sub(1,4)=="Hall" then s.hall+=1 log("Palace level "..s.hall)
  elseif k=="Survey" then s.seam=1 log("Found a diamond seam","Seam")
  elseif k=="Excavate" then s.seam=2 log("Seam opened","Seam")
  elseif k=="Scout" then s.ridge=1 log("Logiae vein discovered","Ridge")
  elseif k=="Stabilize" then s.ridge=2 log("Vein secured","Ridge")
  elseif k=="Extract" then s.remaining-=1 deliver(s,"logiae",1) log("1 sealed Logiae delivered","Ridge")
  elseif k=="Rail" then s.rail=true log("Prototype rail assembled","Ridge") end
 end
 s.queues=keep
 if s.study~="" then s.tech[s.study]=true log(B.tech[s.study][2].." researched","Study") s.study="" end
 if not s.mini and before==3 then s.tracks=true log("Tracks at the eastern pass","Gate") end
 if away then return end
 if s.mini then
  Reach.advance(s,log)
  if s.era and s.battle.result=="Victory" and s.crowns<s.era then
   s.crowns=s.era local prize=s.tech.Charters and 9 or 6 s.gold+=prize
   log("Island secured · +"..prize.." gold for Saffron","Battle")
  end
 end
 s.turn+=1
 return "Turn "..before.." complete"
end
function W.caravan(old,now,roll)
 if not old or not old.lastOrderAt or not old.era or old.battle.result~="" then return nil end
 local hours=math.min(8,math.floor((now-old.lastOrderAt)/3600))
 local s=copy(old)
 local count=0
 for i=1,hours do
  if not next(s.tasks) and #s.queues==0 and s.study=="" then break end
  if s.tasks.wood then s.progress=s.progress or {} s.progress.delivery=true end
  for _,j in s.queues do if j.kind=="Collect" then s.progress=s.progress or {} s.progress.cart=true end end
  settle(s,roll,true) count+=1
 end
 if count==0 then return nil end
 s.revision+=1 s.lastOrderAt=now
 s.caravan=("Caravan · %d shifts · %+d wood · %+d gold · check Journal"):format(count,s.wood-old.wood,s.gold-old.gold)
 note(s,s.caravan,"District")
 assert(W.valid(s))
 return s
end
local function queued(s,key)
 for _,j in s.queues do if j.kind==key then return true end end
 return false
end
local function apply(s,op,roll)
 local fields=op:split(":")
 local k,a,x,y=table.unpack(fields)
 local arity=({Levy=2,Crest=2,Build=4,Study=2,Act=3,Cancel=2})[k] or 1
 if #fields~=arity or op:find("::") or op:sub(-1)==":" then return nil,"Malformed order" end
 local price=B.prices[k] or {}
 local function paid()
  B.change(s,price,-1)
 end
 if k=="Crest" and s.era then
  local style=tonumber(a)
  if not style or style%1~=0 or style<1 or style>3 or (style==3 and s.crowns<1 and (s.ascents or 0)<1) then return nil,"Secure Fir Gate to unlock" end
  s.crest=style
  return "Standard raised"
 end
 if k=="Ascend" then
  if s.crowns~=5 or s.battle.result~="Victory" then return nil,"Secure Crownfall first" end
  local keep,receipts,level,crest,week=s.revision,s.receipts,(s.ascents or 0)+1,s.crest,s.week
  local nextCycle=W.campaign(nil,nil,week or 9)
  table.clear(s)
  for name,v in nextCycle do s[name]=v end
  s.week=week s.revision=keep s.receipts=receipts s.ascents=level s.crest=crest
  s.gold+=math.min(level,5)
  return "Ascended · "..level.." · standard retained"
 end
 if k=="Restart" and s.era then
  if s.battle.result=="Victory" and s.era<5 then s.beaconPaid=false end
  if s.battle.result=="Victory" then s.era=math.min(5,s.era+1) end
  s.battle=Reach.start()
  Reach.setup(s,s.week and (s.week+(s.era-1)*97) or 1+math.floor(roll*1000000))
  return Reach.eras[s.era][1].." · Saffron supplies retained"
 end
 if k=="Restart" and s.mini then
  local keep=s.revision local receipts=s.receipts
  local seed=1+math.floor(roll*1000000)
  table.clear(s)
  for name,v in W.open(nil,true,seed) do s[name]=v end
  s.revision=keep s.receipts=receipts
  return "Lantern Reach restarted"
 end
 if s.mini and s.battle.result~="" then return nil,"Campaign finished" end
 if k=="End" then return settle(s,roll) end
 if k=="Act" or k=="Levy" or k=="Recruit" or k=="Shield" then return Reach.action(s,k,a,x) end
 if k=="Hire" or k=="Mason" or k=="Smith" then
  if B.short(s,price) then return nil,B.short(s,price) end
  if k=="Hire" then
   if s.worker~="" then return nil,"Lumberjack already hired" end
   s.worker="Lumberjack"
  elseif k=="Mason" then
   if s.stonekeeper then return nil,"Stonekeeper already hired" end
   s.stonekeeper=true
  else
   if s.smith then return nil,"Smith already hired" end
   if B.count(s,"Forge")==0 or s.ore<2 then return nil,"Build a forge and supply 2 ore first" end
   s.smith=true
  end
  paid()
  return ({Hire="Lumberjack",Mason="Stonekeeper",Smith="Blacksmith"})[k].." hired / "..price.gold.." gold"
 end
 if k=="Gather" or k=="Quarry" or k=="Distant" or k=="Smelt" or k=="Saw" then
  local resource=({Gather="wood",Quarry="stone",Distant="stone",Smelt="metal",Saw="wood"})[k]
  if s.tasks[resource] then return nil,"Worker already assigned" end
  if (s.cargo[resource] or 0)>0 or s[resource]>=B.limit(s,resource) then return nil,"Make space for "..resource end
  local _,mill,qty=B.neighborOutput(s)
  local t={left=1,qty=4}
  if resource=="wood" then
   if s.worker=="" then return nil,"Hire a lumberjack" end
   if k=="Gather" and s.battle and s.battle.keep then
    local b=s.battle
    local id=b.sites and b.sites[2]
    local cell=id and b.cells and b.cells[tostring(id)]
    if not id or Reach.distance(b,b.keep,id)~=2 or (b.cells and (not cell or cell[1]~=0 or cell[4]~=0)) then
     return nil,"Grove unavailable. Salvage at the Palace."
    end
   end
   if k=="Saw" and B.count(s,"Mill")==0 then return nil,"Build a sawmill first" end
   if k=="Saw" then t.qty=mill elseif s.tech.Coppice then t.qty+=1 end
  elseif resource=="stone" then
   if not s.stonekeeper then return nil,"Hire a stonekeeper" end
   t.qty=k=="Distant" and 7 or (s.tech.Masonry and 4 or 3)
   if k=="Distant" then t.left=s.tech.Riding and 2 or 3 end
  else
   if not s.smith or B.count(s,"Forge")==0 then return nil,"Hire a smith at a forge" end
   if s.ore<2 then return nil,"Supply 2 ore from an ore mine" end
   t.qty=qty==4 and s.ore>=4 and 4 or 2
   s.ore-=t.qty
  end
  s.tasks[resource]=t
  return t.qty.." "..resource.." / "..t.left.." turn(s)"
 end
 if k=="Study" then
  local def=B.tech[a]
  if not def or s.tech[a] then return nil,"Study unavailable" end
  if s.study~="" then return nil,"Finish "..s.study.." first" end
  if def[4]~="" and not s.tech[def[4]] then return nil,"Requires "..def[4] end
  if a=="Dispatch" and not s.tech.Mechanization then return nil,"Requires Mechanization" end
  if a=="Mechanization" and B.count(s,"Forge")==0 then return nil,"Build a forge" end
  price=def[3]
  if B.short(s,price) then return nil,B.short(s,price) end
  paid() s.study=a
  return "Studying "..def[2].." / "..B.words(price)
 end
 if k=="Auto" then
  if not s.tech.Power or not s.tech.Automatic or B.count(s,"Workshop")==0 then return nil,"Needs Power, Automatic mill and workshop" end
  s.auto=not s.auto return s.auto and "Power on" or "Power off"
 end
 if k=="Cancel" then
  local index=tonumber(a) local j=s.queues[index]
  if not j then return nil,"Job already finished" end
  B.change(s,j.cost,1)
  table.remove(s.queues,index)
  return "Cancelled "..j.kind.." / "..(next(j.cost) and B.words(j.cost).." returned" or "crew released")
 end
 if k=="Scrap" then
  if s.frame==0 or queued(s,"Workshop") then return nil,"Cancel a partial workshop first" end
  for i,b in s.plots do if b.frame then table.remove(s.plots,i) break end end
  s.frame=0 deliver(s,"wood",2) deliver(s,"stone",1) return "Salvaged 2 wood and 1 stone"
 end
 local slot,rot,left=0,0,1
 if k=="Build" then
  slot,rot=tonumber(x),tonumber(y)
  local problem=B.checkPlan(s,a,slot,rot)
  if problem then return nil,problem end
  k=a price=B.plan[k][3]
  if k=="Workshop" then left=2 end
 elseif k=="ResumeWork" then
  if s.frame==0 then return nil,"No unfinished workshop" end
  slot=s.frame rot=B.at(s,slot).rot price={wood=4,stone=2} k="Workshop"
 elseif k=="Collect" then
  if s.pit==0 then return nil,"Mine pays at turn end" end
 elseif k=="Salvage" then
  if s.wood>=B.limit(s,"wood") then return nil,"Wood storage full" end
 elseif k=="Search" then
  -- Roll is chosen by the server on settlement, never by a client.
 elseif k=="Survey" then
  if s.seam~=0 then return nil,"Seam already surveyed" end
 elseif k=="Excavate" then
  if s.seam~=1 then return nil,"Survey a closed seam first" end
 elseif k=="Gems" then
  if s.gemBin==0 then return nil,"No diamonds at the seam" end
 elseif k=="Scout" then
  if not s.tech.Prospect or s.ridge~=0 then return nil,"Study Prospecting, then scout once" end
 elseif k=="Stabilize" then
  if s.ridge~=1 then return nil,"Survey an unsecured vein" end
 elseif k=="Extract" then
  if s.ridge~=2 or s.remaining==0 or not s.store or s.logiae>=2 then return nil,"Needs a secure vein and a free secure slot" end
  left=2
 elseif k=="Rail" then
  if s.rail or not s.tech.Power or B.count(s,"Workshop")==0 or B.count(s,"Forge")==0 or s.hall<3 then return nil,"Needs Palace 3, Power, workshop and forge" end
 elseif (k=="Mine"..(s.mine+1) or k=="Hall"..(s.hall+1)) and B.prices[k] then
  -- Fixed next tier only.
 else return nil,"Unknown order or tier" end
 if queued(s,k) then return nil,"Already in progress" end
 if #s.queues>=(s.hall>=2 and 2 or 1) then return nil,"Crew busy / see work queue" end
 if B.short(s,price) then return nil,B.short(s,price) end
 paid()
 table.insert(s.queues,{kind=k,left=left,cost=copy(price),slot=slot,rot=rot})
 return k.." booked / "..left.." turn(s)"
end
function W.preview(s,op)
 local temp=copy(s)
 return apply(temp,op,1)
end
function W.order(old,q,roll)
 if type(q)~="table" or type(q.op)~="string" or #q.op>55 or not q.op:match("^[A-Za-z0-9:]+$") or type(q.rev)~="number" or type(q.id)~="string" or #q.id>48 or not q.id:match("^[%w_%-]+$") then return nil,"Invalid order" end
 for key in q do if key~="id" and key~="rev" and key~="op" then return nil,"Unexpected field" end end
 for _,r in old.receipts do
  if q.id==r.id then
   if q.rev~=r.rev or q.op~=r.op then return nil,"Request ID already used" end
   return old,r,true
  end
 end
 if old.revision~=q.rev then return nil,"Village changed. Review the latest price." end
 local s=copy(old)
 local msg,err=apply(s,q.op,roll)
 if not msg then return nil,err end
 s.revision+=1
 Reach.update(s)
 s.progress=s.progress or {}
 if q.op=="End" then
  local t=old.tasks.wood
  if t and t.left==1 then
   s.progress.delivery=true
   msg="Wood "..old.wood.." → "..s.wood.." · "..(s.cargo.wood or 0).." carried"
   note(s,msg,"Grove")
  end
  for _,j in old.queues do if j.kind=="Collect" then s.progress.cart=true msg="Cart delivered · +"..(s.gold-old.gold).." gold" end end
 elseif q.op=="Gather" then msg="Gathering queued · +"..s.tasks.wood.qty.." at turn end"
 elseif q.op=="Collect" then msg="Cart booked · +"..math.min(s.tech.Dispatch and 8 or 4,s.pit).." gold at turn end"
 elseif q.op=="Study:Drill" or q.op=="Mine2" or q.op:find("^Build:Store:") then s.progress.invested=true end
 if q.op~="End" then note(s,msg,q.op:split(":")[1]) end
 local r={id=q.id,op=q.op,msg=msg,rev=q.rev}
 table.insert(s.receipts,1,r)
 if #s.receipts>64 then table.remove(s.receipts) end
 assert(W.valid(s),"Settlement invariant failed")
 return s,r
end
return W
