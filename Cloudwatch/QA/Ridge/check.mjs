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
const baseline=`
local function act(s,op)
 local q={id="case"..s.revision,rev=s.revision,op=op}
 local a,r=W.order(s,q,.9)
 assert(a,tostring(r))
 return a,q
end
local s=W.open(nil,true)
assert(s.gold==12 and s.wood==2 and s.battle.hp==14 and s.battle.army[1].hp==12)
assert(not W.preview(s,"Gather"))
s=act(s,"Hire")
s=act(s,"Act:1:18")
assert(s.gold==12 and s.battle.standard and s.battle.army[1].used)
assert(not W.preview(s,"Act:1:25"))
local base=s
local q
s,q=act(s,"Gather")
assert(s.wood==2 and s.tasks.wood.qty==4 and s.tasks.wood.left==1)
assert(not W.preview(s,"Cancel:1"))
local a,_,dup=W.order(s,q,.1)
assert(dup and a==s)
local e,last=act(s,"End")
assert(e.wood==6 and not e.tasks.wood and e.gold==12 and e.pit==4 and e.turn==2 and not e.battle.army[1].used)
a,_,dup=W.order(e,last,.9)
assert(dup and a.wood==6 and a.turn==2)
assert(not W.order(e,{id="stale",rev=last.rev,op="End"},.9))
assert(not W.order(e,{id=last.id,rev=last.rev,op="Hire"},.9))
local shield=act(base,"Shield")
assert(shield.wood==0)
shield=act(shield,"Gather")
shield=act(shield,"End")
assert(shield.wood==4 and not shield.battle.shield)
local other=act(base,"Recruit")
assert(other.gold==8 and not other.battle.army[4].used)
local no=act(W.open(nil,true),"Salvage")
no=act(no,"End")
assert(no.wood==4)
local fresh=act(W.open(nil,true),"Hire")
fresh=act(fresh,"Gather")
fresh=act(fresh,"End")
assert(fresh.gold==8 and fresh.wood==6)
return "fresh 8g 6w, beacon 12g 6w, shield 12g 4w, salvage 4w, duplicates and stale inputs checked"
`

