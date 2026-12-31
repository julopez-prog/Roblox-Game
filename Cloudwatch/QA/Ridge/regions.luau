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
local M=require(rs.Marchlands)
local function fixture()
local s=W.campaign(nil,nil,9)
s.progress={cart=true}
s.store=true s.hall=3 s.wood=4 s.gold=12 s.stone=2 s.ore=8 s.diamonds=3 s.mythos=2
s.plots={{kind="Store",slot=16,rot=0},{kind="Workshop",slot=8,rot=0},{kind="Forge",slot=17,rot=0},{kind="Mill",slot=12,rot=0}}
for _,k in {"Tools","Trade","Banking","Dispatch","Power","Metallurgy","Mechanization","Automatic","Forestry","Mining"} do s.tech[k]=true end
local T=require(rs.Reach)
local function doIt(op)
 local n,e=W.order(s,{id="fixture"..s.revision,op=op,rev=s.revision},.55)
 assert(n,op.." "..tostring(e)) s=n
end
s.gold=90
for _,j in {3,5} do
 local t=T.lots(s.battle)[T.jobs[j][4]]
 local ok=false
 for _,pad in T.pads(s,j,t) do
  local before=s
  local op="Place:"..j..":"..pad..":"..t
  if W.preview(s,op) then
   doIt(op)
   if W.preview(s,"HireJob:"..j) then doIt("HireJob:"..j) ok=true break end
   s=before
  end
 end
 assert(ok,"No pad for "..j)
end
s.gold=12 s.stone=2 s.wood=4
doIt("CharterIris")
assert(W.valid(s))

 return s
end
local s=fixture()
local function clone(t) if type(t)~="table" then return t end local r={} for k,v in t do r[k]=clone(v) end return r end
local function equal(a,b)
 if type(a)~="table" then return a==b end
 if type(b)~="table" then return false end
 for k,v in a do if not equal(v,b[k]) then return false end end
 for k in b do if a[k]==nil then return false end end
 return true
end
local function run(st,ops)
 for _,op in ops do
  local a,b=W.preview(W.public(st),op)
  assert(a,op.." preview "..tostring(b))
  st=order(st,op)
 end
 return st
end
local bank=run(s,{"Deposit:gold:Eight","ImproveIris"})
assert(bank.gold==4 and bank.route.region.bank.gold==1 and bank.route.region.iris.gold==0)
for _,key in {"diamonds","mythos"} do
 local x=run(s,{"Deposit:"..key..":Home","Withdraw:"..key..":Iris"})
 assert(x.route.region.iris[key]==1 and x[key]==s[key]-1)
end
for _,op in {"Deposit:wood:Home","Withdraw:gold:Home","Deposit:gold:bad","MoveScout:Hack","Machine:diamonds","ReturnShip","UsePort","RestoreGate","Volley","MoveScout:South:1"} do order(s,op,true) end
local plain=clone(s) plain.tech={}
for _,op in {"Deposit:gold:Home","Standing","Reserve","Machine:stone","SwitchGrid"} do order(plain,op,true) end
local supply=run(s,{"SendTimber","ToggleGate","End"})
assert(supply.wood==4 and supply.route.cart.qty==6)
local repaired=run(supply,{"ToggleGate","RestoreGate"})
assert(repaired.wood==0 and repaired.route.region.consumed==10)
order(repaired,"RestoreGate",true)
local port=run(supply,{"UsePort","TogglePort","End","End"})
assert(port.wood==4 and port.route.cart.port)
assert(order(port,"TogglePort").wood==10)
local partial=run(s,{"Reserve","SendTimber"})
assert(partial.route.cart.qty==2)
local standing=run(s,{"Standing","End"})
assert(standing.route.cart.qty==6)
standing=run(standing,{"CloseRoad","End","End"})
assert(standing.route.cart.id==1 and standing.wood==4)
local lines=run(s,{"SwitchGrid","Machine:wood","Machine:stone","Machine:metal","End"})
assert(lines.wood==7 and lines.stone==4 and lines.ore==6 and lines.metal==2)
lines.wood=24 lines.metal=11
local stop=run(lines,{"SwitchGrid","End"})
assert(stop.ore==6 and stop.stone==4 and stop.route.region.halt:find("Power off") and stop.battle.field.crew["3"])
local full=order(lines,"End")
assert(full.ore==6 and full.wood==24 and full.metal==11 and full.route.region.halt:find("Free"))
local food=run(s,{"CrewIris:Farm","FeedIris","End"})
assert(food.route.region.iris.food==4 and food.route.region.iris.pop==3)
local sea=run(s,{"SendStone","End","End","End"})
assert(sea.stone==4 and not sea.route.cart)
local sail=clone(s)
sail.route.region.scout.hp=4 sail.route.region.scout.attack=false
local trip=run(sail,{"Sail","TogglePort","End"})
order(trip,"MoveScout:North",true)
local returned=run(trip,{"ReturnShip","End"})
assert(returned.route.region.scout.x==2 and not returned.route.region.scout.voyage)
trip=run(trip,{"TogglePort","End"})
local p=trip.route.region.scout
assert(p.id=="Dawn" and p.hp==4 and p.moves==0 and p.x==-2 and not p.attack)
local foot=run(s,{"MoveScout:West","MoveScout:West"})
assert(foot.route.region.scout.moves==0)
order(foot,"MoveScout:West",true)
local ruins=run(s,{"MoveScout:North","End","MoveScout:North"})
assert(ruins.gold==15)
local revisit=run(ruins,{"End","MoveScout:South","End","MoveScout:North"})
assert(revisit.gold==15)
local both=clone(s)
both.route.region.patrol={x=-8,y=-6}
local public=W.public(both)
assert(not public.route.region.seed and not public.route.region.seen and equal(public,W.public(s)))
local mem=W.public(ruins).route.region.map["4,2"]
assert(mem and mem[3]>0)
local old=clone(s) old.route.region=nil
assert(W.open(old,true).route.region.version==1 and not old.route.region)
local prior=clone(s)
prior.gemBin=2 prior.diamondBin=nil
prior.queues={{kind="Gems",left=1,cost={},slot=0,rot=0}}
prior.receipts={{id="prior",op="Train:1:Gems",rev=1,msg="1 gem"}}
local migrated=W.open(prior,true)
assert(migrated.diamondBin==2 and migrated.diamonds==prior.diamonds and migrated.queues[1].kind=="Diamonds")
assert(migrated.receipts[1].op=="Train:1:Diamonds" and migrated.receipts[1].msg=="1 diamond")
assert(prior.gemBin==2 and not prior.diamondBin and W.open(migrated,true).diamondBin==2)
report.migration=true
report.balance=bank.route.region.bank.gold report.wood=lines.wood report.scout=p.hp report.revisit=revisit.gold
return report
