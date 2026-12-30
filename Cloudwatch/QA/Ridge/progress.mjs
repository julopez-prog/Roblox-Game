import {LuauState} from 'luau-web'
import {readFileSync as read, writeFileSync as write} from 'node:fs'
import {resolve,dirname} from 'node:path'
import {fileURLToPath} from 'node:url'
const dir=dirname(fileURLToPath(import.meta.url))
const abs=resolve(dir,'../..')
const vm=await LuauState.createAsync()
const load=f=>read(resolve(abs,f+'.luau'),'utf8').replaceAll('\r','').replace(/^local \w+=require\(script\.Parent\..*$/gm,'')
const wrap=(name,body)=>'local '+name+'=(function()\n'+body+'\nend)()\n'
const source=wrap("B",load("E2/VillageBook"))+wrap("Old",load("E1/Settlement"))+wrap("G",load("E2/Watershed"))+wrap("Reach",load("E2/Reach"))+wrap("W",load("E2/VillageWorld"))
const run=async s=>(await vm.loadstring(source+s,'Offline',true)())[0]
try {
console.log(await run(`
local function order(s,op)
 local q={id="c"..s.revision,rev=s.revision,op=op}
 local n,r=W.order(s,q,.517)
 assert(n,op.." "..tostring(r))
 local _,_,repeatOrder=W.order(n,q,.22)
 assert(repeatOrder)
 return n
end
local home=order(W.open(nil,false),"Hire")
local old=W.open(nil,true,9)
local m=W.campaign(home,old,4)
assert(m.gold==8 and m.worker=="Lumberjack" and not home.mini and old.gold==12)
assert(m.battle.field.crew["3"] and m.tech.Forestry) m.tasks.wood={left=1,qty=4} m.lastOrderAt=10
assert(not W.caravan(m,3609,.9))
local a=W.caravan(m,3610,.9)
assert(a.wood==6 and a.turn==m.turn and a.battle.hp==14 and not W.caravan(a,3610,.9))
assert(W.campaign(nil,old,33).battle.seed==9)
for seed=1,10 do
 local s=W.campaign(nil,nil,seed)
 s=order(s,"Study:Forestry")
 for era=1,5 do
  assert(s.era==era and Reach.round(s)==1 and s.worker=="")
  s=order(s,"Act:1:"..s.battle.flag)
  for turn=1,8 do
   if turn==2 then
    local id=Reach.lots(s.battle)[7]
    s=order(s,"Place:3:"..Reach.pads(s,3,id)[1]..":"..id)
    s=order(s,"HireJob:3")
    if s.battle.field.crew["3"].i~=id then s=order(s,"Walk:3:"..id) end
    s=order(s,"Harvest:"..id)
   end
   if turn==4 and s.wood<=4 then s=order(s,"Harvest:"..s.battle.field.crew["3"].i) end
   if turn>=6 then s=order(s,"Shield") end
   s=order(s,"End")
  end
  assert(s.battle.result=="Victory" and s.crowns==era)
  s=order(s,"Restart")
 end
end
return "10 campaigns, 50 islands, duplicate orders, Home priority, Reach migration and one-hour caravan passed"
`))
} finally {vm.destroy()}
