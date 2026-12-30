-- Local mix for the Cloudwatch Studio build. Replace the URLs with permitted
-- audio asset IDs before publishing. Unavailable audio never blocks an order.
local Mix = {}
local players = {}
local enabled = {Music=true, Ambience=true, SFX=true}
local bus = {Sky="Music", Rain="Ambience", Select="SFX", Step="SFX", Reveal="SFX", Reward="SFX"}
local gain = {Sky=.36, Rain=.33, Select=.85, Step=.75, Reveal=.6, Reward=.8}
local root = Instance.new("Folder")
root.Name="CloudmarchAudio"
root.Parent=game:GetService("SoundService")
local output = Instance.new("AudioDeviceOutput")
output.Parent=root
local onBoard=false
if game:GetService("RunService"):IsStudio() then
    for name,volume in pairs(gain) do
        local p=Instance.new("AudioPlayer")
        p.Name=name
        p.Volume=volume
        p.Looping=bus[name]~="SFX"
        p.Asset="rbxasset://sounds/CloudmarchV2/"..name..".ogg"
        p.Parent=root
        local wire=Instance.new("Wire")
        wire.SourceInstance=p
        wire.TargetInstance=output
        wire.Parent=p
        players[name]=p
    end
end
local function refresh()
    for name,p in pairs(players) do
        if not enabled[bus[name]] or (name=="Rain" and not onBoard) then
            p:Stop()
        elseif p.Looping and not p.IsPlaying then
            p:Play()
        end
    end
end
function Mix.board(active)
    onBoard=active
    refresh()
end
function Mix.isOn(key) return enabled[key] end
function Mix.toggle(key)
    enabled[key]=not enabled[key]
    refresh()
end
function Mix.cue(name)
    local p=players[name]
    if not p or not p.IsReady or not enabled.SFX then return end
    p.TimePosition=0
    p:Play()
end
function Mix.accept(op,before,after)
    if op=="Move" then
        Mix.cue("Step")
        for i,seen in ipairs(after.teams[1].seen) do
            if seen and not before.teams[1].seen[i] then
                task.delay(.36,function()
                    if onBoard then Mix.cue("Reveal") end
                end)
                break
            end
        end
    elseif op=="Reward" or op=="Research" or op=="Train" then
        Mix.cue("Reward")
    end
end
function Mix.release()
    onBoard=false
    table.clear(players)
    root:Destroy()
end
return Mix
