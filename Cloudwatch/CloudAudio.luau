-- Studio-local originals. The server never reads or waits for a cue.
local Audio={}
local players={}
local groups={Music=true,Ambience=true,SFX=true}
local quiet=false
function Audio.quiet(v) quiet=v end
local base={Latch=.62,March=.52,Tension=.27,Bloom=.29,Court=.44,Cistern=.4,Glass=.46,Quay=.38,Rain=.29,
 Select=.84,Step=.76,Reveal=.52,Reward=.84,Hoof=.67,Gravel=.64,Splash=.67,Drive=.64,Impact=.78}
local zones={"Court","Cistern","Quay","Glass"}
local root=Instance.new("Folder")
root.Name="CloudmarchAudio" root.Parent=game.SoundService
local out=Instance.new("AudioDeviceOutput") out.Parent=root
local run=game:GetService("RunService")
local function bus(n)
 if n=="March" or n=="Tension" or n=="Bloom" then return "Music" end
 if n=="Rain" or table.find(zones,n) then return "Ambience" end
 return "SFX"
end
if run:IsStudio() then
 for n in pairs(base) do
  local p=Instance.new("AudioPlayer") p.Name=n p.Volume=0
  p.Looping=bus(n)~="SFX" and n~="Bloom"
  p.Asset="rbxasset://sounds/CloudmarchR4/"..n..".ogg" p.Parent=root
  local wire=Instance.new("Wire") wire.SourceInstance=p wire.TargetInstance=out wire.Parent=p
  players[n]=p
 end
end
local onBoard,threat=false,false
local desired,zone,since,duck,epoch=nil,nil,0,0,0
function Audio.focus(k)
 local n=zones[k] or "Rain"
 if desired~=n then desired=n since=os.clock() end
end
function Audio.danger(active) threat=active end
function Audio.board(active)
 onBoard=active epoch+=1 threat=false zone=nil desired=nil
 for n,p in pairs(players) do if p.Looping and not p.IsPlaying then p:Play() elseif not p.Looping then p:Stop() end end
end
local link=run.Heartbeat:Connect(function(dt)
 if os.clock()-since>.75 and desired~=zone then zone=desired root:SetAttribute("District",zone) end
 for n,p in pairs(players) do
  if not p.Looping then continue end
  local active=groups[bus(n)] and (n=="March" or onBoard and (n==zone or (n=="Tension" and threat)))
  local gain=active and base[n]*(quiet and .27 or 1) or 0
  if bus(n)=="Music" and os.clock()<duck then gain*=.56 end
  local speed=bus(n)=="Music" and 3.33 or .667
  p.Volume+=math.clamp(gain-p.Volume,-dt*speed*base[n],dt*speed*base[n])
 end
end)
function Audio.isOn(k) return groups[k] end
function Audio.toggle(k)
 groups[k]=not groups[k]
 if not groups[k] then
  for n,p in pairs(players) do if bus(n)==k then p.Volume=0 if not p.Looping then p:Stop() end end end
 end
end
local lastHit=-1
function Audio.cue(n)
 local p=players[n]
 if not p or not groups[bus(n)] or not p.IsReady then return end
 if n=="Impact" then if os.clock()-lastHit<.22 then return end lastHit=os.clock() end
 local count=0
 for _,other in players do if not other.Looping and other.IsPlaying then count+=1 end end
 if count>=3 then
  if n=="Select" then return end
  if players.Select.IsPlaying then players.Select:Stop() else for _,o in players do if not o.Looping and o.IsPlaying then o:Stop() break end end end
 end
 if n=="Reward" or n=="Impact" then duck=os.clock()+.45 end
 root:SetAttribute("LastCue",n)
 p.Volume=base[n]*(quiet and .37 or 1) p.TimePosition=0 p:Play()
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
    task.delay(.27,function() if onBoard and id==epoch then Audio.cue("Reveal") end end)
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
