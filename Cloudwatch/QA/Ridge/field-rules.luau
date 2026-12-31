local rs=game.ReplicatedStorage
local A=require(rs.FieldArmy)
local W=require(rs.VillageWorld)
local T=require(rs.Reach)
local function fixture()
 local s=W.campaign(nil,nil,9)
 s.week=9 s.era=3 s.crowns=2 s.store=true s.gold=160 s.wood=20 s.stone=20 s.metal=12
 s.tech.Drill=true s.tech.Riding=true s.tech.Air=true s.tech.Power=true s.tech.Engineering=true s.tech.Mail=true s.tech.Metallurgy=true
 s.auto=true s.rail=true
 T.setup(s,9)
 local z,e=W.order(s,{id="Fixture",op="CharterIris",rev=s.revision},.45)
 assert(z,e) assert(W.valid(z)) return z
end
local result={combat=0,checks=0}
local function check(x,why)
 assert(x,why) result.checks+=1
end
local function order(s,op,fail,roll)
 local q={id="F"..s.revision,rev=s.revision,op=op}
 local nextState,r=W.order(s,q,roll or .34)
 if fail then check(not nextState,"expected rejection "..op) return s end
 check(nextState,op.." / "..tostring(r))
 check(W.valid(nextState),"bad state after "..op)
 local replay,receipt,dup=W.order(nextState,q,.99)
 check(dup and replay==nextState and receipt.msg==r.msg,"retry "..op)
 return nextState
end
local function series(s,ops)
 for _,op in ops do s=order(s,op) end return s
end
for _,case in {
 {"Warrior",10,"Warrior",10,1,5,5,5,5},
 {"Warrior",10,"Warrior",10,1.5,4,5,5,6},
 {"Warrior",10,"Warrior",10,4,2,7,3,8},
 {"Warrior",5,"Warrior",10,1,3,6,0,7},
 {"Swordsman",15,"Defender",15,1.5,5,8,7,10},
 {"Warrior",1,"Warrior",10,4,0,9,0,10}
} do
 local out,back,hp,target=A.exchange({role=case[1],hp=case[2]},{role=case[3],hp=case[4]},case[5],true)
 check(out==case[6] and back==case[7] and hp==case[8] and target==case[9],"exchange "..(result.combat+1))
 result.combat+=1
end
local s=series(fixture(),{"Muster","Post"})
local function soldier(c,name,state,hp)
 local id=c.nextId c.nextId+=1
 local u={id=id,state=state,hp=hp or 10,ready=true,move=0,x=id%6+6,y=math.floor(id/6),xp=2,role=name}
 c.men[tostring(u.id)]=u return u
end
local function fill()
 local c=A.new() c.post=1
 for i=1,20 do soldier(c,"Warrior","active") end
 return c
end
for _,n in {0,3,8} do
 local c=fill()
 for i=13,20 do
  local u=c.men[tostring(i)] u.hp=0
  A.fall(c,u,12,i<18 and .59 or .60)
  local k=u.state A.fall(c,u,12,.1) check(k==u.state,"reroll")
 end
 check(A.spaces(c)==12,"fit count")
 for i=1,n do soldier(c,"Warrior","active") end
 c.ward=2 A.care(c,12) check(A.beds(c)==5,"beds")
 A.care(c,13) check(A.beds(c)==5,"short care")
 A.care(c,14)
 local fit,ready,lost=0,0,0
 for _,u in A.list(c) do
  if u.state=="active" then fit+=1 elseif u.state=="reserve" then ready+=1 check(u.xp==2,"XP") elseif u.state=="lost" then lost+=1 end
 end
 check(fit==12+n and ready==5 and lost==3 and fit+ready+lost==20+n,"conservation")
 result["replacements"..n]={active=fit,recovered=ready,lost=lost}
end
local function critical(due)
 local a=fixture() a.corps=A.new() local c=a.corps
 c.post=1 c.ward=1 c.broken=true a.wood=0 a.route.open=false
 a.turn=12 a.battle.offset=11
 local v=soldier(c,"Warrior","care",0) v.due=due
 local u=soldier(c,"Rider","active",0) A.fall(c,u,12,.1)
 return a
