local rs=game.ReplicatedStorage
local M=require(rs.Orders)
local W=require(rs.VillageWorld)
local B=require(rs.VillageBook)
local T=require(rs.Reach)
local s=W.campaign(nil,nil,9)
local function order(op)
 local v,r=W.order(s,{op=op,id="s"..s.revision,rev=s.revision},.5)
 assert(v,tostring(r)) s=v
end
local function choices(p,quote)
 local ui={s=T.public(s),page=p,quote=quote,pref={paused=true},tier=1}
 local title,line,items=M.show(ui)
 local names={}
 for _,item in items do
  assert(item.t~="Review" and item.sub~="Review" and item.sub~="Manage space")
  names[item.id]=item.t
 end
 return names,line,title
end
local palace={op="Hall2",cost=B.prices.Hall2,label="Upgrade"}
s.wood=8 s.stone=8
local options,desc=choices("Confirm",palace)
assert(options.Expand and not options.Confirm and desc:find("need %+4"))
order("Build:Store:"..B.free(s,"Store")..":0")
local queued,busy=choices("Confirm",palace)
assert(queued.Queue and not queued.Expand and busy:find("Crew on Storehouse"))
local ids,_,heading=choices("Queue")
assert(ids.Cancel_1=="Storehouse" and heading:find("0/1"))
order("End")
assert(s.store)
local t=choices("Tasks")
assert(t.Queue and t.Collect and t.Reap)
order("Collect")
local nextActions=choices("Tasks")
assert(not nextActions.Collect and nextActions.Reap)
order("Reap")
assert(not choices("Tasks").Reap)
local prereq=choices("Confirm",{op="Study:Banking",label="Banking"})
assert(prereq.Prerequisite=="Trade")
local state=T.public(s)
state.era=2
assert(not M.timeline({s=state,pref={},page="Lesson"}))
return {palace=desc,busy=busy,queue=heading,study=prereq.Prerequisite,tasks="Claims removed after success",later="no tutorial lock"}
