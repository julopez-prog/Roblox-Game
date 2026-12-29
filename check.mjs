import { LuauState } from 'luau-web'
import { readFileSync } from 'node:fs'
const state = await LuauState.createAsync()
const mod = name => '(function()\n'+readFileSync(new URL(name+'.luau',import.meta.url),'utf8')+'\nend)()'
try {
  const run = state.loadstring('local rules = '+mod('TideRules')+'\nlocal test = '+mod('TideTests')+'\nreturn test(rules)', 'Tidewatch', true)
  console.log('Passed checks:', (await run())[0])
  // Node lacks Roblox.Random. Replay the unmodified seed-782 terrain classification
  // recorded from Studio. Studio tests still exercise the real generator.
  const snapshot = '.....#~.#~......###...#..#.......##..##......~.#.~..~#~..#...~........................#.~.......~.#.#.~...~#...#..#.......#..........................~#......#..~...##..#~.....~................~.#.....##.#.....~...#...........#~.....#.........#.....#.#.....'
  const modules = ['TideRules','Voyage','Charts','Admiralty','M2Tests']
  const source = `
local fixture="${snapshot}"
local Random={new=function(seed)
 assert(seed==782)
 local i=0
 return {NextNumber=function()
  i+=1 assert(i<=256)
  local c=fixture:sub(i,i)
  return c=="#" and .1 or c=="~" and .2 or .5
 end}
end}
local modules={}
local script={Parent=modules}
local function require(m) return assert(m) end
${modules.map(n=>'modules.'+n+'='+mod(n)).join('\n')}
return modules.M2Tests(modules.Admiralty,modules.Voyage)`
  console.log('M2 checks:', (await state.loadstring(source,'M2',true)())[0])
  const realm = state.loadstring('local rules = '+mod('Realm')+'\nlocal test = '+mod('RealmTests')+'\nreturn test(rules)', 'Cloudmarch',true)
  console.log('Cloudmarch | Passed checks:',(await realm())[0])
  for(const n of ['CloudClient','CloudKit','CloudServer','Helm','Vista']) state.loadstring(mod(n).replace('(function()', 'return (function()'),n,true)
} finally { state.destroy() }
