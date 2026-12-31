local L=require(game.ReplicatedStorage.League)
local ds=game:GetService("DataStoreService")
local p=game.ServerScriptService.E2Server:GetAttribute("Trial")
assert(p and game:GetService("RunService"):IsStudio())
local scope="Probe"..p
local season=L.season()
local profile=ds:GetDataStore("SkyLedger_1",scope)
local order=ds:GetOrderedDataStore("SkyRatings_1",scope.."_"..season)
local function settle(t) return L.settle(t,season,"TestWin",true,false,{gold=20,wood=20,stars=10}) end
profile:UpdateAsync("1",settle)
local saved=profile:UpdateAsync("1",settle)
order:SetAsync("1",saved.score)
local opt=Instance.new("DataStoreGetOptions") opt.UseCache=false
local readback=profile:GetAsync("1",opt)
local board=order:GetSortedAsync(false,10):GetCurrentPage()
assert(#board==1 and board[1].value==40 and readback.score==40 and readback.wins==1)
return {rankScore=board[1].value,verified=readback.score,wins=readback.wins,games=readback.games}
