-- All tile indices are row-major. Rules use the eight touching neighbours.
local R={}
R.Tuning={size=14,seed=1429,turns=30,contact=15,stars=7,food=3}
R.Units={
 Warrior={10,2,2,1,1,2},Defender={15,1,3,1,1,3,"Strategy"},
 Archer={10,2,1,1,2,3,"Archery"},Rider={10,2,1,2,1,3,"Riding"},
 Swordsman={15,3,3,1,1,5,"Smithery"},Knight={10,3,1,3,1,8,"Chivalry"},Guard={20,4,4,1,1,10,"Reward"}
}
R.Terrain={Field="C4EC44",Desert="F4E9B0",Forest="96D737",Mountain="CA8641",Water="2DC0FE"}
R.Improvements={
 Farm={"Field","Organization",5,"food"},["Lumber Hut"]={"Forest","Hunting",3,"stars"},
 Mine={"Mountain","Mining",5,"stars"},Sawmill={"Field","Mathematics",5,"stars"},
 Windmill={"Field","Construction",5,"farms"}
}
R.Techs={
 {"Hunting","Forests yield one food each. Build lumber huts.","♠"},
 {"Archery","Train Archers to attack from two tiles away.","◎"},
 {"Mathematics","Build sawmills beside forests for extra stars.","Σ"},
 {"Riding","Train fast Riders to scout the frontier.","»"},
 {"Strategy","Train Defenders. Offer three turns of peace in Game Stats.","◆"},
 {"Chivalry","Train Knights with three movement.","★"},
 {"Organization","Plant farms on open fields for extra food.","✿"},
 {"Farming","Each field yields one more food per turn.","♣"},
 {"Construction","Build windmills. Earn a star per adjacent farm.","✿"},
 {"Fishing","Cross water and collect one food per water tile.","≈"},
 {"Sailing","Earn a star from each owned water tile.","⚓"},
 {"Navigation","All units gain one extra movement.","◎"},
 {"Climbing","Cross mountains and gain one defense there.","▲"},
 {"Mining","Build mines on mountains to earn stars.","◆"},
 {"Smithery","Train armored Swordsmen.","⚔"}
}
R.RewardOptions={
 [2]={{"stars",3,"An instant boost to your treasury."},{"food",5,"Stock up food to grow your city."}},
 [3]={{"stars",8,"Fund your next discovery."},{"goldRate",1,"One extra star every turn."}},
 [4]={{"food",5,"Keep the granaries full."},{"foodRate",1,"One extra food every turn."}},
 [5]={{"Guard",1,"Deploy an elite city guard."},{"goldRate",2,"Two extra stars every turn."}}
}
R.Labels={stars="Stars",food="Food",Guard="Guard",goldRate="Stars / turn",foodRate="Food / turn"}
local N=R.Tuning.size
local function index(x,y) if x>=1 and x<=N and y>=1 and y<=N then return (y-1)*N+x end end
function R.xy(i) return (i-1)%N+1,math.ceil(i/N) end
function R.dist(i,j)
 local x,y=R.xy(i) local a,b=R.xy(j)
 return math.max(math.abs(x-a),math.abs(y-b))
end
local neighbors={}
for i=1,N*N do
 local x,y=R.xy(i)
 local list={}
 for a=x-1,x+1 do for b=y-1,y+1 do
  local j=index(a,b)
  if j and j~=i then table.insert(list,j) end
 end end
 neighbors[i]=list
end
function R.at(s,i)
 for _,u in ipairs(s.units) do if u.i==i and u.hp>0 then return u end end
end
function R.count(s,home)
 local n=0
 for _,u in ipairs(s.units) do if u.home==home and u.hp>0 then n+=1 end end
 return n
end
local function reveal(s,k,i,r)
 local seen=s.teams[k].seen
 for j=1,N*N do if R.dist(i,j)<=r then seen[j]=true end end
end
local function event(s,i,msg,kind)
 if s.teams[1].seen[i] then table.insert(s.events,{i,msg,kind or "info"}) end
