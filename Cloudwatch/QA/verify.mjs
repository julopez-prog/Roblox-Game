import fs from 'node:fs'
import {createRequire} from 'node:module'
import {pathToFileURL} from 'node:url'
import path from 'node:path'
import {createHash} from 'node:crypto'
const dir=path.resolve(process.argv[2]||'.'),req=createRequire(path.join(dir,'package.json'))
const {LuauState}=await import(pathToFileURL(req.resolve('luau-web')).href)
const R=fs.readFileSync(path.join(dir,"Realm.luau"),'utf8')
const state=await LuauState.createAsync()
const test=`
local out={}
local function log(...) local xs={...} for i,t in ipairs(xs) do xs[i]=tostring(t) end table.insert(out,table.concat(xs,",")) end
local s=R.new(1429)
local p=s.teams[1]
local function n(t) local v=0 for _,b in pairs(t) do if b then v+=1 end end return v end
assert(R.score(s,1)==545 and n(p.seen)==49)
local map=""
for _,t in ipairs(s.tiles) do map..=({Field=".",Desert="D",Water="W",Mountain="M",Forest="F"})[t.land] end
log("map",map)
for _,a in ipairs({{1,47,61,46},{2,165,150,164},{3,145,144,143},{4,67,66}}) do
 local q=R.new() local u=R.at(q,a[2]) assert(u.k==a[1])
 for j=3,#a do assert(R.moves(q,u)[a[j]]) u.i=a[j] end
 log("route",unpack(a))
end
assert(R.apply(s,0,"Move",47,48))
assert(n(p.seen)==54 and R.score(s,1)==570)
log("discovery",n(p.seen),R.score(s,1))
for j,a in ipairs({{10,1,5,5},{10,1.5,4,5},{10,4,2,7},{5,1,3,6},{15,1.5,5,8},{1,4,0,9},{1,3,0,9}}) do
 local h,r=R.damage({name=j==5 and "Swordsman" or "Warrior",hp=a[1]},{name=j==5 and "Defender" or "Warrior",hp=j==5 and 15 or 10},a[2],1)
 log("combat",j,h,r) assert(h==a[3] and r==a[4])
end
s=R.new()
for i=1,30 do
 if s.reward then assert(R.apply(s,s.rev,"Reward",2)) end
 local t=s.teams[1] local c=s.tiles[t.home].city
 log("turn",s.turn,t.stars,t.food,c.level,c.pop,R.score(s,1),n(t.seen),n(t.met),R.count(s,t.home))
 if i==10 then assert(c.level==4) end
 assert(R.apply(s,s.rev,"End"))
end
assert(s.over and s.turn==30)
log("results",R.score(s,1),R.score(s,2),R.score(s,3),R.score(s,4),s.rev)
return table.concat(out,"\\n")
`
try{let [r]=await state.loadstring("local R=(function()\n"+R+"\nend)()\n"+test,"cloudCheck",true)();console.log("source_sha256,"+createHash('sha256').update(R).digest('hex')+"\n"+r)}finally{state.destroy()}
