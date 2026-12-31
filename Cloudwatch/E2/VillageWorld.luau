local B=require(script.Parent.VillageBook)
local Reach=require(script.Parent.Reach)
local Old=require(script.Parent.Settlement)
local M=require(script.Parent.Marchlands)
local G=require(script.Parent.Watershed)
local A=require(script.Parent.FieldArmy)
local S=require(script.Parent.Siege)
local W={}
function W.public(s) return S.public(M.public(s,Reach.public(s))) end
local function copy(t)
 if type(t)~="table" then return t end
 local a={}
 for k,v in t do a[k]=copy(v) end
 return a
end
local function fresh(mini)
 local s=Old.new()
 s.schema=2 s.seed=1755 s.mini=mini
 s.ore=0 s.diamonds=0 s.mythos=0 s.logiae=0
 s.stonekeeper=false s.smith=false s.hall=1 s.plots={} s.queues={} s.frame=0
 s.population=5 s.food=0 s.shortage=0 s.cargo={} s.tasks={} s.tech={} s.study=""
 s.seam=0 s.diamondBin=0 s.attempts=0 s.found=false s.ridge=0 s.remaining=4 s.rail=false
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
  -- Only this compatibility path reads the pre-Diamonds format. Preserve IDs for retries.
  if record.gemBin~=nil then
   record=copy(record)
   record.diamondBin=record.diamondBin or record.gemBin
   record.gemBin=nil
   local function convert(line)
    if type(line)=="string" then
     return (line:gsub("%f[%a]Gems%f[%A]","Diamonds"):gsub("%f[%a]Gem%f[%A]","Diamond"):gsub("%f[%a]gems%f[%A]","diamonds"):gsub("%f[%a]gem%f[%A]","diamond"))
    end
    return line
   end
   for _,list in {record.queues,record.log,record.receipts} do
    for i,row in list do
     if type(row)=="table" then
      for key,value in row do if key~="id" then row[key]=convert(value) end end
     else list[i]=convert(row) end
    end
   end
  end
  -- Convert old inventory, pending deliveries and refunds once, without mutating the save.
  if record.metal~=nil then
   record=copy(record)
   local function exchange(wallet)
    if wallet and wallet.metal~=nil then
     wallet.gold=(wallet.gold or 0)+wallet.metal
     wallet.metal=nil
    end
   end
   exchange(record) exchange(record.cargo)
   for _,row in record.queues do exchange(row.cost) end
   local pending=record.tasks.metal
   if pending then record.gold+=pending.qty record.tasks.metal=nil end
   if record.route and record.route.region then
    local lines=record.route.region.lines
    lines.gold=lines.metal or lines.gold lines.metal=nil
   end
  end
  assert(record.mini==mini and W.valid(record),"Unsupported save")
  if record.stars~=nil then
   -- Convert a private copy, including on retries against the same old value.
   record=table.clone(record)
   record.gold+=record.stars
   record.stars=nil
  end
  if record.battle and record.battle.keep then
   local board=assert(G.upgrade(record.battle),"World version mismatch")
   if board~=record.battle then record=table.clone(record) record.battle=board end
  end
  if record.era and not record.battle.field then
   record=copy(record) Reach.init(record,true)
  end
  -- Settle an older save's already dispatched cart once, on a private copy.
  if record.battle and record.battle.field then
   for i,j in record.queues do
    if j.kind=="Collect" then
     record=copy(record)
     local n=math.min(record.pit,record.tech.Dispatch and 8 or 4)
     record.pit-=n record.gold+=n table.remove(record.queues,i)
     record.progress=record.progress or {} record.progress.cart=true
     break
    end
   end
  end
  if record.route and not record.route.region then record=copy(record) M.init(record) end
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
  local hired,quarrier=s.worker,s.stonekeeper
  s.battle=Reach.start() Reach.setup(s,seed)
  if hired~="" or quarrier then s.worker=hired s.stonekeeper=quarrier Reach.init(s,true) end
 end
 if not s.battle.field then Reach.init(s,true) end
 return s
end
function W.points(s)
 return math.min(9999,s.ascents or 0)*100000+s.era*10000+math.min(99,s.battle.hp)*100+math.max(0,9-Reach.round(s))
