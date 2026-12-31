-- Execute in Studio's Server context. Fixtures never write live saves.
local rs=game.ReplicatedStorage
local B=require(rs.VillageBook)
local W=require(rs.VillageWorld)
local Reach=require(rs.Reach)
local function cmd(s,op,deny)
 local q={id="qa"..s.revision,op=op,rev=s.revision}
 local n,r=W.order(s,q,.517)
 if deny then assert(not n,op.." should fail") return s end
 assert(n,op.." "..tostring(r))
 local _,_,duplicate=W.order(n,q,.517)
 assert(duplicate,op.." not recognized")
 return n
end
-- Isolate pre-field scenarios for legacy saves. Release campaigns use field-tests.luau.
local function fresh() local t=W.campaign(nil,nil,9) t.battle.field=nil return t end
local summary={studies=0,islands=0,activeWins=0}
for i=16,#B.studies do
 local def=B.studies[i]
 local s=fresh()
 if def[4]~="" then
  cmd(s,"Study:"..def[1],true)
  s.tech[def[4]]=true
 end
 s=cmd(s,"Study:"..def[1])
 assert(s.study==def[1] and not s.tech[def[1]])
 s=cmd(s,"End")
 assert(s.tech[def[1]])
 cmd(s,"Study:"..def[1],true)
 summary.studies+=1
end
for i=1,5 do
 local s=fresh()
 s.era=i s.crowns=i-1 s.battle=Reach.start()
 s.tech.Wind=true s.tech.Mail=true s.tech.Bulwark=true s.tech.Ballista=true
 Reach.setup(s,9) s.battle.field=nil
 assert(s.battle.army[2].rank==Reach.eras[i][2] and s.battle.hp==17)
 cmd(s,"Levy:"..(i+1),true)
 s=cmd(s,"Levy:"..i)
 local u=s.battle.army[4]
 assert(u.unit==Reach.allies[i] and u.hp==Reach.health[i]+3 and s.gold==8)
 assert(Reach.range(u)==Reach.ranges[u.unit]+((i==1 or i==4) and 1 or 0))
 assert(Reach.hit(s,u)==4+(Reach.bonus[u.unit] or 0))
 cmd(s,"Recruit",true)
 summary.islands+=1
end
local s=cmd(fresh(),"Hire")
cmd(s,"Ascend",true)
cmd(s,"Crest:4",true)
cmd(s,"Crest:3",true)
for i=1,5 do
 assert(s.era==i and s.worker=="Lumberjack")
 s=cmd(s,"Act:1:"..s.battle.flag)
 if i==1 then
  local paid=s.gold
  s=cmd(s,"Restart") s.battle.field=nil s.worker="Lumberjack"
  s=cmd(s,"Act:1:"..s.battle.flag)
  assert(s.gold==paid)
 end
 for t=1,8 do
  if t==1 or (t==4 and s.wood<=4) then s=cmd(s,"Gather") end
  if t>=6 then s=cmd(s,"Shield") end
  s=cmd(s,"End")
 end
 assert(s.battle.result=="Victory" and s.crowns==i)
 if i==1 then s=cmd(s,"Crest:3") end
 summary.activeWins+=1
 if i<5 then s=cmd(s,"Restart") s.battle.field=nil s.worker="Lumberjack" end
end
s=cmd(s,"Ascend")
assert(s.ascents==1 and s.crest==3 and s.gold==13 and s.era==1 and s.crowns==0)
summary.ascend="standard kept, +1 starting gold"
local prev=cmd(fresh(),"Hire")
local pending=cmd(prev,"Gather")
pending.lastOrderAt=12
local after=W.caravan(pending,3600*12+12,.5)
assert(after and after.wood==6 and after.battle.hp==14 and after.turn==1 and not W.caravan(after,3600*12+12,.5))
assert(W.campaign(cmd(W.open(nil,false),"Hire"),nil,9).worker=="Lumberjack")
summary.caravan="queued work only, no siege, no duplicate"
local industry=fresh()
industry.tech={Granary=true,Kiln=true,Vault=true}
industry.plots={{kind="Farm",slot=2,rot=0},{kind="Ore",slot=8,rot=0}}
assert(B.neighborOutput(industry)==3)
industry=cmd(industry,"End")
assert(industry.ore==4 and industry.pit==5)
local labor=cmd(cmd(fresh(),"Hire"),"Mason")
labor.tech={Coppice=true,Masonry=true,Riding=true}
assert(cmd(labor,"Gather").tasks.wood.qty==5)
assert(cmd(labor,"Quarry").tasks.stone.qty==4)
assert(cmd(labor,"Distant").tasks.stone.left==2)
local win=cmd(fresh(),"Hire")
win.tech.Charters=true
win=cmd(win,"Act:1:"..win.battle.flag)
local before=win.gold
for i=1,8 do
 if i==1 then win=cmd(win,"Gather") end
 if i>=6 then win=cmd(win,"Shield") end
 win=cmd(win,"End")
