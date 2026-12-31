local M=require(game.ReplicatedStorage.Marchlands)
local report={accepted=0,rejected=0,failures={},wood=0,stone=0,gold=0,river=0}
local function trial(seed,size)
 local g={seed=seed,size=size}
 local function tile(x,y)
  local a,b=M.tile(g,x,y)
  local c,d=M.tile(g,x,y)
  assert(a==c and b==d,"terrain mismatch")
  return a
 end
 local offsets={{1,0},{-1,0},{0,-1},{0,1}}
 for _,side in {-1,1} do
  local q={{side*2,0,0}} local seen={} local found={} local count=0
  local n=1
  while q[n] do
   local x,y,depth=table.unpack(q[n]) n+=1
   if seen[x..","..y] then continue end
   seen[x..","..y]=true
   local k=tile(x,y)
   if k=="Grass" or k=="Road" or k=="Dock" then count+=1 end
   found[k]=found[k] or depth
   if depth>=3 then continue end
   for _,d in offsets do
    local a,b=x+d[1],y+d[2]
    if side*a>0 and math.abs(a)<=3 and math.abs(b)<=2 then table.insert(q,{a,b,depth+1}) end
   end
  end
  assert(found.Grove and found.Grove<=2,"opening grove")
  assert(found.Stone and found.Gold,"local pit")
  assert(count>=3 and found.Dock and found.Road,"building space")
 end
 assert(tile(0,0)=="Span" and tile(-1,0)=="Road" and tile(1,0)=="Road","span approaches")
 local prev=0
 for y=1,size/2-1 do
  local a,h=M.tile(g,prev,y)
  if a=="Sea" then report.river+=1 return end
  assert(a=="River" or a=="Ford","river disconnected at "..y)
  for _,dx in {-1,1} do
   local b,z=M.tile(g,prev+dx,y)
   if b=="River" then prev+=dx break end
  end
 end
 error("no sea")
end
for _,size in {64,128} do
 for seed=1,500 do
  local ok,reason=pcall(trial,seed,size)
  if ok then report.accepted+=1 else
   report.rejected+=1
   if #report.failures<5 then table.insert(report.failures,{seed,size,reason}) end
  end
  if seed%100==0 then task.wait() end
 end
end
return {accepted=report.accepted,rejected=report.rejected,failures=report.failures,river=report.river}
