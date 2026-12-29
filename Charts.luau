local C={}
C.branches={
 {"Salvage Rights","Pearl Diving","Deep Salvage"},
 {"Cutter Rig","Reinforced Hull","Frigate"},
 {"Powder & Shot","Chain Shot","Salvo"},
 {"Coastal Battery","Reef Pilots","Iron Hulls"},
 {"Logbooks","Muster Rolls","Great Survey"},
}
C.nodes={}
for _,branch in ipairs(C.branches) do
 for tier,name in ipairs(branch) do
  C.nodes[name]={tier=tier,requires=branch[tier-1]}
 end
end
C.ships={
 Sloop={cost=2,hp=10,power=2,guard=2,move=3,range=1},
 Cutter={cost=4,hp=8,power=2,guard=1,move=4,range=1,requires="Cutter Rig"},
 Bombard={cost=8,hp=10,power=4,guard=0,move=2,range=3,requires="Powder & Shot"},
 Frigate={cost=7,hp=14,power=3,guard=2,move=3,range=1,requires="Frigate"},
 Flagship={hp=30,power=4,guard=4,move=2,range=2},
}
C.rewards={
 [2]={"Drydock","Prize Court"},[3]={"Sea Wall","Salvage Grant"},
 [4]={"Supply Growth","Admiralty Grant"},[5]={"Admiralty Park","Flagship"},
}
C.difficulty={Easy={100,0},Normal={120,2},Hard={140,4},Crazy={180,8}}
return table.freeze(C)
