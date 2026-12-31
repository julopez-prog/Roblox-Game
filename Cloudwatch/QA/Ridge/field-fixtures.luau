-- Server-only isolated Studio setup. Reusing an occupied key is rejected.
local PREFIX="FieldQA"..tostring(math.random(10000,99999999))
print("Field trial prefix",PREFIX)
local rs=game.ReplicatedStorage
local A=require(rs.FieldArmy)
local W=require(rs.VillageWorld)
local T=require(rs.Reach)
local function fixture()
 local s=W.campaign(nil,nil,9)
 s.week=9 s.era=3 s.crowns=2 s.store=true s.gold=160 s.wood=20 s.stone=20 s.metal=12
 s.tech.Drill=true s.tech.Riding=true s.tech.Air=true s.tech.Power=true s.tech.Engineering=true s.tech.Mail=true s.tech.Metallurgy=true
 s.auto=true s.rail=true
 T.setup(s,9)
 local z,e=W.order(s,{id="Fixture",op="CharterIris",rev=s.revision},.45)
 assert(z,e) assert(W.valid(z)) return z
end
assert(game:GetService("RunService"):IsStudio())
local d=game:GetService("DataStoreService"):GetDataStore("Cloudmarch_E2_Checks")
local id=game.Players:GetPlayers()[1].UserId
local function situation()
 local a=fixture()
 a.corps=A.new()
 local c=a.corps c.post=1 c.ward=1 c.broken=true a.wood=0 a.route.open=false
 a.turn=12 a.battle.offset=11
 c.nextId=3 c.men["1"]={role="Warrior",state="care",id=1,due=15,xp=1,hp=0}
 c.men["2"]={role="Rider",state="active",id=2,xp=4,hp=0}
 A.fall(c,c.men["2"],12,.39)
 return a
end
local wrote=0
for _,suffix in {"A","B","C"} do
 local s=suffix=="A" and fixture() or situation()
 assert(W.valid(s))
 local v=d:UpdateAsync(PREFIX..suffix.."_Campaign_"..id,function(old) assert(old==nil) return s end)
 assert(W.valid(v)) wrote+=1
end
return {fixtures=wrote}
