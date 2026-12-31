local rs=game.ReplicatedStorage
local F=require(rs.Fronts)
local G=require(rs.SkyTerrain)
local L=require(rs.League)
local stats={checks=0,actions=0,sizes={},captures=0,upgrades=0}
local function check(x,why) assert(x,why or "Rule regression") stats.checks+=1 end
local function order(m,...)
 local ok,e=F.order(m,m.k,...)
 check(ok,tostring(e).." ["..stats.actions.." "..tostring((...)).."]") stats.actions+=1
end
for i,t in L.tiers do
 check(L.rank(t[2],500)==i)
 if i>1 then check(L.rank(t[2]-1,1)==i-1) end
end
check(L.rank(4000,501)==7)
local p=L.fresh(5)
for i=1,100 do
 local id=tostring(i)
 local loot={gold=20,wood=20}
 p=L.settle(p,5,id,true,false,loot)
 p=L.settle(p,5,id,true,false,loot)
 check(p.score==40*i and p.wins==i)
end
check(p.crates==1 and p.gold==2155 and p.wood==2090)
p.peak=8
p=L.refresh(p,6)
check(p.laurels==1 and p.score==3000)
local r=F.rules("Dominion",{Opponents="PvP",Size=15,Army=3,Research="Unlocked",Gold=60})
check(r.ranked and r.Size==15 and r.Army==1 and r.Gold==6 and r.Research=="Standard")
check(F.rules("Dominion",{Size=999})==nil)
for _,old in {48,72,84,16,0,30} do check(not F.rules("Dominion",{Size=old})) end
check(F.rules("Sandbox",{}).Size==15)
local signature={}
for z,n in {15,20,25,60} do
 local duel=F.rules("Dominion",{Opponents="PvP",Size=n})
 check(duel.Size==n and duel.ranked and not signature[F.signature(duel)])
 signature[F.signature(duel)]=true
 local ai=F.new(F.rules("Sandbox",{Size=n,Bots=4,Army=3}),n)
 check(#ai.sides==5 and ai.sides[5].home~=nil)
 local soldiers=0 for _ in ai.units do soldiers+=1 end check(soldiers==15)
 local m=F.new(F.rules("Sandbox",{Size=n,Ground=F.options[10][z+1],Army=3,Opponents="PvP",Gold=60}),100+z)
 local v=F.view(m,1)
 check( #v.villages==({5,6,12,12})[z] and #v.cells==n*n*4)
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
   local key=F.yards[s.kind][3]
   check(s.stock==0 or m.sides[1][key]==F.capacity(key,1))
   check(not F.order(m,1,"Collect",j))
  end
  if table.find({"Aurum","Bore","Arc","Timber","Facet"},s.kind) then
   m.sides[1].wood=6 m.sides[1].stone=6 m.sides[1].tech.Metallurgy=true m.sides[1].diamonds=1
   order(m,"Upgrade",j)
   if not m.sides[1].tech.Masonry then
    check(not F.order(m,1,"Upgrade",j),"Tier 3 without research")
    m.sides[1].tech.Masonry=true
   end
   order(m,"Upgrade",j)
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
 while m.forts[goal].hp>0 do
  order(m,"March",goal-1,goal)
  check(m.cities[goal]==0 and not F.order(m,1,"March",goal-1,goal))
  order(m,"End") order(m,"End")
 end
 order(m,"March",goal-1,goal)
 check(m.cities[goal]==1)
 check(F.view(m,1).sites[tostring(goal+2*n)].owner==1)
 stats.captures+=1
 order(m,"End") order(m,"End")
 check(m.world.sites[goal+2*n].stock==0)
 stats.sizes[z]=n
end
local defense=F.new(F.rules("Sandbox",{Objective="Defend",Size=15,Turns=20}),111)
for j=1,20 do order(defense,"End") order(defense,"End") end
check(defense.winner==1)
local invasion=F.new(F.rules("Sandbox",{Objective="Defend",Size=20,Turns=100,Bots=2}),131)
while not invasion.winner do
 if invasion.k==1 then order(invasion,"End") else F.bot(invasion) end
end
stats.invader=invasion.winner stats.invasionTurn=invasion.turn
check(invasion.winner>1,"Invaders never reach palace")
local gd=G.generateWorld("ffffffffffffffff",{mapSize=60})
local other=G.generateWorld("00000000ffffffff",{mapSize=60})
check(gd.tiles[1401].variant~=other.tiles[1401].variant)
local m=F.new(F.rules("Dominion",{Size=15,Tribe="Sunward",Opponents="AI"}),231)
local human=m.sides[1]
check(human.gold==13 and human.wood==4 and human.stone==4 and human.food==3 and not human.metal and human.diamonds==1)
check(not human.stars and not next(F.view(m,1).pads))
check(not F.order(m,1,"Place",human.home,"Farm"))
check(not F.order(m,1,"Study",nil,"Masonry"))
order(m,"Study",nil,"Tools")
order(m,"Study",nil,"Masonry")
local pad=tonumber((next(F.view(m,1).pads)))
check(pad and not F.order(m,1,"Place",human.home,"Farm"))
order(m,"Place",pad,"Farm")
check(human.gold==0 and human.wood==2 and m.world.sites[pad].kind=="Farm")
check(not F.order(m,1,"Place",pad,"Farm"))
check(not F.order(m,1,"Place",tonumber((next(F.view(m,1).pads))),"Farm"))
order(m,"Assist",nil,"autoResearch")
human.wood=11 human.gold=60
order(m,"End") order(m,"End")
local timber
for _,s in m.world.sites do if s.town==human.home and s.kind=="Timber" then timber=s end end
check(human.food==8 and human.wood==12 and timber.stock==1 and human.gold==60)
check(not F.order(m,1,"Collect",human.home+2*m.r.Size))
order(m,"Upgrade",human.home+2*m.r.Size)
check(human.wood==11 and timber.stock==0 and human.gold==60)
local practice=F.new(F.rules("Dominion",{Size=25,Tribe="Sunward",Opponents="AI"}),233,true)
check(practice.sides[1].gold==8 and practice.sides[1].lesson)
order(practice,"Auto")
check(practice.sides[1].gold==13 and not F.order(practice,1,"Auto"))
local old=L.fresh(1) old.stars=6
check(L.refresh(L.refresh(old,1),1).gold==6)
local W=require(rs.VillageWorld)
local save=W.campaign(nil,nil,9) save.stars=8
local converted=W.open(save,true,9)
check(not converted.stars and W.open(converted,true,9).gold==save.gold+8 and save.stars==8)
local oldInventory=W.campaign(nil,nil,9)
oldInventory.metal=8 oldInventory.tasks.metal={left=1,qty=2}
local saved=W.open(oldInventory,true,9)
check(saved.gold==oldInventory.gold+10 and not saved.metal and not saved.tasks.metal)
check(W.open(saved,true,9).gold==saved.gold)
for z,size in {15,20,25,60} do
 local gameState=F.new(F.rules("Sandbox",{Size=size,Gold=24,Opponents="PvP",Fog="Clear"}),412+z)
 local p=gameState.sides[1] local f=F.view(gameState,1)
 check(p.autoCollect and p.autoResearch and #F.studies==30)
 local base,store,mine
 for id,site in gameState.world.sites do
  if site.town~=p.home then continue end
  if site.kind=="Barracks" then base=id elseif site.kind=="Granary" then store=id elseif site.kind=="Aurum" then mine=id end
 end
 check(base and store and mine and not F.order(gameState,1,"Upgrade",base))
 for i,kind in F.roster do
  if i>2 then check(not F.order(gameState,1,"Recruit",base,kind)) end
 end
 order(gameState,"Assist",nil,"autoCollect")
 order(gameState,"End") order(gameState,"End")
 check(gameState.world.sites[mine].stock>0 and p.tech.Tools)
 order(gameState,"Assist",nil,"autoCollect")
 check(gameState.world.sites[mine].stock==0)
 order(gameState,"Upgrade",store)
 check(p.extra==1 and F.capacity("wood",1,p.extra)==24)
 order(gameState,"Study",nil,"Drill")
 order(gameState,"Upgrade",base)
 check(not F.order(gameState,1,"Recruit",base,"Seraph"))
 order(gameState,"Study",nil,"Engineering")
 p.gold=30 p.wood=12 p.stone=12 p.diamonds=4
 order(gameState,"Upgrade",base)
 for _,kind in F.roster do
  p.gold=60
  order(gameState,"Recruit",base,kind)
  local at=p.spawn local u=gameState.units[at]
  local moves=F.view(gameState,1).options[tostring(at)]
  check(u.kind==kind and u.fresh and not u.spent)
  local target
  for tile,op in moves do if op=="Move" and F.distance(gameState,at,tonumber(tile))==1 and not gameState.world.sites[tonumber(tile)] then target=tonumber(tile) break end end
  check(target)
  order(gameState,"March",at,target)
  local dummy={kind="Aurum",town=gameState.sides[2].home,level=1,hp=1,stock=1}
  gameState.world.sites[at]=dummy
  order(gameState,"March",target,at)
  check(dummy.hp==0 and u.spent and not F.order(gameState,1,"March",target,at))
  check(#gameState.sides[2].events>0)
  gameState.units[target]=nil gameState.world.sites[at]=nil
 end
end
return stats
