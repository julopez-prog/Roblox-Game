-- E2 price book. The server and every preview use the same quotes.
local B={}
B.resources={"gold","wood","stone","ore","diamonds","mythos","logiae"}
B.output={4,6,9,13}
B.caps={wood={8,24},stone={8,20},logiae={0,2},ore={12,30}}
B.studies={
 {"Tools","Tools",{gold=6},"","Unlocks Trade and Mechanization."},
 {"Trade","Trade",{gold=8},"Tools","Opens the Banking study."},
 {"Banking","Banking",{gold=12,diamonds=2},"Trade","Enables Dispatch research."},
 {"Lore","Lore",{gold=5},"","Begins the path to Bond."},
 {"Bond","Bond",{gold=6,diamonds=1},"Lore","Unlocks Deep resonance."},
 {"Resonance","Deep resonance",{diamonds=2,mythos=1},"Bond","A rare discovery. Spend the first Mythos or save it."},
 {"Prospect","Prospecting",{gold=4},"","Place gold works, hire a prospector and scout for Logiae."},
 {"Metallurgy","Minting",{gold=6},"Tools","Opens Power grid."},
 {"Power","Power grid",{gold=10},"Metallurgy","Powers an industrial workshop."},
 {"Drill","Drill",{gold=6},"","Adds 2 attack in Lantern Reach."},
 {"Engineering","Engineering",{gold=8},"Drill","Unlocks the Air defense study."},
 {"Air","Air defense",{gold=14},"Engineering","Completes the defensive branch."},
 {"Mechanization","Mechanization",{gold=12},"Tools","Requires a forge. Unlocks automation."},
 {"Automatic","Automatic mill",{gold=10},"Mechanization","Powered mills produce 3 wood."},
 {"Dispatch","Dispatch",{gold=8},"Banking","Also requires Mechanization. Larger 8-gold carts."},
 {"Coppice","Coppicing",{gold=4},"Tools","Adds 1 wood to each gathering trip."},
 {"Masonry","Masonry",{gold=4},"Tools","Adds 1 stone to local quarry trips."},
 {"Wind","Crosswinds",{gold=5},"Riding","New archers and falconers gain 1 range."},
 {"Mail","Scale mail",{gold=6},"Drill","New reinforcements arrive with 3 extra HP."},
 {"Granary","Granary",{gold=4},"","Grow one extra food per farm."},
 {"Kiln","Hot blast",{gold=5},"Metallurgy","Each ore mine produces one more ore."},
 {"Vault","Gilt vault",{gold=6},"Trade","Adds 1 pit gold per turn."},
 {"Charters","Charters",{gold=5},"Trade","First island conquests earn 3 extra gold."},
 {"Ballista","Ballista",{gold=7},"Drill","Adds 1 damage to every strike."},
 {"Bulwark","Bulwark",{gold=6},"Engineering","New defenses begin with 3 extra keep HP."},
 {"Mining","Mining",{gold=2},"","Place a quarry. Send a stonecutter to an outcrop."},
 {"Geology","Geology",{gold=2},"","Place a diamond mine. Send a miner to a crystal."},
 {"Hunting","Hunting",{gold=2},"","Hunt a forest herd for 2 gold. Gain 1 citizen and 5 food."},
 {"Forestry","Forestry",{gold=2},"","Build woodcutters, hire a lumberjack and cut trees."},
 {"Riding","Riding",{gold=5},"","Unlocks Crosswinds for ranged troops."}
}
B.buildings={
 {"Store","Storehouse",{gold=4,wood=6},"Wood 24, stone 20 and 2 secure Logiae slots."},
 {"Forge","Forge",{wood=4,stone=3},"Hire a smith to convert ore into gold."},
 {"Ore","Ore mine",{wood=3,stone=2},"Mines 3 ore per turn. Build up to two."},
 {"Farm","Farm",{wood=2},"Fertile plots yield 2 food each."},
 {"Windmill","Windmill",{wood=4,stone=2},"Adds 1 food per adjacent farm, up to two."},
 {"Mill","Sawmill",{wood=4,stone=2},"Staff it for 2 wood plus adjacent huts."},
 {"Hut","Lumber hut",{wood=2},"Adds 1 wood to a neighboring sawmill."},
 {"Workshop","Workshop",{wood=8,stone=4},"Two stages. Partial work can be resumed."},
 {"Skyglass","Observatory",{diamonds=3,stone=4},"See an era warning one turn sooner."}
}
B.prices={
 Mine2={gold=8,wood=4},Mine3={gold=18,stone=4},Mine4={gold=36},
 Hall2={wood=12,stone=6},Hall3={stone=12,gold=6},Hall4={gold=32,diamonds=3},
 Hire={gold=4},Mason={gold=4},Smith={gold=6},Search={gold=2},Excavate={stone=6},
 Stabilize={stone=6,gold=2},Rail={logiae=2,gold=8},Recruit={gold=4},Shield={wood=2}
}
B.tech={} B.plan={}
for _,r in B.studies do B.tech[r[1]]=r end
for _,r in B.buildings do B.plan[r[1]]=r end
function B.limit(s,k)
 if not B.caps[k] then return math.huge end
 local extra=s.store and (s.storageLevel or 1)-1 or 0
 return B.caps[k][s.store and 2 or 1]+extra*B.caps[k][1]
