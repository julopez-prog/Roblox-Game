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
local s=fresh()
s=order(s,"CharterIris",true)
s.store=true s.wood=4 s.stone=2
s=order(s,"CharterIris")
s=order(s,"CharterIris",true)
s=order(s,"SendTimber")
assert(s.route.stock==6 and s.route.cart.qty==6)
s=order(s,"SendTimber",true)
s=order(s,"CloseRoad")
s=order(s,"End")
local http=game:GetService("HttpService")
s=http:JSONDecode(http:JSONEncode(s))
assert(W.valid(s) and s.wood==4 and s.route.cart.id==1)
local v=order(s,"UsePort")
v=order(v,"UsePort",true)
v=order(v,"End")
assert(v.wood==4)
v=order(v,"End")
assert(v.wood==10 and not v.route.cart)
local a=order(s,"MendRoad")
assert(a.wood==10 and a.stone==0 and a.route.cart==nil)
order(a,"MendRoad",true)
order(a,"UnloadCart",true)
s.stone=0
order(s,"MendRoad",true)
s.stone=2 s.wood=23
s=order(s,"MendRoad")
assert(s.route.cart and s.wood==23)
order(s,"UnloadCart",true)
s.wood=18 s=order(s,"UnloadCart")
assert(s.wood==24 and not s.route.cart)
order(s,"SendTimber",true)
s.wood=22 s.route.stock=12
s=order(s,"SendTimber")
assert(s.route.cart.qty==2)
return {checks=report.checks,port=v.wood,bridge=a.wood,partial=s.route.cart.qty}
