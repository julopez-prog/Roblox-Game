-- Persistent transport. Each one-shot owns its playback cursor until its tail ends.
local Audio={}
local run=game:GetService("RunService")
local groups={Music=true,Ambience=true,SFX=true}
local gain={March=.43,Tension=.23,Sky=.31,Bloom=.39,Quay=.29,Glass=.32,Court=.3,Cistern=.31,Rain=.2,
 Select=.43,Latch=.51,Reward=.74,Aegis=.35,Gravel=.44,Drive=.35,Hoof=.54,Impact=.72,Step=.55,Splash=.53,Reveal=.54}
gain.Gust=.28 gain.Heartbeat=.2 gain.Stream=.18 gain.Ruin=.41
local works={"Aurum","Facet","Timber","Arc","Bore"}
for _,name in works do for i=1,3 do gain[name..i]=.31 end end
local zones={"Court","Cistern","Quay","Glass"}
local function bus(n)
 if n=="March" or n=="Tension" or n=="Sky" or n=="Bloom" then return "Music" end
 if n=="Gust" or n=="Stream" or n=="Rain" or table.find(zones,n) then return "Ambience" end
 return "SFX"
end
local root=Instance.new("Folder") root.Name="CloudmarchAudio" root.Parent=game.SoundService
local out=Instance.new("AudioDeviceOutput",root)
local loops,voices,last={},{},{}
local count=0
-- Public IDs can be supplied as attributes after the experience has permission.
for n in gain do
 local id=script:GetAttribute(n)
 if not id and not run:IsStudio() then continue end
 local repeating=bus(n)~="SFX" and n~="Bloom" and n~="Stream" and n~="Gust"
 if not repeating then voices[n]={} end
 for i=1,((repeating or n:find("%d") or n=="Heartbeat") and 1 or (n=="Select" or n=="Step") and 4 or 3) do
  local p=Instance.new("AudioPlayer")
  p.Name=i==1 and n or n..i p.Volume=0 p.Looping=repeating
  p.Asset=id and "rbxassetid://"..id or "rbxasset://sounds/CloudmarchR4/Flow"..n..".ogg"
  p.Parent=root
  local wire=Instance.new("Wire") wire.SourceInstance=p wire.TargetInstance=out wire.Parent=p
  if repeating then loops[n]=p else table.insert(voices[n],p) end
 end
end
local active,threat,quiet,started=false,false,false,false
local desired,zone,since,duck,epoch=nil,nil,0,0,0
local ceremony=false
local danger=0
local priorityUntil=0
-- A single envelope covers the whole volley, including overlapping medical alerts.
function Audio.siegeCue(n)
 if not groups.SFX then return end
 priorityUntil=os.clock()+.48
 Audio.cue(n)
end
local scoreStart
local modal=false
function Audio.modal(open) modal=open end
local yard,stage,zoom,industrial,lastYard,pulse,weather=0,1,1,0,0,0,0
function Audio.industry(site,level,depth,scale)
 yard=site or 0 stage=level or 1 industrial=math.min(1,depth/10) zoom=math.clamp(scale,.4,1.3)
end
function Audio.distance(studs)
 zoom=math.clamp(46/math.max(1,studs),.25,1.3)
end
function Audio.assetNames() return gain end
task.spawn(function()
 local all={}
 for _,p in root:GetChildren() do if p:IsA("AudioPlayer") then table.insert(all,p) end end
 pcall(function() game:GetService("ContentProvider"):PreloadAsync(all) end)
end)
function Audio.quiet(v) quiet=v end
function Audio.focus(k)
 local n=zones[k] or "Rain"
 if desired~=n then desired=n since=os.clock() end
end
function Audio.danger(v) threat=v end
function Audio.ceremony(v) ceremony=v end
function Audio.board(v)
 active=v started=true epoch+=1
 if not v then threat=false ceremony=false end
