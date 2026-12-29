return function(R)
 local total=0
 local function check(condition,why)
  assert(condition,why or "check "..(total+1)) total+=1
 end
 local s=R.new() local p=s.teams[1] local h=p.home local c=s.tiles[h].city
 local function act(...) return R.apply(s,s.rev,...) end
 check(#s.tiles==196 and #s.teams==4)
 check(#s.units==8 and R.count(s,h)==2)
 check(p.food==3 and p.stars==7)
 local g,f=R.income(s,1) check(g==2 and f==1)
 check(R.score(s,1)==545)
 local copy=R.view(s)
 check(#copy.units==2 and copy.teams[2].name=="Unknown tribe" and not next(copy.teams[2].tech))
 check(not copy.tiles[196].land and p.seen[h+3] and not p.seen[h+4])
 check(not act("Train","Warrior"))
 check(not act("Move",s.units[3].i,1))
 check(not act("Move",{},2) and not act("Move",0/0,2))
 check(not act("Reward",1))
 check(not act("Research",2))
 check(not R.apply(s,8,"Research",1))
 check(not act("Build",h-1,"Lumber Hut"))
 for i=1,3 do check(R.cost(p,i)==4+i) end
 p.cities=2
 for i=1,3 do check(R.cost(p,i)==4+2*i) end
 p.cities=1
 check(act("Research",1) and p.stars==2 and p.tech.Hunting==1)
 check(not act("Research",1) and not act("Research",2))
 check(R.score(s,1)==645)
 check(select(2,R.income(s,1))==2)
 check(act("End") and c.pop==1 and s.turn==2)
 check(act("Build",h-1,"Lumber Hut") and R.income(s,1)==3)
 check(not act("Build",h-1,"Lumber Hut"))
 check(act("End") and c.level==2 and c.pop==0 and s.reward==2)
 check(not act("End") and not act("Reward",3))
 local old=p.stars
 check(act("Reward",1) and p.stars==old+3 and not s.reward)
 check(not act("Reward",2))
 check(not act("Train","Guard") and not act("Train","Archer"))
 check(act("Train","Warrior") and p.stars==old+1 and R.at(s,h).moved)
 check(not act("Train","Warrior"))
 R.at(s,h).hp=0 check(R.count(s,h)==2)
 local a={hp=10,name="Warrior"} local d={hp=10,name="Warrior"}
 local x,y=R.damage(a,d,1,1) check(x==5 and y==5)
 x,y=R.damage(a,d,3,1) check(x==2 and y==7)
 x,y=R.damage(a,d,1.5,1) check(x==4 and y==5)
 a.name="Archer" x,y=R.damage(a,d,1,2) check(x==5 and y==0)
 d.hp=1 x,y=R.damage(a,d,1,1) check(x==8 and y==0)
 s=R.new() p=s.teams[1]
 local u=s.units[1] local j=u.i+1
 s.tiles[j].land="Mountain" check(not R.moves(s,u)[j])
 p.tech.Climbing=1 check(R.moves(s,u)[j])
 s.tiles[j].land="Water" check(not R.moves(s,u)[j])
 p.tech.Fishing=1 check(R.moves(s,u)[j])
 check(not act("Move",u.i,j+1) and not act("Move",u.i,h+14))
 check(act("Move",u.i,j) and p.seen[h+4] and not act("Move",j,h+1))
 check(act("End") and not u.moved)
 local v=s.units[3] v.i=j+1 v.hp=1
 old=p.stars R.contact(s)
 check(p.stars==old+15 and p.met[2])
 R.contact(s) check(p.stars==old+15 and R.view(s).teams[2].name=="Rainvale")
 s.tiles[j+1].land="Mountain" s.teams[2].tech.Climbing=1
 local snap=R.view(s)
 check(R.target(snap,R.at(snap,j),R.at(snap,j+1))==R.target(s,u,v))
 check(act("Attack",j,j+1) and u.i==j+1 and v.hp==0 and u.hp==10)
 check(not act("Attack",u.i,u.i))
 s=R.new() p=s.teams[1] p.stars=500
 for id=1,15 do check(act("Research",id),R.Techs[id][1]) end
 check(act("Build",h-14,"Mine"))
 check(act("Build",h+13,"Sawmill"))
 check(act("Build",h+1,"Farm") and act("Build",h-13,"Windmill"))
 check(R.income(s,1)==6)
 check(not act("Peace",2)) p.met[2]=true check(act("Peace",2))
 check(not act("Peace",2))
 s=R.new() u=s.units[1] u.name="Rider"
 for _,i in ipairs({u.i-13,u.i+1,u.i+15}) do s.tiles[i].land="Forest" end
 s.tiles[u.i+2].land="Field" check(not R.moves(s,u)[u.i+2])
 s.tiles[u.i+1].land="Field" check(R.moves(s,u)[u.i+2])
 local function campaign()
  s=R.new()
  for turn=1,30 do
   if s.reward then assert(act("Reward",2)) end
   assert(s.turn==turn and act("End"))
   local occupied={}
   for _,unit in ipairs(s.units) do if unit.hp>0 then
    assert(not occupied[unit.i]) occupied[unit.i]=true
   end end
  end
  return R.score(s,2)
 end
 local first=campaign()
 check(s.over and s.turn==30 and not act("End"))
 check(s.teams[1].met[2] and s.teams[1].met[3] and s.teams[1].met[4])
 check(first==campaign())
 s=R.new()
 for _,unit in ipairs(s.units) do if unit.k~=1 then unit.hp=0 end end
 check(act("End") and s.over and s.turn==1)
 return total
end