end
assert(win.gold==before+9 and win.crowns==1)
for i=1,5 do
 local gameState=fresh()
 gameState.era=i
 local b=gameState.battle
 b.army={}
 gameState.turn=5
 Reach.advance(gameState,function() end)
 assert(b.hp==(i==2 and 9 or 14))
 gameState.turn=6 b.shield=true
 Reach.advance(gameState,function() end)
 assert(b.hp==(i==2 and 4 or 9))
 b.standard=true
 local target=Reach.moves(b,b.keep)[1]
 b.army={{i=target,k=2,hp=8,unit="Harrier",rank=Reach.eras[i][2]}}
 local prevHp=b.hp
 Reach.advance(gameState,function() end)
 assert(prevHp-b.hp==(i>=4 and 6 or 4))
end
summary.effects="Production, travel, first conquest, siege timers and damage"
local names=cmd(fresh(),"Name:3")
assert(names.village=="Vesper")
cmd(names,"Name:99",true)
for i=2,5 do
 local init=fresh() init.gold=50 init.wood=6 init.stone=6
 cmd(init,"Raise:"..i,true)
 init.worker="Lumberjack" init.stonekeeper=true init.smith=true
 init.plots={{kind="Forge",slot=3,rot=0}}
 init.seam=2 init.ore=10
 for level=1,3 do
  assert(B.tier(init,i)==level)
  if i==2 then assert(cmd(init,"End").diamondBin==level)
  elseif i==3 then assert(cmd(init,"Gather").tasks.wood.qty==3+level)
  elseif i==4 then assert(cmd(init,"Smelt").tasks.gold.qty==2*level)
  else assert(cmd(init,"Quarry").tasks.stone.qty==2+level) end
  if level<3 then init=cmd(init,"Raise:"..i) end
 end
 assert(init.gold==36 and init.stone==3 and init.wood==4)
 cmd(init,"Raise:"..i,true)
end
local miner=fresh() miner.gold=77 miner.wood=8 miner.stone=8
miner=cmd(cmd(miner,"Mine2"),"End") assert(miner.mine==2)
miner=cmd(cmd(miner,"Mine3"),"End") assert(miner.mine==3)
local winter=fresh() winter.era=4 winter.stonekeeper=true
assert(cmd(winter,"Quarry").tasks.stone.left==2)
local rain=fresh() rain.era=3 rain.food=5
assert(cmd(rain,"End").food==2)
local fire=fresh() fire.era=2 fire.turn=5
assert(cmd(fire,"End").pit==2)
local sky=fresh() sky.era=5 sky.battle.hp=10
assert(cmd(sky,"Shield").battle.hp==11)
local luck=fresh()
for i=1,3 do
 luck=cmd(cmd(luck,"Search"),"End")
 assert(luck.found==(i==3))
end
assert(luck.book.Mythos and luck.mythos==1)
summary.yards="15 levels, 4 gated trades, escalating costs, caps and outputs"
summary.weather="Frost, rain, embers, aurora"
summary.collection="pity on third search, name validation"
local full=fresh()
full.rail=true full.found=true full.crowns=5
full.book={Store=true,Workshop=true,Forge=true,Skyglass=true}
assert(B.discoveries(full)==16 and B.discoveries(fresh())==0)
local asc=fresh() asc.ascents=5
assert(cmd(asc,"End").pit==6 and W.points(asc)>500000)
summary.cabinet="16 entries, ascent multiplier + leaderboard"
local live=fresh()
assert(not Reach.public(live).battle.victorySeed)
assert(live.battle.army[2].maxHp==5)
local lost=cmd(live,"Search") lost.attempts=2 lost.lastOrderAt=10
local found=W.caravan(lost,3611,.8)
assert(found.found and found.book.Mythos)
local fog=fresh()
local b=fog.battle
local far
for i=1,4096 do if Reach.distance(b,b.keep,i)==5 then far=i break end end
b.army[1].unit="Falconer" b.army[1].wind=true
b.army[1].i=b.keep b.army[2].i=far
assert(W.preview(fog,"Act:1:"..far))
b.army[1].unit="Warrior" b.army[1].wind=nil
cmd(fog,"Act:1:"..far,true)
local done=fresh() done.battle.result="Victory"
assert(Reach.public(done).battle.victorySeed==9)
assert(B.harvest(asc)==6 and B.harvest(asc,2)==9)
assert(B.harvest(fresh())==4)
summary.regressions="Boss HP, offline discovery, victory seed, vision, yield preview"
-- Fort and every field building, including old saves without posts.
for j=1,8 do
 local s=fresh() local b=s.battle
 assert(Reach.available(b,j))
 local id=Reach.site(b,j)
 b.army[2].i=id b.army[3].hp=0
 b.army[1].i=assert(Reach.moves(b,id)[1])
 b.shield=true
 s=cmd(s,"End")
 assert(Reach.available(s.battle,j),"shield must stop raids")
 s=cmd(s,"End")
 local hp,maxHp,state=Reach.status(s.battle,j)
 assert(hp==3 and maxHp==6 and state=="Captured")
 assert(Reach.public(s).battle.posts[tostring(j)]==3)
 cmd(s,"Reclaim:"..j,true)
 local pit=s.pit
 s=cmd(s,"End")
 assert(W.valid(s) and Reach.status(s.battle,j)==0)
 if j==1 then assert(s.pit==pit) end
 if j==3 then s.worker="Lumberjack" cmd(s,"Gather",true) end
 s.battle.army[2].hp=0
 local fixed=cmd(s,"Reclaim:"..j)
 assert(Reach.available(fixed.battle,j))
 cmd(fixed,"Reclaim:"..j,true)
 local moved=cmd(s,"Act:1:"..id)
 assert(Reach.available(moved.battle,j))