end
for _,path in {"Repair","Expiry","Discharge"} do
 local a=critical(path=="Discharge" and 14 or 15)
 a=series(a,{"SalvageBay","End"})
 check(a.wood==2 and a.turn==13 and a.corps.men["2"].deadline==14,"clock")
 a=W.open(a,true) check(a.corps.men["2"].deadline==14,"reload")
 if path=="Repair" then a=order(a,"MendWard") order(a,"MendWard",true) end
 a=order(a,"End")
 local u=a.corps.men["2"]
 check(u.state==(path=="Expiry" and "lost" or "care"),"turn 14 "..path.." got "..u.state)
 if path=="Expiry" then check(u.lostAt==14 and u.fell==12,"correct service dates") end
 result[path]=u.state
end
local c=fill() c.men["20"].state="reserve" c.men["20"].role="Rider"
local stand=fixture() stand.corps=c
order(stand,"Recall:20",true)
stand=series(stand,{"Disband:1","Recall:20"})
order(stand,"Book:Warrior",true)
local n,b,m=A.spaces(stand.corps) check(n==18 and b==2 and m==20,"return booking")
local a=series(s,{"Book:Rider","WithdrawOrder:1"})
check(a.gold==s.gold and A.spaces(a.corps)==0,"refund")
a=series(a,{"Book:Rider","Book:Defender","End","Deploy:2:1"})
order(a,"Deploy:3:1",true) order(a,"MarchUnit:2:West:Solo",true)
a=series(a,{"Deploy:3:2","End","SelectBand:2","SelectBand:3","MarchUnit:2:West:Band"})
check(a.corps.men["2"].x==0 and a.corps.men["3"].x==1,"formation")
order(a,"MarchUnit:2:West:Band",true)
a=order(a,"MarchUnit:2:West:Solo")
check(a.corps.men["2"].x==-1 and a.corps.men["3"].x==1,"split")
local ship=series(s,{"Book:Rider","End","Deploy:1:1","End","MarchUnit:1:West:Solo","MarchUnit:1:West:Solo"})
ship=series(ship,{"End","Sail","MarchUnit:1:West:Solo","End"})
local scout=ship.route.region.scout
check(scout.voyage and scout.voyage.waiting:find("Rider") and scout.voyage.due==ship.turn+1,"occupied dock")
ship=series(ship,{"MarchUnit:1:East:Solo","End"})
scout=ship.route.region.scout
check(not scout.voyage and scout.x==-2 and scout.moves==0,"land after rider clears")
local air=order(s,"Airstrip") air.metal=2 air=series(air,{"Tower","Enlarge"})
air.metal=12
air=series(air,{"Book:Jet","Book:Interceptor","End","Deploy:1:1","Deploy:2:2","End","Skirmish","AimRail"})
air.auto=false order(air,"Sortie:1",true)
air=order(air,"End") check(air.corps.charge and air.corps.charge.due==air.turn+2,"suspend")
air.auto=true air=order(air,"Sortie:1")
local shot=series(s,{"Book:Rifle","End","Deploy:1:1","End","Skirmish"})
shot.corps.foe.x=3 shot.corps.foe.y=-1 shot.corps.men["1"].x=3 shot.corps.men["1"].y=-2
local gun=shot.corps.men["1"]
shot.corps.foe.y=0
local _,why=A.forecast(shot,gun) check(why and why:find("Grove"),"blocked rifle")
gun.x=1 gun.y=0 gun.moved=true
order(shot,"Fight:1",true)
gun.moved=nil
local pred=A.forecast(shot,gun) check(pred and pred.back==0,"return fire")
local copy=order(shot,"Fight:1")
check(shot.corps.foe.hp==10 and copy.corps.foe.hp==pred.target,"forecast mutation")
local med=order(s,"Medicine") local patient=soldier(med.corps,"Rider","active",0)
A.fall(med.corps,patient,1,.69) A.care(med.corps,1)
check(patient.state=="care" and patient.due==2,"medicine")
return result
