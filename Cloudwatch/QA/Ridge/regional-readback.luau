local opts=Instance.new("DataStoreGetOptions") opts.UseCache=false
local id=game.Players:GetPlayers()[1].UserId
local d=game:GetService("DataStoreService"):GetDataStore("Cloudmarch_E2_Checks")
local s=d:GetAsync(game.ServerScriptService.E2Server:GetAttribute("Trial").."_Campaign_"..id,opts)
assert(s and require(game.ReplicatedStorage.VillageWorld).valid(s))
return {diamonds=s.diamonds,route=s.route,attempts=s.attempts,mythos=s.mythos,found=s.found,field=s.battle.field,study=s.study,tech=s.tech,revision=s.revision,gold=s.gold,food=s.food,wood=s.wood,pit=s.pit,stone=s.stone,turn=s.turn,era=s.era,result=s.battle.result,queues=s.queues,standard=s.battle.standard,units=#s.battle.army,crowns=s.crowns,store=s.store,hp=s.battle.hp}