end
local ruin=fresh()
ruin.battle.hp=0 ruin.battle.posts={["1"]=-1}
assert(not W.valid(ruin))
local hp,_,state=Reach.status(ruin.battle,0)
assert(hp==0 and state=="Destroyed")
summary.sites=8 summary.reclaim="Move and order" summary.keep="Destroyed"
local ready=fresh()
for _,i in {0,1,2,3,4,5} do assert(not W.offer(ready,i),"False alert on spawn") end
ready.seam=2 ready.diamondBin=2 ready.pit=9 ready.worker="Lumberjack" ready.stonekeeper=true
for j,expected in {[1]=4,[2]=2,[3]=4,[5]=3} do
 local q=assert(W.offer(ready,j))
 assert(q.amount==expected and q.turns==1 and W.offer(Reach.public(ready),j).amount==expected)
 local n=cmd(ready,q.op)
 assert(not W.offer(n,j),"Repeated alert "..q.kind)
 if j==1 or j==2 then assert(not W.offer(n,3-j),"Crew already busy") end
 if j<=5 then
  ready.battle.posts={[tostring(j)]=3}
  assert(not W.offer(ready,j)) cmd(ready,q.op,true)
  ready.battle.posts=nil
 end
end
assert(ready.pit==9 and ready.diamondBin==2 and not next(ready.tasks) and #ready.queues==0)
ready.era=4 assert(W.offer(ready,5).turns==2)
ready.wood=8 ready.stone=8 assert(not W.offer(ready,3) and not W.offer(ready,5))
ready.battle.result="Victory"
for _,i in {1,2,3,5} do assert(not W.offer(ready,i)) end
summary.ready="Gold, wood, stone, diamonds. Queue, stock, siege, frost and end state."
local f=fresh()
local ids=Reach.lots(f.battle)
assert(#ids==20 and ids[13]==f.battle.keep)
local seen={}
for n,id in ids do assert(not seen[id] and Reach.public(f).battle.cells[tostring(id)]) seen[id]=true end
local op="Harvest:"..ids[6]
cmd(f,op,true)
cmd(f,"Build:Hut:6:0",true)
cmd(f,"Harvest:9999",true)
f=cmd(cmd(f,"Study:Hunting"),"End")
assert(W.preview(Reach.public(f),op))
local beforeHunt=f.gold
f=cmd(f,op)
assert(f.food==5 and f.population==6 and f.gold==beforeHunt-2)
cmd(f,op,true)
local poor=table.clone(f) poor.gold=1
cmd(poor,"Harvest:"..ids[10],true)
assert(cmd(f,"Harvest:"..ids[10]).gold==f.gold-2)
cmd(f,"Build:Hut:6:0",true)
f=cmd(f,"TradeFood") cmd(f,"TradeFood",true)
f.battle.army[1].hp=8
f=cmd(f,"Ration:1") assert(f.battle.army[1].hp==11 and f.food==1)
f=cmd(cmd(f,"Study:Forestry"),"End")
for _,i in {7,8,9} do
 local op="Harvest:"..ids[i]
 f=cmd(f,op) cmd(f,op,true)
end
assert(f.stone==5 and f.wood==5 and f.diamonds==1)
f=cmd(cmd(f,"Build:Hut:6:0"),"End")
assert(B.at(f,6).kind=="Hut" and W.valid(f))
summary.foraging="Hunt, growth, gold, trade, healing, forestry, hut, crystal, stone, wood"
return summary
