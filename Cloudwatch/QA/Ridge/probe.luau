local run=game:GetService("RunService")
local g=game.Players.LocalPlayer.PlayerGui.Cloudmarch
local bus=game.SoundService.CloudmarchAudio
local m=bus.March
local t,last,silence,stops,wraps,missing,elapsed,peak=0,m.TimePosition,0,0,0,0,0,0
local samples={}
local repeats,worst,catchup=0,0,0
local maxDT=0
local conn
conn=run.PreRender:Connect(function(dt)
 if not g.Parent then conn:Disconnect() return end
 maxDT=math.max(maxDT,dt)
 local now=m.TimePosition
 if now+.3<last then wraps+=1 end
 if not m.IsPlaying then stops+=1 end
 if now==last then t+=dt repeats+=1 worst=math.max(worst,t)
 else
  if t>.16 then
   local advance=(now-last)%m.TimeLength
   if advance>=.8*t then catchup+=1 else silence+=1 end
  end
  t=0
 end
 last=now
 local world=workspace:FindFirstChild("CloudmarchWorld")
 if not world or not (world:FindFirstChild("Crystal watershed") or world:FindFirstChild("Sunward") or world:FindFirstChild("Building plots")) then missing+=1 end
 local n=0 for _,v in bus:GetChildren() do if v:IsA("AudioPlayer") and v.IsPlaying and not v.Looping then n+=1 end end peak=math.max(n,peak)
 elapsed+=dt table.insert(samples,dt)
 if elapsed>=105 then
  conn:Disconnect() table.sort(samples)
  g:SetAttribute("Catchup",catchup) g:SetAttribute("Repeated",repeats) g:SetAttribute("WorstReadMs",math.floor(worst*1000)) g:SetAttribute("WorstFrameMs",math.floor(maxDT*1000))
  g:SetAttribute("P95ms",math.floor(samples[math.ceil(.95*#samples)]*10000)/10)
  g:SetAttribute("MeanFPS",math.floor(#samples/elapsed+.5))
  g:SetAttribute("AudioStalls",silence) g:SetAttribute("Stops",stops) g:SetAttribute("Overlap",peak) g:SetAttribute("Wraps",wraps)
  g:SetAttribute("MissingScenes",missing) g:SetAttribute("Samples",#samples)
 end
end)
return "Probe armed"
