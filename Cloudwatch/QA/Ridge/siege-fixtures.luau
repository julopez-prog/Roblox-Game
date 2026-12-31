-- Server-only isolated Studio setup. Reusing an occupied key is rejected.
local PREFIX="WallQA"..tostring(math.random(10000,99999999))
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
local S=require(rs.Siege)
local function squad()
 local a=fixture()
 a.corps=A.new()
 local c=a.corps c.post=1 c.ward=1
 for i,pos in {{1,0},{1,1},{2,1},{2,-1},{3,0}} do
  c.men[tostring(i)]={id=i,role="Warrior",hp=10,move=1,ready=true,state="active",xp=1,x=pos[1],y=pos[2]}
  c.nextId+=1
 end
 return a
end
local function cut()
 local a=fixture() a.siege=S.new()
 a.store=false a.wood=0 a.gold=0 a.stone=0 a.metal=0 a.auto=false a.rail=false
 a.route.open=false a.route.region.port=false
 a.siege.hp=0 a.siege.rubble=true a.siege.trail=false
 a.siege.outcome="Gate breached"
 return a
end
local wrote=0
for _,suffix in {"A","B","C","D","P"} do
 local s=if suffix=="A" or suffix=="P" then squad() elseif suffix=="D" then cut() else fixture()
 assert(W.valid(s),suffix)
 local v=d:UpdateAsync(PREFIX..suffix.."_Campaign_"..id,function(old) assert(old==nil) return s end)
 assert(W.valid(v)) wrote+=1
end
return {fixtures=wrote}