end
function B.words(price)
 local out={}
 for _,k in B.resources do if (price[k] or 0)>0 then table.insert(out,price[k].." "..k) end end
 return #out==0 and "Free" or table.concat(out,", ")
end
function B.project(k)
 if B.plan[k] then return B.plan[k][2] end
 if k:match("^Hall%d") then return "Palace "..k:sub(-1) end
 if k:match("^Mine%d") then return "Gold mine "..k:sub(-1) end
 return ({Collect="Gold cart",Diamonds="Diamond cart",Search="Mythos search",Excavate="Excavation",Scout="Ridge survey",Stabilize="Vein supports",Extract="Logiae",Rail="Rail assembly"})[k] or k
end
function B.time(n)
 return n==1 and "1 turn" or n.." turns"
end
function B.short(s,price)
 local t={}
 for _,k in B.resources do
  if (price[k] or 0)>(s[k] or 0) then table.insert(t,(price[k]-s[k]).." "..(k=="diamonds" and "diamonds" or k)) end
 end
 if #t>0 then return "Short "..table.concat(t,", ") end
end
function B.change(s,price,f)
 for k,v in price do s[k]+=v*f end
end
function B.xy(n) return (n-1)%5+1,math.ceil(n/5) end
function B.fertile(n) return n==1 or n==3 or n==6 or n==8 or n==16 or n==18 end
function B.count(s,key)
 local n=0
 for _,b in s.plots do if b.kind==key and not b.frame then n+=1 end end
 return n
end
function B.near(s,key,neighbor)
 local total=0
 for _,b in s.plots do
  if b.kind==key and not b.frame then
   local x,y=B.xy(b.slot)
   for _,c in s.plots do
    local u,v=B.xy(c.slot)
    if c.kind==neighbor and math.abs(u-x)+math.abs(v-y)==1 then total+=1 end
   end
  end
 end
 return total
end
function B.at(s,n)
 for _,b in s.plots do if b.slot==n then return b end end
