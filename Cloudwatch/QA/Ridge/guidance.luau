-- Campaign tests use the live rules, with no DataStore writes.
local rs=game.ReplicatedStorage
local B=require(rs.VillageBook)
local W=require(rs.VillageWorld)
local T=require(rs.Reach)
local function fresh() return W.campaign(nil,nil,9) end
local report={trades=0,studies=0,walls=0,troops=0,sites=0,checks=0}
local function order(s,op,fail)
 local q={id="qa"..s.revision,op=op,rev=s.revision}
 local n,r=W.order(s,q,.517)
 report.checks+=1
 if fail then assert(not n,op.." should fail") return s end
 assert(n,op.." "..tostring(r))
 local same,receipt,dup=W.order(n,q,.2)
 assert(dup and n==same and r.msg==receipt.msg)
 assert(W.valid(n))
 return n
end
local function place(s,j,target)
 local pad=T.pads(s,j,target)[1]
 assert(pad,T.facilities[j])
 return order(s,"Place:"..j..":"..pad..":"..(target or 0))
end

local function check(s,op,fragment)
 local msg,reason=W.preview(s,op)
 assert(not msg and reason:find(fragment,1,true),tostring(reason))
 order(s,op,true)
end
local s=order(fresh(),"End")
s.pit=12
s=order(s,"Search")
check(s,"Hall2","Storehouse")
check(s,"Hall2","Crew on Mythos search")
assert(W.offer(s,1).turns==0 and W.offer(s,1).amount==4)
local before=s
s=order(s,"Collect")
assert(s.gold==before.gold+4 and s.turn==before.turn and s.pit==8 and s.progress.cart and #s.queues==1)
assert(s.queues[1].kind=="Search" and s.queues[1].left==1)
s.tech.Dispatch=true
assert(W.offer(s,1).amount==8)
s=order(s,"Collect")
check(s,"Collect","Mine empty")
assert(not W.offer(s,1) and s.pit==0)
local old=fresh()
old.pit=6 old.queues={{kind="Collect",cost={},slot=0,left=1,rot=0}}
local migrated=W.open(old,true)
assert(old.pit==6 and #old.queues==1 and migrated.pit==2 and migrated.gold==16 and #migrated.queues==0 and W.open(migrated,true).gold==16)
check(s,"Study:Power","Requires Metallurgy")
for _,j in {3,5} do
 local x=fresh()
 local job=T.jobs[j]
 x=order(order(x,"Study:"..job[1]),"End")
 local target=T.lots(x.battle)[job[4]]
 x=place(x,j,target)
 x=order(x,"HireJob:"..j)
 if x.battle.field.crew[tostring(j)].i~=target then x=order(x,"Walk:"..j..":"..target) end
 local q=W.offer(x,j)
 assert(q and W.instant(x,q.op) and q.turns==0)
 local nextState=order(x,q.op)
 assert(nextState[job[5]:lower()]==x[job[5]:lower()]+q.amount and #nextState.queues==0 and nextState.turn==x.turn)
 check(nextState,q.op,"Work again")
 if j==3 then
  x.wood=8
  x=order(x,"Build:Store:"..B.free(x,"Store")..":0")
  check(x,q.op,"slots held")
  x=order(x,"Cancel:1")
  assert(x.wood==8 and #x.queues==0)
 end
end
local a=place(fresh(),10)
a.gold=0
check(a,"Train:1:Gold","more gold")
a.gold=30
local base=T.site(a.battle,10)
for _,i in T.moves(a.battle,base) do a.battle.field.walls[T.border(base,i)]={a=base,b=i,level=1,hp=4} end
check(a,"Train:1:Gold","No exit")
a.battle.field.walls={}
a=order(order(a,"Train:1:Gold"),"Train:6:Gold")
check(a,"Train:6:Gold","outpost")
local n,cap=T.capacity(a.battle)
assert(n==3 and cap==3)
return {checks=report.checks,instant="gold, Dispatch, wood, stone",legacyCart=true,crewRefund=true,blocks="materials, storage, crew, research, currency, exit, army cap"}