end
function R.contact(s)
 for k,p in ipairs(s.teams) do
  local function meet(t,i)
   if t~=k and p.seen[i] and not p.met[t] then
    p.met[t]=true p.stars+=R.Tuning.contact
    if k==1 then event(s,i,s.teams[t].name.."  +15 Stars","contact") end
   end
  end
  for t,o in ipairs(s.teams) do meet(t,o.home) end
  for _,u in ipairs(s.units) do if u.hp>0 then meet(u.k,u.i) end end
 end
end
local function spawn(s,k,i,name,ready)
 local p=s.teams[k]
 table.insert(s.units,{id=#s.units+1,k=k,name=name,i=i,home=p.home,hp=R.Units[name][1],moved=not ready,fired=not ready})
 reveal(s,k,i,2)
end
function R.new(seed)
 local s={seed=seed or R.Tuning.seed,tiles={},units={},teams={},turn=1,rev=0,events={}}
 local v=s.seed
 for i=1,N*N do
  v=v*16807%2147483647
  local t=v%100
  s.tiles[i]={land=t<14 and "Water" or t<25 and "Mountain" or t<44 and "Forest" or t<67 and "Desert" or "Field",prop=v%13==0 and "Yak" or v%9==0 and "Fruit" or nil}
 end
 for k,row in ipairs({{"Sunward","Saffron",4,4,"FF813A"},{"Rainvale","Iris",11,11,"B87BF7"},{"Nightfin","Lagoon",4,11,"328BF9"},{"Rosethorn","Briar",11,4,"EF4162"}}) do
  local x,y=row[3],row[4] local home=index(x,y)
  local p={home=home,name=row[1],color=row[5],tech={},met=table.create(4,false),peace=table.create(4,0),seen=table.create(N*N,false),stars=R.Tuning.stars,food=R.Tuning.food,goldRate=0,foodRate=0,cities=1}
  s.teams[k]=p
  for j,t in ipairs(s.tiles) do if R.dist(home,j)<=1 then t.owner=k t.land="Field" t.prop=nil end end
  s.tiles[home].city={name=row[2],level=1,pop=0}
  s.tiles[home-1].land="Forest" s.tiles[home-N].land="Mountain"
  s.tiles[home-N-1].land="Water" s.tiles[home+N-1].prop="Fruit"
  s.tiles[home+N+1].land="Desert"
  s.tiles[index(x+(x<7 and 2 or -2),y+1)]={land="Field",prop="Yak"}
  reveal(s,k,home,3)
  spawn(s,k,home+1,"Warrior",true) spawn(s,k,home+N,"Warrior",true)
 end
 return s
end
function R.income(s,k)
 local p=s.teams[k] local g,f=p.goldRate,p.foodRate
 for i,t in ipairs(s.tiles) do if t.owner==k then
  if t.city then g+=t.city.level+1 f+=1 end
  if t.land=="Forest" and p.tech.Hunting or t.land=="Field" and p.tech.Farming or t.land=="Water" and p.tech.Fishing then f+=1 end
  if t.land=="Water" and p.tech.Sailing then g+=1 end
  if t.build=="Windmill" then
   for _,j in ipairs(neighbors[i]) do if s.tiles[j].build=="Farm" then g+=1 end end
  elseif t.build=="Farm" then f+=1 elseif t.build then g+=1 end
 end end
 return g,f
end
function R.score(s,k)
 local p=s.teams[k] local v=0
 for i,t in ipairs(s.tiles) do
  if p.seen[i] then v+=5 end
  if t.owner==k then
   v+=20
   if t.city then v+=100+50*(t.city.level-1)+5*t.city.pop end
  end
 end
 for _,u in ipairs(s.units) do if u.k==k and u.hp>0 then v+=R.Units[u.name][6]*5 end end
 for _,met in ipairs(p.met) do if met then v+=15 end end
 for _,tier in pairs(p.tech) do v+=100*tier end
 return v
end
function R.cost(p,id) return 4+(1+(id-1)%3)*p.cities end
function R.needs(p,id)
 if (id-1)%3~=0 and not p.tech[R.Techs[id-1][1]] then return R.Techs[id-1][1] end
end
local function research(s,k,id)
 local p=s.teams[k] local tech=R.Techs[id] if not tech then return false end
 local n=R.cost(p,id)
 if p.tech[tech[1]] or R.needs(p,id) or p.stars<n then return false end
 p.stars-=n p.tech[tech[1]]=1+(id-1)%3
 return true
end
function R.canBuild(s,i,name)
 local t=s.tiles[i] local b=R.Improvements[name]
 if not b or not t or t.owner~=1 or t.city or t.build or t.land~=b[1] then return false end
 if name=="Sawmill" then
  for _,j in ipairs(neighbors[i]) do if s.tiles[j].land=="Forest" then return true end end
  return false
 end
 return true
end
local function train(s,k,name,free)
 local p=s.teams[k] local a=R.Units[name] local home=p.home
 if not a or not free and (a[7] and not p.tech[a[7]] or p.stars<a[6]) or R.count(s,home)>=s.tiles[home].city.level+1 then return false end
 local i=home
 if R.at(s,i) then
  i=nil
  for _,j in ipairs(neighbors[home]) do
   local l=s.tiles[j].land
   if not R.at(s,j) and l~="Water" and (l~="Mountain" or p.tech.Climbing) then i=j break end
  end
 end
 if not i then return false end
 if not free then p.stars-=a[6] end
 spawn(s,k,i,name,false)
 return true
end
function R.moves(s,u)
 local reached={} local q={{u.i,0}} local head=1
 local tech=s.teams[u.k].tech
 if u.moved or u.hp<=0 then return reached end
 local range=R.Units[u.name][4]+(tech.Navigation and 1 or 0)
 while q[head] do
  local i,d=unpack(q[head]) head+=1
  for _,j in ipairs(neighbors[i]) do
   local t=s.tiles[j] local l=t.land
   if l and not reached[j] and j~=u.i and not R.at(s,j) and (l~="Mountain" or tech.Climbing) and (l~="Water" or tech.Fishing) then
    reached[j]=true
    if d+1<range and l~="Mountain" and l~="Forest" then table.insert(q,{j,d+1}) end
   end
  end
 end
 return reached
end
function R.damage(a,d,cover,dist,bonus)
 local m,n=R.Units[a.name],R.Units[d.name]
 local def=n[3]+(bonus or 0)
 local x,y=m[2]*a.hp/m[1],def*d.hp/n[1]*cover
 local hit=math.round(x/(x+y)*m[2]*4.5)
 return hit,(hit<d.hp and dist<=n[5]) and math.round(y/(x+y)*def*4.5) or 0
end
function R.target(s,u,v)
 if not v or v.hp<=0 or u.hp<=0 or v.k==u.k or u.fired or s.teams[u.k].peace[v.k]>=s.turn then return false end
 local d=R.dist(u.i,v.i)
 if d>R.Units[u.name][5] then return false end
 local t=s.tiles[v.i]
 local cover=t.city and t.owner==v.k and 3 or (t.land=="Mountain" or t.land=="Forest") and 1.5 or 1
 return R.damage(u,v,cover,d,t.land=="Mountain" and s.teams[v.k].tech.Climbing and 1 or 0)
end
local function attack(s,u,v)
 local hit,ret=R.target(s,u,v)
 if not hit then return false end
 v.hp=math.max(0,v.hp-hit) u.hp=math.max(0,u.hp-ret) u.fired=true u.moved=true
 event(s,v.i,"⚔  -"..hit,"hit")
 if ret>0 then event(s,u.i,"-"..ret,"hit") end
 if v.hp==0 and R.Units[u.name][5]==1 then u.i=v.i reveal(s,u.k,u.i,2) end
 return true
end
local function move(s,u,j)
 if not R.moves(s,u)[j] then return false end
 u.i=j u.moved=true reveal(s,u.k,j,2)
 return true
end
local function ai(s,k)
 local p=s.teams[k]
 local function fight(u)
  for _,v in ipairs(s.units) do
   local h,r=R.target(s,u,v)
   if h and (h>=r or h>=v.hp) then return attack(s,u,v) end
  end
 end
 for _,u in ipairs(s.units) do if u.k==k and u.hp>0 and not fight(u) then
  local best,weight=nil,-math.huge
  for j in pairs(R.moves(s,u)) do
   local w=-R.dist(j,s.teams[1].home)*4
   for _,l in ipairs(neighbors[j]) do if not p.seen[l] then w+=1 end end
   if w>weight or w==weight and j<best then weight=w best=j end
  end
  if best then move(s,u,best) R.contact(s) fight(u) end
 end end
 if s.turn%2==1 then
  for tier=1,3 do for arm=0,4 do if research(s,k,arm*3+tier) then return end end end
 end
 train(s,k,p.tech.Archery and "Archer" or "Warrior",false)
end
local function finish(s)
 -- With one permanent city per tribe, defeating every rival army in the
 -- same round ends the campaign before opponents can recruit again.
 local opponents=false
 for _,u in ipairs(s.units) do if u.k~=1 and u.hp>0 then opponents=true break end end
 if not opponents then s.over=true return true end
 for k=2,4 do ai(s,k) R.contact(s) end
 for _,u in ipairs(s.units) do u.moved=false u.fired=false end
 for k,p in ipairs(s.teams) do
  local g,f=R.income(s,k)
  p.stars+=g p.food+=f
  local c=s.tiles[p.home].city
  if k==1 then event(s,p.home,"+"..g.." Stars   +"..f.." Food","income") end
  if p.food>0 then
   p.food-=1 c.pop+=1
   if c.pop>=c.level+1 then
    c.pop=0 c.level+=1
    if k==1 then s.reward=math.min(c.level,5) else p.stars+=3 end
   end
  end
 end
 if s.turn>=R.Tuning.turns then s.over=true s.reward=nil else s.turn+=1 end
 return true
end
local function action(s,op,a,b)
 local p=s.teams[1]
 if s.reward then
  if op~="Reward" then return false end
  local r=R.RewardOptions[s.reward][a]
  if not r then return false end
  if r[1]=="Guard" then
   if not train(s,1,"Guard",true) then return false end
  else p[r[1]]+=r[2] end
  event(s,p.home,"+"..r[2].." "..R.Labels[r[1]],"reward")
  s.reward=nil return true
 end
 if op=="End" then return finish(s)
 elseif op=="Research" then return research(s,1,a)
 elseif op=="Train" then return train(s,1,a,false)
 elseif op=="Build" and R.canBuild(s,a,b) then
  local t=R.Improvements[b]
  if p.tech[t[2]] and p.stars>=t[3] then p.stars-=t[3] s.tiles[a].build=b return true end
 elseif op=="Peace" and p.met[a] and p.tech.Strategy and p.peace[a]<s.turn then
  p.peace[a]=s.turn+2 s.teams[a].peace[1]=s.turn+2 return true
 elseif op=="Move" or op=="Attack" then
  local u=R.at(s,a)
  if u and u.k==1 and type(b)=="number" and p.seen[b] then
   if op=="Move" then return move(s,u,b) end
   return attack(s,u,R.at(s,b))
  end
 end
 return false
end
function R.apply(s,rev,op,a,b)
 if rev~=s.rev or s.over then return false end
 for _,v in pairs({a,b}) do
  if type(v)=="number" then if v%1~=0 or v<1 or v>N*N then return false end
  elseif type(v)~="string" or #v>32 then return false end
 end
 s.events={}
 if not action(s,op,a,b) then return false end
 R.contact(s) s.rev+=1 return true
end
function R.view(s)
 local p=s.teams[1]
 local out={tiles={},units={},teams={},turn=s.turn,rev=s.rev,reward=s.reward,over=s.over,events=s.events}
 for i,t in ipairs(s.tiles) do out.tiles[i]=p.seen[i] and t or {} end
 for _,u in ipairs(s.units) do if p.seen[u.i] and u.hp>0 then table.insert(out.units,u) end end
 for k,t in ipairs(s.teams) do
  local pub=k==1 and table.clone(p) or {name=(s.over or p.met[k]) and t.name or "Unknown tribe",color=(s.over or p.met[k]) and t.color or "8894AF",cities=t.cities}
  if k~=1 then pub.tech=p.met[k] and {Climbing=t.tech.Climbing,Navigation=t.tech.Navigation} or {} end
  pub.score=R.score(s,k)
  out.teams[k]=pub
 end
 return out
end
return R