end
local link=run.Heartbeat:Connect(function(dt)
 if not started then return end
 local now=os.clock()
 if active and Audio.cue then
  if threat and now>pulse then Audio.cue("Heartbeat",.64) pulse=now+1.36 end
  if yard>0 and now>lastYard then Audio.cue(works[yard]..stage,zoom*.72) lastYard=now+4.45 end
  if now>weather then Audio.cue((math.floor(now/8)%2==1 and "Stream" or "Gust"),.37) weather=now+8 end
 end
 if now-since>.38 and zone~=desired then zone=desired root:SetAttribute("District",zone) end
 if not scoreStart and loops.March and loops.March.IsReady then scoreStart=now end
 danger+=( (threat and 1 or 0)-danger )*(1-math.exp(-dt*2))
 for n,p in loops do
  local music=bus(n)=="Music"
  if p.IsReady and not p.IsPlaying and (not music or scoreStart) then
   if music and p.TimeLength>.1 then p.TimePosition=(now-scoreStart)%p.TimeLength end
   p:Play()
   p:SetAttribute("Starts",(p:GetAttribute("Starts") or 0)+1)
  end
  local level=0
  if music then
   if n=="March" then level=ceremony and .48 or 1
   elseif n=="Sky" then level=ceremony and 1 or 0
   else level=math.max(danger,industrial*.36) end
   if modal then level*=.62 end
   if now<duck then level*=.82 end
  elseif active then
   level=n==zone and 1 or n=="Rain" and danger*.87 or 0
  end
  local priority=now<priorityUntil
  if priority then
   if music and now<duck then level/=.82 end
   level*=.56234
  end
  local target=groups[bus(n)] and level*gain[n]*(quiet and .24 or 1) or 0
  local a=1-math.exp(-dt*(groups[bus(n)] and (priority and 17 or music and 2.6 or 1.65) or 32))
  p.Volume=math.abs(target-p.Volume)<.0003 and target or p.Volume+(target-p.Volume)*a
 end
end)
function Audio.isOn(k) return groups[k] end
function Audio.toggle(k)
 groups[k]=not groups[k]
 if not groups[k] then
  for n,list in voices do if bus(n)==k then for _,p in list do p.Volume=0 end end end
 end
end
function Audio.cue(n,attenuation)
 if not voices[n] or not groups[bus(n)] then return end
 local now=os.clock()
 if now-(last[n] or -1)<(n=="Select" and .06 or .095) then return end
 for _,p in voices[n] do
  if p.IsPlaying or not p.IsReady then continue end
  if n=="Reward" or n=="Impact" then duck=now+.35 end
  last[n]=now count+=1
  p.PlaybackSpeed=bus(n)=="SFX" and ({1.0,1.045,.965,1.018})[count%4+1] or 1
  p.Volume=gain[n]*(attenuation or 1)*(quiet and .37 or 1)
  p.TimePosition=0 p:Play()
  root:SetAttribute("LastCue",n) root:SetAttribute("Accepted",count)
  return
 end
end
function Audio.accept(op,b,a,i,j)
 if op=="New" then return end
 if op=="Move" then
  local n="Step"
  local land=a.tiles[j].land
  for _,u in b.units do if u.i==i and (u.name=="Knight" or u.name=="Rider") then n=(u.k==1 or u.k==3) and "Drive" or "Hoof" end end
  Audio.cue(land=="Water" and "Splash" or n=="Step" and (land=="Desert" or land=="Mountain") and "Gravel" or n)
  for q,v in ipairs(a.teams[1].seen) do
   if v and not b.teams[1].seen[q] then
    local id=epoch
    task.delay(.27,function() if active and id==epoch then Audio.cue("Reveal") end end)
    break
   end
  end
 elseif op=="Reward" or op=="Research" or op=="Train" or op=="Build" then Audio.cue("Reward") end
 local hit,contact=false,false
 for _,e in a.events do
  if e[3]=="hit" then hit=true elseif e[3]=="contact" then contact=true end
 end
 if hit then Audio.cue("Impact") end
 if contact then Audio.cue("Reward") end
end
function Audio.release() link:Disconnect() epoch+=1 root:Destroy() table.clear(players) end
return Audio
