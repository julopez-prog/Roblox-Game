local d=game:GetService("DataStoreService"):GetDataStore("Cloudmarch_E2_Checks")
local opt=Instance.new("DataStoreGetOptions") opt.UseCache=false
local t=game.ServerScriptService.E2Server:GetAttribute("Trial")
local p=game.Players:GetPlayers()[1]
local x=d:GetAsync(t.."_Campaign_"..p.UserId,opt)
local a=game:GetService("DataStoreService"):GetDataStore("SkyLedger_1","Test"..t):GetAsync(tostring(p.UserId),opt)
return {revision=x.revision,era=x.era,result=x.battle.result,score=a and a.score,games=a and a.games,valid=require(game.ReplicatedStorage.VillageWorld).valid(x),avatar=p.Character~=nil}
