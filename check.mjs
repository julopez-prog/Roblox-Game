import { LuauState } from 'luau-web'
import { readFileSync } from 'node:fs'
const state = await LuauState.createAsync()
const mod = name => '(function()\n'+readFileSync(new URL(name+'.luau',import.meta.url),'utf8')+'\nend)()'
try {
  const run = state.loadstring('local rules = '+mod('TideRules')+'\nlocal test = '+mod('TideTests')+'\nreturn test(rules)', 'Tidewatch', true)
  console.log('Passed checks:', (await run())[0])
} finally { state.destroy() }
