local opts=Instance.new("DataStoreGetOptions") opts.UseCache=false
local id=game.Players:GetPlayers()[1].UserId
local d=game:GetService("DataStoreService"):GetDataStore("Cloudmarch_E2_Checks")
local s=d:GetAsync(game.ServerScriptService.E2Server:GetAttribute("Trial").."_Campaign_"..id,opts)
assert(s and require(game.ReplicatedStorage.VillageWorld).valid(s))
local c=s.corps
local r=s.receipts[1]
return {revision=s.revision,turn=s.turn,gold=s.gold,wood=s.wood,stone=s.stone,open=s.route.open,army=s.corps and s.corps.men,wall=require(game.ReplicatedStorage.VillageWorld).public(s).siege,latest=r}
