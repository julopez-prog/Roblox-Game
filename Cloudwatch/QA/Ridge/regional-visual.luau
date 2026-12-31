local g=game.Players.LocalPlayer.PlayerGui.Cloudmarch
local m=workspace.CloudmarchWorld:FindFirstChild("Regional terrain")
local f=game.SoundService.CloudmarchAudio local audio={} for _,n in {"March","Sky","Latch","Impact","Bloom","Step","Reveal"} do local p=f:FindFirstChild(n,true) if p then audio[n]={ready=p.IsReady,playing=p.IsPlaying,time=p.TimePosition,gain=p.Volume} end end
local models={} local surface={} local counts={}
if m then
 for _,x in m:GetDescendants() do
  if x:IsA("BasePart") then counts[x.Material.Name]=(counts[x.Material.Name] or 0)+1 end
  if x:IsA("Model") and x:GetAttribute("Design") then surface[x:GetAttribute("Design")]=true end
 end
end
local labels={}
for _,x in g:GetDescendants() do
 if x:IsA("TextLabel") or x:IsA("TextButton") then
  local t=x.Text:lower()
  assert(not t:match("%f[%a]gems?%f[%A]"),"Old currency "..t)
  if t=="diamonds" then labels.diamonds=true end
 end
end
if m then for _,x in m:GetChildren() do if x:IsA("Model") then models[x.Name]=true end end end
return {counts=counts,surface=surface,labels=labels,models=models,audio=audio,mode=g:GetAttribute("Mode"),turn=g.Card.Heading.Text}