end
-- Twenty pads on four parallel service lanes. A central Palace court occupies lot 13.
-- Every south entrance reaches the road. The perimeter also has a west/east bypass.
function B.checkPlan(s,kind,n,r)
 local def=B.plan[kind]
 if not def or not n or not r or n%1~=0 or n<1 or n>20 or r%1~=0 or r<0 or r>3 then return "Invalid plot" end
 local x,y=B.xy(n)
 if n==13 then return "Occupied by the Palace" end
 if n>15 and s.hall==1 then return "Upgrade Palace to open the south yard" end
 if s.battle and s.battle.field and s.battle.field.reserved[tostring(n)] then return "A field structure occupies this plot" end
 if B.at(s,n) then return "Overlap with "..B.at(s,n).kind end
 for _,j in s.queues do if j.slot==n then return "Site already reserved" end end
 if r~=0 and not (r==1 and x==5 or r==3 and x==1) then return "Door blocked / rotate toward a road" end
 if kind=="Farm" and not B.fertile(n) then return "Poor soil / choose a green plot" end
 if s.battle and s.battle.sites then
  if (n==6 or n==10) and not (s.harvests and s.harvests[tostring(n)]) then return "Hunt the herd before building" end
  if kind=="Hut" then
   if not s.tech.Forestry then return "Study Forestry first" end
   if n~=6 and n~=7 and n~=10 and n~=12 then return "Select a woodland plot" end
   if not (s.harvests and s.harvests[tostring(n)]) then return "Harvest this forest first" end
  end
 end
 local cap=({Farm=4,Hut=3,Ore=2})[kind] or 1
 local count=B.count(s,kind)
 for _,j in s.queues do if j.kind==kind then count+=1 end end
 if count>=cap then return "Site limit reached" end
 if kind=="Workshop" and s.frame>0 then return "Resume the existing workshop frame" end
end
function B.free(s,kind)
 for n=1,20 do if not B.checkPlan(s,kind,n,0) then return n end end
 return 1
end
function B.neighborOutput(s)
 local farms=B.count(s,"Farm")
 return farms*(s.tech.Granary and 3 or 2)+math.min(2,B.near(s,"Windmill","Farm")),2+math.min(3,B.near(s,"Mill","Hut")),B.near(s,"Forge","Ore")>=2 and 4 or 2
end
B.works={"Aurum","Facet","Timber","Arc","Bore"}
B.trade={"Gold mine","Diamond mine","Woodcutter","Welder","Quarry"}
B.islands={"Saffron","Larkspur","Vesper","Highwater","Sunfell","Cloudbreak"}
B.sky={"Clear wind · stock timber","Embers · empty the pit before turn 5","Rain · +1 food each turn","Frost · stone trips take 1 extra turn","Aurora · shield also restores 1 HP"}
B.yields={"More gold each turn","Extract +1 diamond per shift","Deliver +1 wood per trip","Smelt one extra pair of ore","Deliver +1 stone per trip"}
function B.tier(s,i)
 if i==1 then return math.min(3,s.mine) end
 return (s.works and s.works[B.works[i]]) or 1
end
function B.price(s,i)
 return B.tier(s,i)==1 and {gold=5,wood=2} or {gold=9,stone=3}
end
function B.load(s)
 return 3+B.tier(s,3)+(s.tech.Coppice and 1 or 0)
end
function B.smelting(s)
 local _,_,q=B.neighborOutput(s)
 return q+(B.tier(s,4)-1)*2
end
function B.harvest(s,level)
 local base=B.output[level or s.mine]+(s.tech.Vault and 1 or 0)
 return math.floor(base*(10+math.min(5,s.ascents or 0))/10+.5)
end
function B.industry(s)
 local k=0
 for i=1,5 do k+=B.tier(s,i)-1 end
 return k
end
function B.wind(s) return s.era==4 and 1 or 0 end
-- One record for both the field emblem and the cabinet. Do not consult unseen units.
function B.discoveries(s)
 local b=s.book or {}
 local seen={}
 for i=1,5 do
  local held=(s.crowns or 0)>=i or b["Island"..i]==true
  seen[i]=held
  seen[i+5]=held or b["Boss"..i]==true
 end
 for i,k in {"Store","Workshop","Forge","Skyglass"} do seen[i+10]=B.count(s,k)>0 or b[k]==true end
 seen[15]=s.found or b.Mythos==true
 seen[16]=s.rail or b.Rail==true
 local n=0 for j=1,16 do if seen[j] then n+=1 end end
 return n,seen
end
return B
