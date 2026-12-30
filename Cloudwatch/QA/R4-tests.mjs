import { LuauState } from 'luau-web'
import { readFileSync } from 'node:fs'
import assert from 'node:assert/strict'
const read = n => readFileSync(new URL(n, import.meta.url), 'utf8')
const vm = await LuauState.createAsync()
try {
  for (const n of ['CloudClient', 'CloudAudio', 'R4/Atlas', 'R4/Tokens', 'R4/Highlands', 'Forge/Preview', 'Forge/Check']) {
    vm.loadstring(read('../' + n + '.luau'), n, true)
  }
  const code = `local R=(function()
${read('../../Realm.luau')}
end)()
local s=R.new(1429)
local actions,hidden,events=0,0,0
local function audit()
 local view=R.view(s)
 for i,tile in ipairs(view.tiles) do
  if not s.teams[1].seen[i] then
   assert(next(tile)==nil)
   hidden+=1
  end
 end
 for _,u in ipairs(view.units) do assert(u.hp>0 and s.teams[1].seen[u.i]) end
 for _,e in ipairs(view.events) do
  assert(s.teams[1].seen[e[1]])
  events+=1
 end
 for k=2,4 do
  local p=view.teams[k]
  assert(not p.home and not p.seen and not p.food and not p.stars)
  if not s.teams[1].met[k] and not s.over then
   assert(p.name=="Unknown tribe" and next(p.tech)==nil)
  end
 end
end
local function act(...)
 local rev=s.rev
 assert(R.apply(s,rev,...))
 assert(s.rev==rev+1)
 assert(not R.apply(s,rev,...) and s.rev==rev+1)
 actions+=1
 audit()
end
audit()
assert(not R.apply(s,0,'Move',47,1000) and s.rev==0)
for t=1,30 do
 if s.reward then act('Reward',2) end
 act('End')
end
for i,expected in ipairs({885,4265,4190,4155}) do assert(R.score(s,i)==expected) end
assert(s.over and actions==36 and hidden>0)
return actions,hidden,events`
  console.log('Order, hidden tile and event counts', await vm.loadstring(code,'view tests',true)())
} finally { vm.destroy() }
const tokens=Object.fromEntries([...read('../R4/Tokens.luau').matchAll(/(\w+)="([0-9A-F]{6})"/g)].map(m=>m.slice(1)))
function luminance(key) {
  const rgb=tokens[key].match(/../g).map(c=>parseInt(c,16)/255).map(v=>v<=0.04045?v/12.92:((v+0.055)/1.055)**2.4)
  return 0.2126*rgb[0]+0.7152*rgb[1]+0.0722*rgb[2]
}
for (const [fg,bg,target] of [['Text','Surface',7],['Muted','Surface',4.5],['Stars','Surface',7],['Sun','Surface',4.5],['Sun','Ink',7],['Stars','Panel',7],['Text','Tile',7],['Blue','Ink',4.5],['Green','Ink',4.5]]) {
  const value=(luminance(fg)+0.05)/(luminance(bg)+0.05)
  console.log(fg,bg,value.toFixed(2))
  assert(value>=target)
}
const frames=JSON.parse(read('../R4/Figma.json'))
assert.equal(Object.keys(frames.components).length,11)
assert.equal(new Set(Object.values(frames.frames).flatMap(f=>Object.values(f))).size,36)
console.log('R4 client, projection and token checks passed')