const exercise=`
local function eq(a,b)
 if type(a)~="table" then return a==b end
 if type(b)~="table" then return false end
 for k,x in a do if not eq(x,b[k]) then return false end end
 for k in b do if a[k]==nil then return false end end
 return true
end
local function act(s,op)
 local a,r=W.order(s,{rev=s.revision,id="t"..s.revision,op=op},.32)
 assert(a,tostring(r))
 return a
end
local function check(seed)
 local m=G.get(seed)
 assert(eq(m,G.make(seed)) and G.validate(m))
 local s=W.campaign(nil,nil,seed)
 local b=s.battle
 assert(#Reach.moves(b,m.start)>=2)
 local saved=b.army[2].i
 local view=Reach.public(s)
 local occupied={}
 for _,j in {0,1,4,6} do
  local id=Reach.site(b,j)
  assert(id and not occupied[id] and m.a[id]==0 and not m.water[id] and Reach.address(b,id)==j)
  assert(view.battle.cells[tostring(id)][4]==0)
  occupied[id]=true
 end
 local plots=Reach.lots(b)
 assert(#plots==20 and plots[13]==b.keep)
 for n,id in plots do
  assert((n==13 or not occupied[id]) and m.a[id]==0 and not m.water[id])
  assert(view.battle.cells[tostring(id)][4]==0 and Reach.land(s,id)==Reach.land(view,id))
  occupied[id]=true
 end
 assert(Reach.land(s,plots[6])=="Herd" and Reach.land(s,plots[7])=="Timber")
 assert(Reach.land(s,plots[8])=="Crystal" and Reach.land(s,plots[9])=="Rock")
 b.army[2].i=m.stores[2][1]
 assert(eq(view,Reach.public(s)) and not view.seed and not view.battle.seed and not Reach.danger(view))
 b.army[2].i=saved
 for _,i in m.bridges do
  local c=W.campaign(nil,nil,seed) local a=c.battle
  local bank=i+(m.rot%2==0 and 64 or 1)*((m.rot==0 or m.rot==3) and 1 or -1)
  a.army[1].i=bank
  assert(table.find(Reach.moves(a,bank),i))
  assert(Reach.shut(a,i) and not table.find(Reach.moves(a,bank),i))
  assert(not W.preview(c,"Act:1:"..i))
  a.closed={} a.army[1].i=i
  assert(not Reach.shut(a,i) and not a.closed[tostring(i)])
  c=act(c,"Act:1:"..bank)
  assert(c.battle.closed[tostring(i)])
 end
 local passive=s
 for i=1,8 do if passive.battle.result=="" then passive=act(passive,"End") end end
 local contact=0
 for _,close in {-1,table.unpack(m.bridges)} do
  local a=W.campaign(nil,nil,seed)
  if close>0 then Reach.shut(a.battle,close) end
  a=act(a,"Study:Forestry")
  a=act(a,"Act:1:"..m.flag)
  for t=1,8 do
   if t==2 then
    local id=plots[7]
    a=act(a,"Place:3:"..Reach.pads(a,3,id)[1]..":"..id)
    a=act(a,"HireJob:3")
    if a.battle.field.crew["3"].i~=id then a=act(a,"Walk:3:"..id) end
    assert(W.offer(Reach.public(a),3).amount==4)
    a=act(a,"Harvest:"..id)
    assert(a.wood==6 and a.gold==10)
    a=act(a,"Collect")
    assert(a.gold==14 and a.pit==0 and #a.queues==0 and a.turn==2 and a.progress.cart)
   end
   if t==3 then a=act(a,"Study:Drill") end
   if t>=6 then a=act(a,"Shield") end
   a=act(a,"End")
   if contact==0 and Reach.danger(Reach.public(a)) then contact=t end
   if t==1 then assert(a.wood==2 and a.gold==14 and a.pit==4 and a.battle.hp==14 and a.battle.army[1].hp==12) end
  end
  assert(a.battle.result=="Victory" and a.battle.hp>0 and a.turn==9)
 end
 assert(contact>0)
 return table.concat({seed,m.theme,m.rot,m.signature,m.attempt,m.repairs,m.fallback and 1 or 0,m.paths[1],m.paths[2],contact,passive.battle.result},",")
end
local rows={}
for seed=lo,hi do
 local ok,res=pcall(check,seed)
 assert(ok,"seed "..seed.." "..tostring(res))
 table.insert(rows,res)
end
return table.concat(rows,"\\n")
`
try{
 const legacy=await run(baseline)
 const retry=await run(`
 for seed=1,100 do
  local s=W.campaign(nil,nil,seed)
  local function order(op)
   local q={op=op,rev=s.revision,id="repeat"..s.revision}
   local a,r=W.order(s,q,.92)
   assert(a,tostring(r))
   local b,r2,again=W.order(a,q,.06)
   assert(b==a and again and r2.msg==r.msg)
   q.op="Search"
   assert(not W.order(b,q,.06))
   s=a
  end
  assert(not W.preview(s,"Hire") and not W.preview(s,"Gather"))
  order("Study:Forestry") order("End")
  local id=Reach.lots(s.battle)[7]
  order("Place:3:"..Reach.pads(s,3,id)[1]..":"..id)
  order("HireJob:3")
  if s.battle.field.crew["3"].i~=id then order("Walk:3:"..id) end
  order("Harvest:"..id)
  assert(s.wood==6 and s.turn==2 and not W.preview(s,"Harvest:"..id))
 end
 return 100`)
 console.log(legacy)
 const count=Number(process.argv[2]||1000)
 const lines=[]
 for(let s=1;s<=count;s+=20){
  const batch=await run('local lo,hi='+s+','+Math.min(count,s+19)+'\n'+exercise)
  lines.push(...batch.split('\n'))
  if(lines.length%100===0)console.log(lines.length)
 }
 let out={legacy,duplicateScenarios:retry,count,holds:count*4,buildingLots:count*20,defendedSites:count*4,distinct:new Set(lines.map(l=>l.split(',')[3])).size,fallback:lines.filter(l=>l.split(',')[6]==='1').length,passiveWins:lines.filter(l=>l.endsWith('Victory')).length}
 console.log(out)
 if(out.distinct!==count||out.fallback||out.passiveWins/count>=.1) throw new Error('Campaign seed acceptance failed')
 if(count>=1000){
  write(resolve(dir,'worlds.csv'),'seed,theme,rotation,signature,attempt,repairs,fallback,left,right,firstDanger,passive\n'+lines.join('\n')+'\n')
  write(resolve(dir,'sweep.json'),JSON.stringify(out,null,2)+'\n')
 }
}finally{vm.destroy()}
