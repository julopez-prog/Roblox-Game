-- Run in Studio Server. Use the actual presentation planner and authoritative
-- order path, without changing the connected player's campaign or DataStore.
local rs=game.ReplicatedStorage
local A=require(rs.Orders)
local T=require(rs.Reach)
local W=require(rs.VillageWorld)
local seen={} local total=0
local function exercise(seed)
 local s=W.campaign(nil,nil,seed)
 s.week=seed
 local steps={} local outcomes={}
 for i=1,95 do
  local pub=W.public(s)
  local g=A.goal(pub)
  if s.era==3 then assert(not g) break end
  assert(g and g.op,"no guidance at "..i)
  local op=g.op
  total+=1 seen[g.kind]=(seen[g.kind] or 0)+1
  local ui={s=pub,pref={},page="Lesson"}
  local guide=A.timeline(ui)
  assert(guide and guide.op==op and guide.target and guide.msg~="")
  assert(guide.id or guide.tile)
  ui.page="Tasks" assert(A.timeline(ui).id=="Resume")
  ui.pref.paused=true assert(not A.timeline(ui))
  ui.pref.paused=false ui.page="Confirm" ui.quote={op="mismatch"}
  assert(A.timeline(ui).id=="Back")
  ui.quote={op=op,label=op} assert(A.timeline(ui).id=="Confirm")
  local nextState,err=W.order(s,{op=op,id="Test"..i,rev=s.revision},.5)
  assert(nextState,op.." / "..tostring(err))
  table.insert(steps,s.era.."-"..T.round(s).." "..op)
  if nextState.battle.result~="" and op=="End" then
   if nextState.battle.result~="Victory" then error("defeat "..table.concat(steps,",")) end
   outcomes[s.era]=T.round(s)
  end
  s=nextState
 end
 assert(s.era==3,"stuck "..table.concat(steps,","))
 return steps,outcomes
end

for j=1,100 do exercise(j) if j%4==0 then task.wait() end end
return {victories=200, seeds=100,orders=total,objectives=seen}
