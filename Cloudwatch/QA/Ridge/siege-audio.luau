local root=game.SoundService:FindFirstChild("CloudmarchAudio")
if not root then return {idle=true} end
local list={}
for _,o in root:GetChildren() do
 if o:IsA("AudioPlayer") and (o.Name=="March" or o.Name=="Sky" or o.Name=="Tension") then
  list[o.Name]={starts=o:GetAttribute("Starts"),at=o.TimePosition,level=o.Volume,playing=o.IsPlaying}
 end
end
return {layers=list,cue=root:GetAttribute("LastCue"),revision=game.Players.LocalPlayer.PlayerGui.Cloudmarch:GetAttribute("Revision")}
