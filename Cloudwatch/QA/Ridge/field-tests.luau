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
for _,d in B.studies do
 local s=fresh()
 s.store=true s.gold=99 s.diamonds=10 s.mythos=3
 if d[4]~="" then order(s,"Study:"..d[1],true) s.tech[d[4]]=true end
 if d[1]=="Mechanization" then table.insert(s.plots,{slot=1,kind="Forge",rot=0}) end
 if d[1]=="Dispatch" then s.tech.Mechanization=true end
 s=order(s,"Study:"..d[1])
 assert(not s.tech[d[1]])
 s=order(s,"End") assert(s.tech[d[1]])
 order(s,"Study:"..d[1],true) report.studies+=1
end
for _,op in {"Hire","Mason","Gather","Quarry","Saw","Salvage","Distant","Survey","Excavate","Diamonds","Levy:1","Recruit","Train:6:Gold","Train:1:Diamonds","Place:7:1951:0","Wall:1952:2017","Wall:0:1","HireJob:2:3","Walk:3:2081","Reap","Harvest:9999"} do order(fresh(),op,true) end
for j,d in T.jobs do
 local s=fresh() local id=T.lots(s.battle)[d[4]]
 local pad=T.pads(s,j,id)[1]
 local op="Harvest:"..id
 local hire="HireJob:"..j
 local build="Place:"..j..":"..pad..":"..id
 order(s,op,true) order(s,build,true)
 s=order(s,"Study:"..d[1])
 order(s,build,true)
 s=order(s,"End")
 order(s,hire,true) order(s,op,true)
 s=order(s,build) order(s,build,true) order(s,op,true)
 s=order(s,hire) order(s,hire,true)
 local i=s.battle.field.crew[tostring(j)].i
 assert(T.distance(s.battle,i,pad)==1)
 if i~=id then s=order(s,"Walk:"..j..":"..id) end
 assert(W.preview(T.public(s),op))
 assert(W.offer(s,j).amount>0)
 local before=s.gold
 s=order(s,op) order(s,op,true)
 assert(not W.offer(s,j))
 if j==9 then
  assert(s.population==6 and s.food==5 and s.gold==before-2 and T.land(s,id)=="Land")
  order(s,"Build:Hut:6:0",true)
  s=order(order(s,"Study:Forestry"),"End")
  s=order(order(s,"Build:Hut:6:0"),"End")
  assert(B.at(s,6).kind=="Hut")
 else
  s=order(s,"End")
  s=order(s,op)
  if j==3 then assert(s.wood==8) end
 end
 report.trades+=1
end
local s=order(order(fresh(),"Study:Forestry"),"End")
s=place(s,3,2142) s=order(s,"HireJob:3")
local walk="Walk:3:2014"
assert(T.distance(s.battle,s.battle.field.crew["3"].i,2014)==2)
order(s,"Walk:3:1824",true)
s=order(s,walk)
local auto=table.clone(s) auto.era=3
local payday=order(auto,"End")
assert(payday.wood==6 and payday.food>=5 and payday.pit==0 and payday.gold>auto.gold)
assert(payday.battle.field.crop==0 and not payday.battle.field.crew["3"].worked)
local filled=table.clone(auto) filled.wood=8
assert(order(filled,"End").wood==8)
order(s,"Walk:3:2142",true)
s=order(s,"Harvest:2014") assert(s.wood==6)
s=order(s,"End")
assert(not s.battle.field.crew["3"].used and not s.battle.field.crew["3"].worked)
s=order(s,"Walk:3:2142")
s.battle.posts={["3"]=3}
order(s,"Harvest:2142",true) assert(not W.offer(s,3))
s=order(s,"Reclaim:3")
s=order(s,"Harvest:2142")
assert(W.offer(s,6).amount==10)
s=order(s,"Reap") order(s,"Reap",true)
assert(s.food==10) s=order(s,"TradeFood") assert(s.food==8)
for j=1,#T.allies do
 local a=fresh() a.era=5 a.tech.Mail=true
 a=place(a,10) a.diamonds=2
 if T.baseTier[j]>1 then order(a,"Train:"..j..":Gold",true) end
 order(a,"Improve:10",true)
 a.tech.Drill=true a.tech.Engineering=true a.gold=21
 a=order(a,"Improve:10")
 if T.baseTier[j]==3 then order(a,"Train:"..j..":Gold",true) end
 a=order(a,"Improve:10")
 order(a,"Train:"..j..":Diamonds",true)
 a=order(a,"Train:"..j..":Gold")
 assert(a.gold==5 and a.battle.army[4].hp==T.health[j]+3 and not a.battle.army[4].used)
 a.gold=0
 order(a,"Train:"..j..":Gold",true)
 a=order(a,"Train:"..j..":Diamonds") assert(a.diamonds==1)
 order(a,"Train:"..j..":Diamonds",true)
 report.troops+=1
end
local a=place(fresh(),10)
order(a,"Train:2:Gold",true)
a=place(a,11) local post=T.site(a.battle,11)
local alive,cap=T.capacity(a.battle) assert(alive==1 and cap==5)
local u=a.battle.army[1] u.hp=4 u.i=post-65
assert(T.support(a.battle,u) and T.hit(a,u)==6)
a=order(a,"End") assert(a.battle.army[1].hp==8)
a.battle.posts={["11"]=3}
assert(not T.support(a.battle,a.battle.army[1]) and select(2,T.capacity(a.battle))==3)
a=order(a,"End") assert(a.battle.army[1].hp==8)
a=order(a,"Reclaim:11")
u=a.battle.army[1]
for _,n in {1,64,-1,-64,65,-65,63,-63} do u.i=post+n assert(T.support(a.battle,u)) end
u.i=post+2 assert(not T.support(a.battle,u))
u.i=post-1 u.k=2 assert(not T.support(a.battle,u))
for _,j in {1,2,3,4,5,6,9,10,11,12,13,14} do
 local x=fresh()
 if T.jobs[j] then x.tech[T.jobs[j][1]]=true end
 if not T.site(x.battle,j) then x=place(x,j) end
 local id=T.site(x.battle,j)
 x.battle.army[2].i=id
 x.battle.army[1].i=T.moves(x.battle,id)[1]
 x=order(x,"End")
 assert(not T.available(x.battle,j) and T.status(x.battle,j)==3,T.facilities[j])
 x=order(x,"End") assert(T.status(x.battle,j)==0)
 x.battle.army[2].hp=0
 x=order(x,"Reclaim:"..j) assert(T.available(x.battle,j))
 report.sites+=1
end
local b=fresh()
local start=b.battle.army[1].i local flag=b.battle.flag
local op="Wall:"..start..":"..flag
b=order(b,op) assert(not T.sight(b.battle,start,flag))
order(b,"Act:1:"..flag,true)
b.battle.army[2].i=flag
order(b,"Act:1:"..flag,true)
b=order(b,"End") assert(T.wall(b.battle,start,flag).hp==2)
b=order(b,"End") assert(not T.wall(b.battle,start,flag))
assert(T.canHit(b.battle,b.battle.army[1],flag))
local w=fresh()
for i=1,3 do
 w=order(w,op)
 assert(T.wall(w.battle,flag,start).level==i and T.wall(w.battle,start,flag).hp==4*i)
 report.walls+=1
end
order(w,"Wall:"..flag..":"..start,true)
report.movement="Two-step move, separate work, next-turn reset, repeat harvest"
report.recovery="All economic and military sites captured, ruined and restored"
return report
