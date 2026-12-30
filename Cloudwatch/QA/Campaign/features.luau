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
local function fresh() return W.campaign(nil,nil,9) end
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
 Reach.setup(s,9)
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
  s=cmd(s,"Restart")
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
 if i<5 then s=cmd(s,"Restart") end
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
return summary
