return function(M,G)
 local count=0
 local function check(label,v)
  assert(v,label)
  count+=1
 end
 local function act(s,op,k,id)
  return M.act(s,s.rev,1,op,k,id)
 end
 local s=M.new()
 local p=s.ports[237]
 local u=s.fleet[1]
 local f=s.navies[1]
 check("version",s.voyageVersion==2 and G.new().voyageVersion==nil)
 check("ports",p.owner==1 and s.ports[4].owner==2 and s.ports[116].owner==0 and s.ports[120].owner==0)
 check("income",M.income(s,1)==4 and M.income(s,2)==3)
 check("capacity",M.capacity(s,p)==3)
 check("Normal",s.navies[2].stars==7)
 check("Crazy",M.new("Crazy").navies[2].stars==13)
 local other=M.new()
 local wood,pearls={},{}
 for i,t in ipairs(s.tiles) do
  assert(other.tiles[i].resource==t.resource)
  if t.resource then
   assert(not t.rock and not t.reef and not G.at(s,i) and not t.owner and not s.ports[i])
   table.insert(t.resource=="Flotsam" and wood or pearls,i)
  end
 end
 check("salvage",#wood==12 and #pearls==6)
 check("stale",not M.act(s,-1,1,"Chart","Logbooks") and s.rev==0)
 check("ownership",not act(s,"Order",4,29))
 check("invalid",not act(s,"Order",1,1.25))
 check("full",not act(s,"Train",237,"Sloop"))
 check("hostile",not act(s,"Train",4,"Sloop"))
 check("locked",not act(s,"Chart","Pearl DivingXX"))
 check("prerequisite",not act(s,"Chart","Deep Salvage"))
 check("cost",M.cost(s,1,"Pearl Diving")==6)
 check("unaffordable",not act(s,"Chart","Pearl Diving") and f.stars==5)
 check("logbooks",act(s,"Chart","Logbooks") and f.stars==0 and s.rev==1)
 check("duplicate",not act(s,"Chart","Logbooks"))
 check("discount",M.cost(s,1,"Pearl Diving")==4)
 u.tile=116
 check("wait",not act(s,"Claim",1,116))
 u.start=116
 check("claim",act(s,"Claim",1,116) and u.spent and u.port==116 and s.ports[116].owner==1)
 check("price after claim",M.cost(s,1,"Pearl Diving")==6)
 check("settle",M.settle(s,s.rev) and f.stars==5 and s.turn==2 and not u.spent)
 check("home",not act(s,"Claim",1,116))
 check("locked class",not act(s,"Train",116,"Cutter"))
 check("new ship",act(s,"Train",116,"Sloop") and #s.fleet==7 and s.fleet[7].spent and s.fleet[7].tile~=116)
 check("second full",not act(s,"Train",116,"Sloop"))
 f.stars=100
 u.tile=wood[1]
 check("harvest",act(s,"Harvest",1,u.tile) and f.stars==98 and f.supply==1 and u.spent)
 u.spent=false
 check("depleted",not act(s,"Harvest",1,u.tile))
 u.tile=pearls[1]
 check("pearl lock",not act(s,"Harvest",1,u.tile))
 check("diving",act(s,"Chart","Pearl Diving"))
 check("pearl",act(s,"Harvest",1,u.tile))
 local port=s.ports[116]
 check("overflow",port.level==2 and port.progress==1)
 check("bad reward",not act(s,"Reward",116,"Sea Wall"))
 check("drydock",act(s,"Reward",116,"Drydock") and M.income(s,1)==7)
 check("reward once",not act(s,"Reward",116,"Prize Court"))
 check("deep",act(s,"Chart","Deep Salvage"))
 u.tile=wood[2] u.spent=false
 check("extra supply",act(s,"Harvest",1,u.tile) and port.level==3)
 check("wall",act(s,"Reward",116,"Sea Wall") and port.wall)
 check("muster",act(s,"Chart","Muster Rolls") and M.capacity(s,p)==4)
 check("survey",act(s,"Chart","Great Survey"))
 s.tiles[68].owner=1
 check("beacon income",M.income(s,1)==9)
 check("cutter",act(s,"Chart","Cutter Rig") and act(s,"Train",237,"Cutter") and s.fleet[8].move==4)
 check("hulls",act(s,"Chart","Reinforced Hull") and u.max==12 and s.fleet[8].max==10)
 check("repair full",not act(s,"Repair",2))
 s.fleet[2].hp=4
 check("repair",act(s,"Repair",2) and s.fleet[2].hp==6 and s.fleet[2].spent)
 check("spent",not act(s,"Repair",2))
 s=M.new()
 u=s.fleet[1] u.poison=true u.hp=5
 check("poison",act(s,"Repair",1) and s.fleet[1].hp==5 and not s.fleet[1].poison)
 s=M.new()
 u=s.fleet[1] u.class="Bombard" u.range=3 u.guard=0 u.power=4
 s.fleet[4].tile=132 s.fleet[5].tile=133
 check("range",M.options(s,1)[132]=="Fire" and not M.preview(s,1,133))
 s.navies[1].charts["Chain Shot"]=true
 local v=M.preview(s,1,132)
 check("ranged",v.counter==0 and v.splash[5]==math.floor(v.hit*.5+.5))
 s.navies[1].charts.Salvo=true
 local stronger=M.preview(s,1,132)
 check("salvo",stronger.splash[5]>v.splash[5])
 u.kills=2 u.hp=9
 check("splash",act(s,"Order",1,132) and s.fleet[5].hp<10)
 check("promotion",u.veteran and u.max==15 and u.hp==15)
 s=M.new()
 s.fleet[4].tile=164
 s.fleet[1].class="Cutter"
 check("cutter fire",act(s,"Order",1,164) and not s.fleet[1].spent)
 check("cutter escape",act(s,"Order",1,196) and s.fleet[1].spent)
 s=M.new()
 check("ledger",M.ledger(s,1).raw==180 and M.ledger(s,1).score==216)
 s.turn=30
 check("end",M.settle(s,0) and s.result=="Draw" and s.ledgers[1].score==216)
 check("locked result",not act(s,"Chart","Logbooks") and not M.settle(s,s.rev))
 s=M.new() s.turn=6 s.practice=false s.streak[1]=2 s.tiles[68].owner=1 s.tiles[136].owner=1
 check("sprint",M.settle(s,0) and s.result=="Victory")
 s=M.new("Hard","Coastal Battery")
 check("difficulty",M.ledger(s,1).score==252 and s.navies[2].stars==9)
 s.fleet[1].tile=236 s.fleet[4].tile=235
 local guarded=M.preview(s,4,236)
 s.navies[1].charts["Coastal Battery"]=nil
 check("coastal defense",guarded.hit<M.preview(s,4,236).hit)
 s.ports[237].wall=true
 check("wall defense",M.preview(s,4,236).hit==guarded.hit)
 s=M.new()
 s.turn=2 s.fleet[1].tile=8
 check("high tide",not M.options(s,1)[7])
 s.navies[1].charts["Reef Pilots"]=true
 check("pilots",M.options(s,1)[7]=="Sail")
 s=M.new()
 p=s.ports[237]
 p.level=4 p.progress=3 p.rewards={4}
 check("growth reward",act(s,"Reward",237,"Supply Growth") and p.level==5 and p.progress==1 and p.rewards[1]==5)
 check("flagship",act(s,"Reward",237,"Flagship") and s.fleet[7].hp==30 and s.fleet[7].range==2)
 check("super ship points",M.ledger(s,1).raw==410)
 p.rewards={6}
 check("park",act(s,"Reward",237,"Admiralty Park") and M.income(s,1)==8 and M.ledger(s,1).raw==660)
 s=M.new()
 s.fleet[4].tile=164 s.fleet[4].class="Bombard" s.fleet[4].guard=0
 check("no counter",M.preview(s,1,164).counter==0)
 s=M.new()
 s.navies[1].stars=100
 s.ports[237].level=4
 for _,name in {"Cutter Rig","Reinforced Hull","Frigate","Powder & Shot"} do assert(act(s,"Chart",name)) end
 check("frigate",act(s,"Train",237,"Frigate") and s.fleet[7].class=="Frigate" and s.fleet[7].max==14)
 check("bombard",act(s,"Train",237,"Bombard") and s.fleet[8].guard==0 and s.fleet[8].range==3)
 check("adjacent spawn",s.fleet[8].tile~=237 and s.fleet[8].tile~=221)
 s=M.new()
 for turn=1,30 do
  assert(s.turn==turn and M.settle(s,s.rev))
 end
 check("full income cycle",s.rev==30 and s.navies[1].stars==121 and s.result=="Draw")
 -- Regression scenarios exercise the original coral decision path independently.
 local function coral(tile)
  local a=G.new()
  a.fleet[5].hp=0 a.fleet[6].hp=0
  a.fleet[4].tile=tile a.fleet[4].start=tile
  return a
 end
 local a=coral(68) G.finish(a)
 check("AI lights",a.tiles[68].owner==2)
 a=coral(164) G.finish(a)
 check("AI fires",a.fleet[1].hp==5)
 a=coral(52) G.finish(a)
 check("AI sails",a.fleet[4].tile==68 and a.tiles[68].owner==0)
 a=coral(52) a.fleet[4].hp=0 G.finish(a)
 check("AI sunk",a.rev==1)
 a=coral(68) a.fleet[1].tile=84 G.finish(a)
 check("AI prioritizes capture",a.tiles[68].owner==2 and a.fleet[1].hp==10)
 a=coral(52) for _,id in {68,136,189} do a.tiles[id].owner=2 end G.finish(a)
 check("AI holds",a.fleet[4].tile==52)
 return count
end
