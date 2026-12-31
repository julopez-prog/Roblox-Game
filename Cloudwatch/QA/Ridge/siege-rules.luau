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
local result={events=0,checks=0}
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
local S=require(rs.Siege)
local function squad()
 local a=fixture()
 a.corps=A.new()
 local c=a.corps c.post=1 c.ward=1
 for i,pos in {{1,0},{1,1},{2,1},{2,-1},{3,0}} do
  c.men[tostring(i)]={id=i,role="Warrior",hp=10,move=1,ready=true,state="active",xp=1,x=pos[1],y=pos[2]}
  c.nextId+=1
 end
 return a
end
local function cut()
 local a=fixture() a.siege=S.new()
 a.store=false a.wood=0 a.gold=0 a.stone=0 a.metal=0 a.auto=false a.rail=false
 a.route.open=false a.route.region.port=false
 a.siege.hp=0 a.siege.rubble=true a.siege.trail=false
 a.siege.outcome="Gate breached"
 return a
end
local function run(set,ops) return series(set,ops) end
local rows={{id=1,hp=1,dist=1,cover=true,seen=true},{id=2,hp=8,dist=2,seen=true},{id=3,hp=5,dist=2,seen=true},{id=4,hp=1,dist=3,seen=true}}
check(S.target(rows,2).id==3,"target C")
rows[3].hp=0 check(S.target(rows,2).id==2,"retarget B")
rows[3].hp=8 check(S.target(rows,2).id==2,"stable ID")
rows[2].seen=false rows[3].seen=false check(not S.target(rows,2),"hidden")
local quiet=fixture() quiet.siege=S.new() quiet.siege.pair=true quiet.siege.raiders=rows
S.fire(quiet,quiet.siege) check(quiet.siege.ready[1]==0,"retain charge")
local g=run(squad(),{"Assault:Ram","HoldGate","GuardBay:1"})
local a,b=S.garrison(g) check(#a==4 and #b==1,"one override")
g=order(g,"Rejoin:1") a,b=S.garrison(g) check(#a==5 and #b==0,"cancel")
g=run(g,{"GuardBay:1","End"}) check(g.siege.hp==3 and g.corps.men["1"].xp==1 and g.corps.men["2"].xp==2,"guard did not strike")
g=run(g,{"GuardBay:1","End"}) check(g.siege.hp==0 and not g.route.open and g.siege.rubble,"breach")
g=run(g,{"GuardBay:1","End"}) check(not g.corps.broken and g.corps.men["1"].hp==5 and not g.siege.live,"guard hit")
local snap=game:GetService("HttpService"):JSONEncode(g.siege)
for i=1,8 do
 local home=S.replay(g.siege,false) local rival=S.replay(g.siege,true)
 check(#rival<#home,"filter")
 for _,v in rival do check(not v.text:find("hold") and not v.text:find("repair") and not v.text:find("wood"),"private") end
end
check(game:GetService("HttpService"):JSONEncode(g.siege)==snap,"replay spent")
result.events=#g.siege.history
local stone=run(fixture(),{"StoneWall","Assault:Ram","End","End"})
check(stone.siege.hp==4,"stone timing") stone=order(stone,"End") check(stone.siege.hp==0,"stone breach")
local h=run(fixture(),{"Assault:Ram","Screen:Gate"})
local w=h.wood local h2=order(h,"End")
check(h2.wood==w-2 and h2.siege.hp==8 and h2.siege.shield=="None","shield once")
h.wood=0 order(h,"End",true) h=run(h,{"Screen:None","End"}) check(h.siege.hp==3,"decline")
local function battle(raid,prism)
 local f=order(fixture(),"Battery") if prism then f=order(f,"Fuse") end
 f=run(f,{"Assault:"..raid,"End","End"})
 return f
end
for _,kind in {"Ram","Patrol"} do
 local p=battle(kind,true) local twins=battle(kind,false)
 result[kind]={prism=p.siege.hp,twin=twins.siege.hp}
 if kind=="Ram" then
  check(p.siege.raiders[1].hp==18 and twins.siege.raiders[1].hp==16,"10 vs 12")
 end
end
local dark=run(fixture(),{"Battery","Fuse","Assault:Ram"})
dark.auto=false dark=order(dark,"End") check(dark.siege.raiders[1].hp==28,"power cut")
local f=run(fixture(),{"Arm:Cable","Arm:Vane","Arm:Bell","Arm:Net","Assault:Patrol","End","End","End"})
f=run(f,{"Assault:Wing","End","End","End"})
for _,k in S.pads do check(f.siege.spent[k]==1 and not f.siege.pads[k],"single "..k) end
local q=run(fixture(),{"Assault:Ram"})
check(q.siege.secret=="North" and W.public(q).siege.secret==nil and q.siege.secret=="North","secret leak")
order(q,"Disable:North",true)
local dis=run(q,{"SearchLane:North","Disable:North"})
check(dis.siege.lanes.North=="Spent" and dis.route.region.scout.moves==0,"disarm")
local sn=order(q,"EnterLane:North")
check(sn.siege.lanes.North=="Spent" and sn.route.region.scout.moves==0,"snared")
local no=run(cut(),{"Works:Scree","End","Works:Trail","End"})
check(no.siege.trail and not no.route.open and no.stone==0,"empty supplies")
order(no,"Works:Scree",true)
no=run(no,{"Works:Rubble","End"})
order(no,"Works:Rubble",true)
check(no.wood==2 and no.diamonds==0 and no.mythos==0,"salvage only")
no=run(no,{"Works:Coppice","End","End"}) check(no.wood==4,"renewable timber")
local poor=cut() poor.wood=4 poor.corps=A.new() poor.corps.ward=1 poor.corps.broken=true
poor=run(poor,{"Works:Bay","End"}) check(not poor.corps.broken and poor.wood==2,"side route")
poor.wood+=6 local _,why=W.preview(poor,"Works:Gate") check(why and why:find("2 more wood"),"shortage")
poor.battle.result="Victory" poor=order(poor,"Restart")
check(not poor.corps.broken and poor.siege.hp==0 and poor.wood==8,"carry damage")
poor=run(poor,{"Works:Rubble","End","Works:Gate","End"})
check(poor.wood==0 and (poor.cargo.wood or 0)==0 and poor.siege.hp==8 and not poor.route.open,"manual rebuild")
check(poor.siege.outcome=="Gate rebuilt" and poor.siege.receipt=="Gate rebuilt · 8 HP" and poor.siege.completed==poor.turn,"stale repair text")
return result