end
function W.valid(s)
 if type(s)~="table" or s.schema~=2 or type(s.mini)~="boolean" or s.tribe~="Sunward" then return false end
 for _,name in {"queues","tasks","log","tech","receipts","plots","cargo"} do if type(s[name])~="table" then return false end end
 local function whole(n) return type(n)=="number" and n>=0 and n%1==0 end
 if s.route~=nil then
  local t=s.route
  if type(t)~="table" or type(t.open)~="boolean" or not whole(t.stock) or not whole(t.id) or t.stock>12 or t.stock<6 then return false end
  if not M.valid(t,whole) then return false end
  if t.cart~=nil then
   local c=t.cart
   if type(c)~="table" or c.material~=nil and not table.find({"wood","food","stone"},c.material) or c.id~=t.id or not whole(c.qty) or c.qty<1 or c.qty>6 or not whole(c.due) or type(c.port)~="boolean" or c.from~="Iris" or c.to~="Home" then return false end
  end
 end
 for _,k in B.resources do
  if not whole(s[k]) or not whole(s.cargo[k] or 0) or s[k]>B.limit(s,k) then return false end
 end
 for _,k in {"revision","turn","mine","hall","pit","diamondBin","seam","attempts","population","food","remaining","frame","ridge"} do if not whole(s[k]) then return false end end
 for _,name in {"rail","auto","smith","stonekeeper","tracks"} do if type(s[name])~="boolean" then return false end end
 if s.stars~=nil and (not whole(s.stars) or s.stars>8) then return false end
 if s.lastTrade~=nil and not whole(s.lastTrade) then return false end
 local function spent(t,limit)
  if t==nil then return true end
  if type(t)~="table" then return false end
  for k,v in t do
   local i=type(k)=="string" and tonumber(k)
   if not whole(i) or i<1 or i>limit or tostring(i)~=k or v~=true then return false end
  end
  return true
 end
 if not S.valid(s) or not A.valid(s) then return false end
 if not spent(s.harvests,20) then return false end
 if s.study~="" and not B.tech[s.study] then return false end
 if type(s.village)~="string" or type(s.searchResult)~="string" or not whole(s.shortage) then return false end
 for _,t in s.tasks do if not whole(t.left) or t.left==0 or not whole(t.qty) then return false end end
 if s.storageLevel and (not whole(s.storageLevel) or s.storageLevel<1 or s.storageLevel>3) then return false end
 for _,b in s.plots do if b.level and (not whole(b.level) or b.level<1 or b.level>3) or not B.plan[b.kind] or not whole(b.slot) or b.slot<1 or b.slot>20 or not whole(b.rot) or b.rot>3 then return false end end
 if s.ascents~=nil and not whole(s.ascents) then return false end
 if s.crest~=nil and (not whole(s.crest) or s.crest<1 or s.crest>3) then return false end
 if s.book~=nil and type(s.book)~="table" then return false end
 if s.works then
  if type(s.works)~="table" then return false end
  for k,n in s.works do if not table.find(B.works,k) or not whole(n) or n<1 or n>3 then return false end end
 end
 if s.era and (not whole(s.era) or s.era<1 or s.era>5 or not whole(s.crowns) or s.crowns>s.era) then return false end
 if s.mini and (type(s.battle)~="table" or type(s.battle.army)~="table" or not whole(s.battle.hp) or not whole(s.battle.kills) or #s.battle.army<3 or type(s.battle.result)~="string") then return false end
 if s.battle and s.battle.profile then
  local b=s.battle
  if b.profile~=2 or type(b.memory)~="table" or not whole(b.seed) or not whole(b.keep) then return false end
  if not spent(b.cuts,4096) then return false end
  if b.posts~=nil then
   if type(b.posts)~="table" then return false end
   for k,h in b.posts do
    if (type(k)~="string" or not Reach.facilities[tonumber(k)] or tostring(tonumber(k))~=k) or (h~=0 and h~=3) then return false end
   end
  end
  if b.field then
   local f=b.field
   if type(f)~="table" or not whole(f.crop) or f.crop>15 then return false end
   if f.levels then
    if type(f.levels)~="table" then return false end
    for key,lv in f.levels do
     if not Reach.improvement(b,tonumber(key)) or not whole(lv) or lv<1 or lv>3 then return false end
    end
   end
   for _,k in {"sites","crew","walls","targets","reserved","uses"} do if type(f[k])~="table" then return false end end
   local function tile(i) return whole(i) and i>0 and i<=4096 end
   local occupied={}
   for k,i in f.sites do
    local j=type(k)=="string" and tonumber(k)
    if not j or tostring(j)~=k or not (Reach.jobs[j] or j>=10 and j<=13 and whole(j)) or not tile(i) or occupied[i] then return false end
    occupied[i]=true
   end
   local crew={}
   for k,w in f.crew do
    if not f.sites[k] or not Reach.jobs[tonumber(k)] or type(w)~="table" or not tile(w.i) or crew[w.i] or type(w.used)~="boolean" or type(w.worked)~="boolean" then return false end
    crew[w.i]=true
   end
   for key,w in f.walls do
    if type(w)~="table" or not tile(w.a) or not tile(w.b) or Reach.distance(b,w.a,w.b)~=1 or Reach.border(w.a,w.b)~=key or not whole(w.level) or w.level<1 or w.level>3 or not whole(w.hp) or w.hp<1 or w.hp>w.level*4 then return false end
   end
   for _,n in f.uses do if not whole(n) or n>2 then return false end end
  end
  local taken={}
  for _,u in b.army do
   if not whole(u.i) or u.i<1 or u.i>4096 or not whole(u.hp) then return false end
   if u.hp>0 then if taken[u.i] then return false end taken[u.i]=true end
  end
 end
 if s.turn<1 or s.mine<1 or s.mine>4 or s.pit>B.output[s.mine]*3 or s.hall<1 or s.hall>4 or #s.queues>(s.hall>1 and 2 or 1) or s.diamondBin>3 then return false end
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
W.loadOffer=M.load
local function settle(s,roll,away)
 local function log(msg,site) note(s,msg,site) end
 local before=s.turn
 M.init(s)
 local harvest=B.harvest(s)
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
  elseif j.kind=="Diamonds" then
   log("Delivered "..s.diamondBin.." diamonds","Seam") s.diamonds+=s.diamondBin s.diamondBin=0
  elseif j.kind=="Salvage" then deliver(s,"wood",2) log("Salvaged 2 wood")
  elseif j.kind=="Search" then
   s.attempts+=1
   if roll<.15 or (not s.found and s.attempts>=3) then
    s.mythos+=1 s.found=true s.searchResult="Found 1 Mythos"
   else s.searchResult="No find" end
   log("Search "..s.attempts.." / "..s.searchResult,"Mine")
  end
 end
 if Reach.available(s.battle,1) then s.pit=math.min(B.output[s.mine]*3,s.pit+harvest) end
 if s.seam==2 and Reach.available(s.battle,2) then s.diamondBin=math.min(3,s.diamondBin+B.tier(s,2)) end
 local food,mill=B.neighborOutput(s)
 if s.battle and s.battle.sites then
  if Reach.available(s.battle,6) then
   if s.battle.field then
    local f=s.battle.field f.crop=math.min(15,f.crop+5+food+(Reach.level(s.battle,6)-1)*2) food=0
   else food+=5 end
  end
 end
 if s.era==3 then food+=1 end
 if not away and s.era==2 and Reach.round(s)==5 and s.pit>0 then
  local scorch=math.min(2,s.pit) s.pit-=scorch log("Embers · lost "..scorch.." uncollected gold","Mine")
 end
 s.shortage=math.max(0,s.population-s.food-food)
 s.food=math.max(0,s.food+food-s.population)
 if s.food>=4 then s.food-=4 s.population+=1 log("Population grew to "..s.population,"District") end
 local income=0
 for _,lot in s.plots do
  if lot.kind~="Store" then income+=(lot.level or 1)-1 end
 end
 if s.battle and Reach.available(s.battle,4) then income+=Reach.level(s.battle,4)-1 end
 if income>0 then s.gold+=income log("District · +"..income.." gold","Market") end
 local ore=B.count(s,"Ore")*(s.tech.Kiln and 4 or 3)
 if ore>0 then s.ore+=math.min(ore,B.limit(s,"ore")-s.ore) end
 if s.route and not away then
  local received=M.arrive(s,s.turn+1)
  if received then log(received,"Palace") end
  M.produce(s,log)
 end
 for _,k in {"wood","stone","gold"} do
  local t=s.tasks[k]
  if t then
   t.left-=1
   if t.left<=0 then
    local n=deliver(s,k,t.qty)
    s.tasks[k]=nil log("Delivered "..n.." "..k,k=="wood" and "Grove" or "District")
   end
  elseif s.auto and not s.route and (not s.era or k=="gold") and not ((s.cargo[k] or 0)>0) then
   if k=="wood" and B.count(s,"Mill")>0 and s.wood<B.limit(s,k) then deliver(s,k,3)
   elseif k=="stone" and s.stonekeeper and s.stone<B.limit(s,k) then deliver(s,k,2)
   elseif k=="gold" and B.count(s,"Forge")>0 and s.ore>=2 and s.gold<B.limit(s,k) then s.ore-=2 deliver(s,k,2) end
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
   log("Island secured · +"..prize.." gold for "..s.village,"Battle")
  end
 end
 s.turn+=1
 if s.route then M.next(s,log) end
 if s.siege then S.finish(s,deliver,log) end
 if s.corps then A.tick(s,roll,log) end
 return "Turn "..before.." complete"
end
local function recordFinds(s)
 if not s.era then return end
 s.book=s.book or {}
 for _,lot in s.plots do if not lot.frame then s.book[lot.kind]=true end end
 if s.found then s.book.Mythos=true end
 if s.rail then s.book.Rail=true end
 if s.crest==nil then s.crest=1 end
 if s.battle.army[2] and s.battle.army[2].hp==0 then s.book["Boss"..s.era]=true end
 if s.battle.result=="Victory" then s.book["Island"..s.era]=true end
end
function W.caravan(old,now,roll)
 if not old or not old.lastOrderAt or not old.era or old.battle.result~="" then return nil end
 local hours=math.min(8,math.floor((now-old.lastOrderAt)/3600))
 local s=copy(W.open(old,old.mini))
 local count=0
 for i=1,hours do
  if not next(s.tasks) and #s.queues==0 and s.study=="" then break end
  if s.tasks.wood then s.progress=s.progress or {} s.progress.delivery=true end
  for _,j in s.queues do if j.kind=="Collect" then s.progress=s.progress or {} s.progress.cart=true end end
  settle(s,roll,true) count+=1
 end
 if count==0 then return nil end
 s.revision+=1 s.lastOrderAt=now
 recordFinds(s)
 local done={}
 if old.study~="" and s.study=="" then table.insert(done,old.study) end
 if #s.plots>#old.plots then table.insert(done,s.plots[#s.plots].kind) end
 if s.mine>old.mine then table.insert(done,"Mine "..s.mine) end
 for _,name in {"wood","gold","stone","diamonds"} do
  if s[name]~=old[name] then table.insert(done,string.format("%+d %s",s[name]-old[name],name)) end
 end
 s.caravan="Caravan · "..count..(count==1 and " shift" or " shifts").." · "..(#done>0 and table.concat(done," · ") or "See Journal")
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
 local arity=S.ops[k] and S.ops[k][1] or A.ops[k] and A.ops[k][1] or ({Deposit=3,Withdraw=3,CrewIris=2,MoveScout=2,Improve=2,Renovate=2,Machine=2,Place=4,HireJob=2,Train=3,Wall=3,Walk=3,Harvest=2,Ration=2,Reclaim=2,Raise=2,Name=2,Levy=2,Crest=2,Build=4,Study=2,Act=3,Cancel=2})[k] or 1
 if #fields~=arity or op:find("::") or op:sub(-1)==":" then return nil,"Malformed order" end
 local price=B.prices[k] or {}
 local function paid()
  B.change(s,price,-1)
 end
 if k=="AssistStudy" or k=="AssistCollect" then
  local flag=k=="AssistStudy" and "studyOff" or "gatherOff"
  s[flag]=not s[flag]
  return (flag=="studyOff" and "Auto-research" or "Auto-collect")..(s[flag] and " off" or " on")
 end
 if k=="Renovate" then
  for _,lot in s.plots do
   if tostring(lot.slot)~=a or lot.frame then continue end
   local level=lot.level or 1
   if level>=3 then return nil,"Maximum level reached" end
   local key=level==1 and "Tools" or "Masonry"
   if not s.tech[key] then return nil,"Research "..key.." first" end
   if s.gold<level*4 then return nil,"Short "..(level*4-s.gold).." gold" end
   s.gold-=level*4 lot.level=level+1
   if lot.kind=="Store" then s.storageLevel=lot.level end
   return B.plan[lot.kind][2].." · Level "..lot.level
  end
  return nil,"Choose a finished building"
 end
 if k=="Name" and s.era then
  local i=tonumber(a)
  if not i or not B.islands[i] then return nil,"Select an island name" end
  s.village=B.islands[i] return "Charter · "..s.village
 end
 if k=="Crest" and s.era then
  local style=tonumber(a)
  if not style or style%1~=0 or style<1 or style>3 or (style==3 and s.crowns<1 and (s.ascents or 0)<1) then return nil,"Secure Fir Gate to unlock" end
  s.crest=style
  return "Standard raised"
 end
 if k=="Ascend" then
  if s.crowns~=5 or s.battle.result~="Victory" then return nil,"Secure Crownfall first" end
  local name,book=s.village,s.book
  local keep,receipts,level,crest,week=s.revision,s.receipts,(s.ascents or 0)+1,s.crest,s.week
  local nextCycle=W.campaign(nil,nil,week or 9)
  table.clear(s)
  for name,v in nextCycle do s[name]=v end
  s.week=week s.revision=keep s.receipts=receipts s.ascents=level s.crest=crest s.village=name s.book=book
  s.gold+=math.min(level,5)
  return "Ascended · "..level.." · standard retained"
 end
 if k=="Restart" and s.era then
  if s.battle.result=="Victory" and s.era<5 then s.beaconPaid=false end
  if s.battle.result=="Victory" then s.era=math.min(5,s.era+1) end
  s.battle=Reach.start()
  s.harvests=nil
  Reach.setup(s,s.week and (s.week+(s.era-1)*97) or 1+math.floor(roll*1000000))
  return Reach.eras[s.era][1].." · "..s.village.." supplies retained"
 end
 if k=="Restart" and s.mini then
  local keep=s.revision local receipts=s.receipts
  local seed=1+math.floor(roll*1000000)
  table.clear(s)
  for name,v in W.open(nil,true,seed) do s[name]=v end
  s.revision=keep s.receipts=receipts
  return "Lantern Reach restarted"
 end
 if S.ops[k] then return S.apply(s,k,a,roll) end
 if s.siege then
  local d=s.siege
  if d.live and (k=="Skirmish" or k=="MarchUnit" or k=="Disband") then return nil,"Finish the siege before leaving the garrison" end
  if d.job and (k=="Ward" or k=="MendWard" or k=="SalvageBay") then return nil,"Civilian crew occupied until T"..d.job.due end
  if d.hp==0 and (k=="ToggleGate" or k=="RestoreGate") then return nil,"Breach · use Repairs to rebuild for 10 wood" end
  if not d.trail and (k=="Collect" or k=="Excavate" or k=="Harvest" and Reach.land(s,tonumber(a) or -1)=="Rock") then return nil,"Mine cut off · patch the trail for 2 stone in Repairs" end
 end
 if A.ops[k] then
  if s.battle.result~="" and not ({Ward=true,MendWard=true,Priority=true,Medicine=true,SalvageBay=true,Recall=true})[k] then return nil,"Start the next island to issue field orders" end
  return A.apply(s,k,a,x,y,roll)
 end
 if s.mini and s.battle.result~="" then return nil,"Campaign finished" end
 if k=="CharterIris" then
  if not s.era or s.route then return nil,"One Iris charter per campaign cycle" end
  if not s.store then return nil,"Build a Storehouse at the Palace first" end
  s.route={stock=12,open=true,id=0}
  M.init(s)
  if s.auto then s.route.region.lines.gold=true end
  return "Iris joined · 6 of 12 wood reserved locally"
 end
 if M.pages[k] then return M.apply(s,k,a,x) end
 local f=s.battle and s.battle.field
 if k=="Improve" or k=="Place" or k=="Train" or k=="HireJob" or k=="Walk" or k=="Wall" or k=="Reap" then
  if not f then return nil,"Enter a campaign first" end
  return Reach.fieldOrder(s,k,a,x,y)
 end
 if f then
  if ({Hire=true,Mason=true,Gather=true,Quarry=true,Distant=true,Saw=true,Salvage=true})[k] then return nil,"Research, build and send a worker to the deposit" end
  if k=="Build" and a=="Ore" and (not f.crew["5"] or not Reach.available(s.battle,5)) then return nil,"Research Mining and staff a quarry" end
  if (k=="Excavate" or k=="Survey" or k=="Diamonds") and (not f.crew["2"] or not Reach.available(s.battle,2)) then return nil,"Staff your diamond mine" end
 end
 if k=="Harvest" then
  local id=tonumber(a)
  if not id or tostring(id)~=a then return nil,"Select a deposit" end
  local kind,slot=Reach.land(s,id)
  local gains={Vein={"gold",4},Rock={"stone",3},Timber={"wood",3},Crystal={"diamonds",1},Herd={"food",5}}
  local reward=gains[kind]
  if not reward then return nil,"No resource in your territory" end
  local u=Reach.at(s.battle,id)
  if u and u.k~=1 then return nil,"Drive the invaders off first" end
  local key,n=table.unpack(reward)
  local uses=1
  if f then
   local j=Reach.job(kind) local job=Reach.jobs[j]
   if not job or not s.tech[job[1]] then return nil,"Research "..(job and job[1] or "the trade").." first" end
   if not Reach.available(s.battle,j) then return nil,"Build or reclaim "..Reach.facilities[j] end
   local w=f.crew[tostring(j)]
   if not w or w.i~=id then return nil,"Send a "..job[3].." to this tile" end
   if s.route and s.auto and s.route.region.lines[key] and not M.reason(s,key) then return nil,"Switch the "..key.." line to manual in Trade routes" end
   if w.worked then return nil,"Work again next turn" end
   if j==3 then n=B.load(s) elseif j==5 then n=2+B.tier(s,5)+(s.tech.Masonry and 1 or 0) elseif j==2 then n=B.tier(s,2) end
   if kind~="Herd" then uses=3 end
   if j==9 or j==14 then n+=Reach.level(s.battle,j)-1 end
   w.worked=true
   local reserved=W.reserved(s)[key] or 0
   n=math.min(n,B.limit(s,key)-s[key]-reserved)
   if n<=0 then
    if reserved>0 then return nil,reserved.." "..key.." slots held for refunds. Finish the queued work first." end
    return nil,key.." full ("..s[key].."/"..B.limit(s,key).."). Spend some"..(s.store and " first." or " or build a Storehouse.")
   end
  end
  if kind=="Herd" then
   if not s.tech.Hunting then return nil,"Research Hunting first" end
   if s.gold<2 then return nil,"Hunt costs 2 gold. Collect "..(2-s.gold).." more from the mine." end
   s.gold-=2 s.population+=1
  end
  if s[key]+n>B.limit(s,key) then return nil,"Make room for "..n.." "..key end
  s[key]+=n
  if f then
   local count=(f.uses[a] or 0)+1
   if count<uses then f.uses[a]=count return "+"..n.." "..key.." · "..(uses-count)..(uses-count==1 and " harvest left" or " harvests left") end
   f.uses[a]=nil
  end
  local owner=slot and s or s.battle
  local field=slot and "harvests" or "cuts"
  owner[field]=owner[field] or {} owner[field][tostring(slot or id)]=true
  return (kind=="Herd" and "+1 citizen  ·  " or "").."+"..n.." "..(key=="diamonds" and "diamond" or key)
 end
 if k=="TradeFood" then
  if not s.battle or not s.battle.sites or not Reach.available(s.battle,4) then return nil,"Recover the market" end
  if s.lastTrade==s.turn then return nil,"Trade again next turn" end
  if s.food<2 then return nil,"Need 2 food" end
  s.lastTrade=s.turn s.food-=2 s.gold+=2
  return "Market · −2 food  +2 gold"
 end
 if k=="Ration" then
  local i=tonumber(a)
  local u=s.battle and s.battle.army[i]
  if not u or u.k~=1 or u.hp<=0 or u.hp>=(u.maxHp or u.hp) then return nil,"Choose a wounded ally" end
  if s.food<2 then return nil,"Need 2 food" end
  local n=math.min(3,u.maxHp-u.hp)
  u.hp+=n s.food-=2 return u.unit.." recovered "..n.." HP"
 end
 if k=="Quarry" and not Reach.available(s.battle,5) then return nil,"Reclaim the quarry" end
 if k=="Raise" then
  local i=tonumber(a)
  if not i or i<2 or not B.works[i] then return nil,"Unknown trade" end
  if B.tier(s,i)>=3 then return nil,"Masterwork complete" end
  if i==2 and s.seam<2 and not (f and f.crew["2"]) then return nil,"Excavate the seam first" end
  if i==3 and s.worker=="" and not (f and f.crew["3"]) then return nil,"Hire a lumberjack" end
  if i==4 and (not s.smith or B.count(s,"Forge")==0) then return nil,"Build a forge and hire a smith" end
  if i==5 and not s.stonekeeper and not (f and f.crew["5"]) then return nil,"Hire a stonekeeper" end
  price=B.price(s,i)
  if B.short(s,price) then return nil,B.short(s,price) end
  paid() s.works=s.works or {} s.works[B.works[i]]=B.tier(s,i)+1
  return B.trade[i].." · Level "..B.tier(s,i)
 end
 if k=="End" then
  local ok,reason=S.resolve(s,roll)
  if not ok then return nil,reason end
  return settle(s,roll)
 end
 if k=="Reclaim" or k=="Act" or k=="Levy" or k=="Recruit" or k=="Shield" then return Reach.action(s,k,a,x) end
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
  local resource=({Gather="wood",Quarry="stone",Distant="stone",Smelt="gold",Saw="wood"})[k]
  if s.route and s.auto and s.route.region.lines[resource] and not M.reason(s,resource) then return nil,"Switch to manual in Trade routes" end
  if s.tasks[resource] then return nil,"Worker already assigned" end
  if (s.cargo[resource] or 0)>0 or s[resource]>=B.limit(s,resource) then return nil,"Make space for "..resource end
  local _,mill,qty=B.neighborOutput(s)
  local t={left=1,qty=4}
  if resource=="wood" then
   if s.worker=="" then return nil,"Hire a lumberjack" end
   if k=="Gather" and s.battle and s.battle.keep then
    local b=s.battle
    if not Reach.available(b,3) then return nil,"Reclaim the grove in Defense or salvage wood" end
    local id=b.sites and b.sites[2]
    local cell=id and b.cells and b.cells[tostring(id)]
    if not id or Reach.distance(b,b.keep,id)~=2 or (b.cells and (not cell or cell[1]~=0 or cell[4]~=0)) then
     return nil,"Grove unavailable. Salvage at the Palace."
    end
   end
   if k=="Saw" and B.count(s,"Mill")==0 then return nil,"Build a sawmill first" end
   if k=="Saw" then t.qty=mill else t.qty=B.load(s) end
  elseif resource=="stone" then
   if not s.stonekeeper then return nil,"Hire a stonekeeper" end
   t.qty=(k=="Distant" and 7 or (s.tech.Masonry and 4 or 3))+B.tier(s,5)-1
   if k=="Distant" then t.left=s.tech.Riding and 2 or 3 end t.left+=B.wind(s)
  else
   if not s.smith or B.count(s,"Forge")==0 then return nil,"Hire a smith at a forge" end
   if s.ore<2 then return nil,"Supply 2 ore from an ore mine" end
   t.qty=math.min(B.smelting(s),math.floor(s.ore/2)*2)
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
  table.remove(s.queues,index)
  for key,n in j.cost do deliver(s,key,n) end
  return "Cancelled "..B.project(j.kind).." / "..(next(j.cost) and B.words(j.cost).." returned" or "crew released")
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
  if not Reach.available(s.battle,1) then return nil,"Reclaim the gold mine in Defense" end
  if s.pit==0 then return nil,"Mine empty. End turn for +"..B.harvest(s).." gold in the cart." end
  if f then
   local amount=math.min(s.pit,s.tech.Dispatch and 8 or 4)
   s.pit-=amount s.gold+=amount
   return "+"..amount.." gold now · "..s.pit.." left at the mine"
  end
 elseif k=="Salvage" then
  if s.wood>=B.limit(s,"wood") then return nil,"Wood storage full" end
 elseif k=="Search" then
  -- Roll is chosen by the server on settlement, never by a client.
 elseif k=="Survey" then
  if s.seam~=0 then return nil,"Seam already surveyed" end
 elseif k=="Excavate" then
  if s.seam~=1 then return nil,"Survey a closed seam first" end
 elseif k=="Diamonds" then
  if not Reach.available(s.battle,2) then return nil,"Reclaim the diamond mine in Defense" end
  if s.diamondBin==0 then return nil,"No diamonds at the seam" end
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
 local reasons={}
 if queued(s,k) then
  for _,j in s.queues do if j.kind==k then return nil,B.project(k).." underway. Finish in "..B.time(j.left).."." end end
 end
 for _,key in B.resources do
  local need=price[key] or 0
  if need>B.limit(s,key) then
   local expanding=queued(s,"Store")
   table.insert(reasons,(expanding and "Finish Storehouse" or "Build Storehouse").." ("..key.." "..s[key].."/"..B.limit(s,key)..", need +"..(need-s[key])..").")
  elseif need>s[key] then
   table.insert(reasons,"Need "..(need-s[key]).." more "..key.." ("..s[key].."/"..need..").")
  end
 end
 if s.siege and s.siege.job then return nil,"Wall crew busy until T"..s.siege.job.due end
 if s.corps and s.corps.work then return nil,"Crew on hospital duty until T"..s.corps.work.due end
 if #s.queues>=(s.hall>=2 and 2 or 1) then
  local first=s.queues[1]
  for _,job in s.queues do if job.left<first.left then first=job end end
  table.insert(reasons,"Crew on "..B.project(first.kind).." for "..B.time(first.left)..".")
 end
 if #reasons>0 then return nil,table.concat(reasons," ") end
 paid()
 table.insert(s.queues,{kind=k,left=left,cost=copy(price),slot=slot,rot=rot})
 return B.project(k).." started · "..B.time(left).." left"
end
function W.preview(s,op)
 local temp=copy(s)
 return apply(temp,op,1)
end
-- Use the same validation and yield as a real dispatch. Reading an offer
-- must never queue a worker, consume a turn or grant inventory.
local dispatch={
 [1]={"Collect","Gold","Send gold cart",2},
 [2]={"Diamonds","Diamonds","Haul diamonds",5},
 [3]={"Gather","Wood","Gather wood",3},
 [5]={"Quarry","Stone","Quarry stone",4},
}
function W.instant(s,op)
 if not s.battle or not s.battle.field then return false end
 local id=op:match("^Harvest:(%d+)$")
 return op=="Collect" or op=="Reap" or (id~=nil and Reach.land(s,tonumber(id))~="Herd")
end
function W.offer(s,site)
 local f=s.battle and s.battle.field
 if f and s.battle.result=="" then
  if site==1 then
   if s.siege and not s.siege.trail or s.pit<=0 or not Reach.available(s.battle,1) then return end
   local n=math.min(s.pit,s.tech.Dispatch and 8 or 4)
   return {op="Collect",label="Claim gold",amount=n,kind="Gold",index=2,turns=0,desc="+"..n.." gold now"}
  end
  if site==6 and f.crop>0 and Reach.available(s.battle,6) then return {op="Reap",label="Collect food",amount=f.crop,kind="Food",index=7,turns=0,desc="+"..f.crop.." food now"} end
  local job=Reach.jobs[site]
  local w=f.crew[tostring(site)]
  if job and w and Reach.land(s,w.i)==job[2] then
   local trial=copy(s) local op="Harvest:"..w.i
   local msg=apply(trial,op,1)
   if msg then
    local key=site==2 and "diamonds" or job[5]:lower()
    return {op=op,label="Gather "..job[5]:lower(),kind=job[5],index=job[6],amount=trial[key]-s[key],turns=0,desc=msg}
   end
  end
  if site~=1 and site~=2 then return end
 end
 local d=dispatch[site]
 if not d or (s.battle and s.battle.result~="") then return end
 local trial=copy(s)
 if not apply(trial,d[1],1) then return end
 local taskInfo=site==3 and trial.tasks.wood or site==5 and trial.tasks.stone
 local amount=taskInfo and taskInfo.qty or site==1 and math.min(s.pit,s.tech.Dispatch and 8 or 4) or s.diamondBin
 local turns=taskInfo and taskInfo.left or 1
 if amount<=0 then return end
 local room=taskInfo and B.limit(s,d[2]:lower())-s[d[2]:lower()] or amount
 local eta=turns==1 and "at turn end" or "in "..turns.." turns"
 local detail="+"..amount.." "..d[2]:lower().." "..eta.."."
 if room<amount then detail=detail.." "..(amount-room).." will stay with the worker." end
 return {op=d[1],label=d[3],amount=amount,kind=d[2],index=d[4],turns=turns,desc=detail}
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
 if old.revision~=q.rev then return nil,"Village changed. Open the action again for its new price." end
 local s=copy(old)
 M.init(s)
 -- Resolve unused, free worker actions before the turn resets. Paid hunts
 -- and orders that need travel always remain the player's choice.
 local function gather(site)
  local offer=W.offer(s,site)
  if not offer or not W.instant(s,offer.op) then return end
  local reward=apply(s,offer.op,roll)
  if reward then
   -- Each cart still uses its normal capacity. Empty the remaining carts
   -- in the same transaction so higher mine levels never require extra taps.
   if site==1 then
    local total=offer.amount
    while s.pit>0 do
     local before=s.pit
     if not apply(s,"Collect",roll) or s.pit>=before then break end
     total+=before-s.pit
    end
    reward="Mine · +"..total.." gold"
   end
   note(s,reward,Reach.facilities[site])
   s.progress=s.progress or {}
   if site==3 then s.progress.delivery=true elseif site==1 then s.progress.cart=true end
  end
 end
 if q.op=="End" and not s.gatherOff and (s.era or 0)>=3 and s.battle and s.battle.field then
  for _,site in {3,5,2,14} do gather(site) end
 end
 local msg,err=apply(s,q.op,roll)
 if not msg then return nil,err end
 if not s.gatherOff and (q.op=="End" or q.op=="Restart" or q.op=="AssistCollect") and (s.era or 0)>=3 and s.battle and s.battle.field then
  gather(1) gather(6)
 end
 -- Scripted Island 1/2 interactions own their resources. Never auto-spend rare currency.
 if q.op=="End" and (s.era or 0)>=3 and s.battle.field and not s.studyOff and old.study=="" and s.battle.result=="" then
  for _,def in B.studies do
   local price=def[3]
   if not s.tech[def[1]] and price.gold and not price.diamonds and s.gold>=price.gold+4 and apply(s,"Study:"..def[1],roll) then
    local notice="Auto-research · "..def[2].." · "..price.gold.." gold"
    note(s,notice,"Study") msg=msg.." · "..notice break
   end
  end
 end
 s.revision+=1
 recordFinds(s)
 Reach.update(s)
 s.progress=s.progress or {}
 if q.op=="End" then
  local t=old.tasks.wood
  if t and t.left==1 then
   s.progress.delivery=true
   msg="Wood "..old.wood.." → "..s.wood.." · "..(s.cargo.wood or 0).." carried"
   note(s,msg,"Grove")
  end
  for _,j in old.queues do if j.kind=="Collect" then s.progress.cart=true msg="Cart delivered · +"..math.min(old.tech.Dispatch and 8 or 4,old.pit).." gold" end end
 elseif q.op:match("^Harvest:") and s.wood>old.wood then s.progress.delivery=true
 elseif q.op=="Gather" then msg="Gathering queued · +"..s.tasks.wood.qty.." at turn end"
 elseif q.op=="Collect" and s.battle and s.battle.field then s.progress.cart=true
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
