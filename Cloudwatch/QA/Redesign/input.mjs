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
// Run actual order, gesture and input modules with small signal and GUI doubles.
// No platform rendering, physical input, matchmaking or DataStore in this test.
const logic=`
local T=Reach
${wrap('actions',load('E2/Orders'))}
local function runGuide(seed)
 local state=W.open(nil,true,seed)
 local ui={s=Reach.public(state),page='Lesson',pref={},actor=1}
 function ui:go(p) self.page=p end
 function ui:root(p) self:go(p) end
 function ui:settings() end
 function ui:send(op)
  local n,r=W.order(state,{op=op,id="g"..state.revision,rev=state.revision},.92)
  assert(n,tostring(r)) state=n
  self.s=Reach.public(n) self.page='Lesson'
 end
 local function pick(id)
  local _,_,items=actions.show(ui)
  for _,v in items do if v.id==id then v.fn() return end end
  error("Missing "..id.." in "..ui.page)
 end
 local function cue(id)
  actions.show(ui)
  assert(ui.cue==id, tostring(ui.cue).." expected "..tostring(id))
 end
 local function confirm(id)
  local rev=state.revision
  pick(id) assert(ui.page=='Confirm' and state.revision==rev)
  cue('Confirm') pick('Confirm') assert(state.revision==rev+1)
 end
 cue('Hire') confirm('Hire')
 assert(state.gold==8)
 cue('Gather')
 local grove=tostring(state.battle.sites[2])
 ui.s.battle.cells[grove]=nil cue('Salvage')
 ui.s=Reach.public(state) confirm('Gather')
 assert(state.wood==2 and state.tasks.wood.qty==4)
 cue('End') pick('Defense') pick('Unit1')
 local move='Act_1_'..state.battle.flag
 cue(move) confirm(move)
 assert(state.gold==12 and state.battle.army[1].used)
 assert(not W.preview(state,'Act:1:'..state.battle.keep))
 cue('End') ui:send('End')
 assert(state.wood==6 and state.pit==4 and state.turn==2)
 ui:go("Log") pick('Log1') assert(ui.page=="Receipt")
 ui:root("Lesson") cue("Collect") confirm('Collect')
 pick('Defense') pick('Unit1')
 actions.show(ui)
 assert(ui.cue and ui.cue:find("^Act_1_")) confirm(ui.cue)
 assert(table.find(state.battle.bridges,state.battle.army[1].i))
 ui:send('End')
 assert(state.gold==16)
 cue('Invest') pick('Invest')
 local plan=seed%3
 if plan==0 then confirm('Study_Drill') assert(state.gold==10)
 elseif plan==1 then pick('Pass') assert(state.gold==16 and ui.passed)
 else pick('Store') assert(ui.page=='Plot' and state.wood==6) pick('Place') assert(state.wood==0) end
 cue(nil)
 ui:send('End')
 if plan==0 then assert(state.tech.Drill)
 elseif plan==2 then assert(B.limit(state,'wood')==24) end
 pick("Defense") confirm("Recruit") assert(state.battle.relief)
 if state.wood>=2 then pick("Defense") confirm("Shield") assert(state.battle.shield) end
end
for i=1,100 do runGuide(i) end

-- Supply only the services the input handlers need.
local hits,saves=0,0
local signals={}
local input={InputBegan=1,InputChanged=2,InputEnded=3,TouchPinch=4,PreferredInput='Gamepad'}
function input:GetFocusedTextBox() return nil end
function input:GetPropertyChangedSignal() return 5 end
local gs={}
local game={GetService=function(self,key) return key=='GuiService' and gs or input end}
local function bind(sig,fn) signals[sig]=fn end
local Enum={UserInputType={Touch=1,MouseButton1=2,MouseMovement=3,MouseButton2=4,Gamepad='Gamepad'},UserInputState={End=0,Cancel=1}}
local Audio={cue=function() end}
local function noop() end
local vec={}
local function xy(x,y) return setmetatable({X=x,Y=y,Magnitude=math.sqrt(x*x+y*y)},vec) end
vec.__add=function(a,b) return xy(a.X+b.X,a.Y+b.Y) end
vec.__sub=function(a,b) return xy(a.X-b.X,a.Y-b.Y) end
vec.__div=function(a,b) return xy(a.X/b,a.Y/b) end
vec.__mul=function(a,b) return xy(a.X*b,a.Y*b) end
local Vector2={new=xy}
local Vector3={new=function(x,y,z) return xy(x,y) end}
local Instance={new=function() return {} end}
local UDim2={fromOffset=xy}
local Color3={fromHex=noop}
local Star={}
${wrap('gestures',load('E2/Gestures'))}
${wrap('helm',load('E2/Helm'))}
for _,sz in {xy(320,240),xy(456,270)} do
 local ui={page='Lesson',select=function() hits+=1 end,settings=function() saves+=1 end}
 local view={AbsoluteSize=sz,AbsolutePosition=xy(0,0)}
 local board={mode='Battle',full=true,unit=30,center=xy(0,0),zoom=1,
   targets={{point=xy(103,112),rad=1}},screen=function(self,p) return p end}
 local centre={Visible=true,AbsoluteSize=xy(48,48),AbsolutePosition=xy(0,0)}
 local moving=gestures(ui,{},view,board,function(f) board.zoom*=f end,noop,bind,{centre},noop)
 for n=1,50 do
  local t={Position=xy(103,112),UserInputType=1}
  signals[1](t) assert(moving())
  if n%2==0 then
   signals[4]({t.Position,xy(120,140)},1.05,nil,2)
   signals[4]({},1,nil,0)
  else
   t.Position=xy(132,126) signals[2](t)
  end
  t.Position=n%5==0 and xy(103,112) or xy(110,sz.Y+38)
  signals[3](t) assert(not moving() and hits==0)
 end
end
assert(saves==100)
for i=1,10 do
 local ui={page="Lesson",s=Reach.public(W.open(nil,true,i)),history={},handlers={}}
 local grid={Visible=false,CanvasPosition=xy(0,0),AbsoluteSize=xy(240,200)}
 local function button(name) return {Name=name,Visible=true,IsDescendantOf=function() return true end} end
 local a=button("Warrior")
 function grid:GetChildren() return {a} end
 function grid:FindFirstChild(id) if id==a.Name then return a end end
 local gui={Card={End=button('End')},World=button('Swap'),GetAttributeChangedSignal=function() return 6 end}
 local ended,swaps=0,0
 ui.handlers[gui.Card.End]=function() ended+=1 end
 ui.handlers[gui.World]=function() swaps+=1 end
 function ui:go(p) self.page=p grid.Visible=p~="Lesson" self.history={"Lesson"} end
 function ui:back() self.page=table.remove(self.history) grid.Visible=self.page~="Lesson" end
 helm(ui,gui,grid,bind,{},noop,noop,noop,noop)
 local function press(key,processed) signals[1]({KeyCode={Name=key}},processed) end
 press("DPadDown") assert(gs.SelectedObject==gui.World)
 press("ButtonR1") assert(ui.page=='Tactics' and gs.SelectedObject==a)
 press("ButtonB") assert(ui.page=='Lesson')
 press("DPadLeft") assert(gs.SelectedObject==gui.World)
 press("ButtonX") assert(swaps==1)
 press("ButtonY") assert(ended==0 and gs.SelectedObject==gui.Card.End)
 press("ButtonA",true) assert(ended==0)
 press("ButtonA") assert(ended==1)
 press("E") assert(ended==1)
 press("Return") assert(ended==2)
end
return 'Guide and investment paths 100, suppressed drags and pinches 100, synthetic focus routes 10'
`
try {
 const result={mode:"Luau modules with simulated signals",results:await run(logic)}
 console.log(result)
 write(resolve(dir,'input.json'),JSON.stringify(result,null,2)+'\n')
} finally {vm.destroy()}
