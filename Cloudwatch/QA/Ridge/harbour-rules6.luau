local rs=game.ReplicatedStorage
local F=require(rs.Fronts)
local G=require(rs.SkyTerrain)
local L=require(rs.League)
local stats={checks=0,actions=0,sizes={},captures=0,upgrades=0}
local function check(x,why) assert(x,why or "Rule regression") stats.checks+=1 end
local function order(m,...)
 local ok,e=F.order(m,m.k,...)
 check(ok,e) stats.actions+=1
end
for i,t in L.tiers do
 check(L.rank(t[2],500)==i)
 if i>1 then check(L.rank(t[2]-1,1)==i-1) end
end
check(L.rank(4000,501)==7)
local p=L.fresh(5)
for i=1,100 do
 local id=tostring(i)
 local loot={gold=20,wood=20,stars=10}
 p=L.settle(p,5,id,true,false,loot)
 p=L.settle(p,5,id,true,false,loot)
 check(p.score==40*i and p.wins==i)
end
check(p.crates==1 and p.gold==2090 and p.stars==1065)
p.peak=8
p=L.refresh(p,6)
check(p.laurels==1 and p.score==3000)
local r=F.rules("Dominion",{Opponents="PvP",Size=84,Army=3,Research="Unlocked",Gold=60})
check(r.ranked and r.Size==60 and r.Army==1 and r.Gold==6 and r.Research=="Standard")
check(F.rules("Dominion",{Size=999})==nil)
for z,n in {48,60,72,84} do
 local m=F.new(F.rules("Sandbox",{Size=n,Ground=F.options[10][z+1],Army=3,Opponents="PvP",Gold=60}),100+z)
 local v=F.view(m,1)
 check(#v.villages==12 and #v.cells==n*n*4)
 local home=v.home
 local opposition=m.sides[2].home
 check(F.cell(v,opposition)==nil and not v.cities[tostring(opposition)])
 check(not F.order(m,2,"End"))
 check(not F.order(m,1,"March",home,opposition))
 check(not F.order(m,1,"Collect",opposition+2*n))
 check(not F.order(m,1,"Upgrade",opposition+2*n))
 local supply=0
 for j,s in m.world.sites do
  if s.town~=home then continue end
  supply+=1
  if F.yards[s.kind][3] then
   order(m,"Collect",j)
   check(not F.order(m,1,"Collect",j))
  end
  if table.find({"Aurum","Bore","Arc","Timber","Facet"},s.kind) then
   m.sides[1].wood=6 m.sides[1].stone=6 m.sides[1].metal=1 m.sides[1].diamonds=1
   order(m,"Upgrade",j) order(m,"Upgrade",j)
   check(s.level==3 and not F.order(m,1,"Upgrade",j))
   stats.upgrades+=2
  end
 end
 check(supply==12)
 local goal=m.world.villages[3]
 -- Put a real troop within striking distance. Only March can claim.
 local id=next(v.options)
 m.units[goal-1]=m.units[tonumber(id)] m.units[tonumber(id)]=nil
 m.sides[1].seen[goal]=true
 order(m,"March",goal-1,goal)
 check(m.cities[goal]==1)
 check(F.view(m,1).sites[tostring(goal+2*n)].owner==1)
 stats.captures+=1
 order(m,"End") order(m,"End")
 order(m,"Collect",goal+2*n)
 stats.sizes[z]=n
end
local defense=F.new(F.rules("Sandbox",{Objective="Defend",Size=48,Turns=20}),111)
for j=1,20 do order(defense,"End") order(defense,"End") end
check(defense.winner==1)
local invasion=F.new(F.rules("Sandbox",{Objective="Defend",Size=48,Turns=100,Bots=2}),131)
while not invasion.winner do
 if invasion.k==1 then order(invasion,"End") else F.bot(invasion) end
end
stats.invader=invasion.winner stats.invasionTurn=invasion.turn
check(invasion.winner>1,"Invaders never reach palace")
local gd=G.generateWorld("ffffffffffffffff")
local other=G.generateWorld("00000000ffffffff")
check(gd.tiles[1401].variant~=other.tiles[1401].variant)
return stats
