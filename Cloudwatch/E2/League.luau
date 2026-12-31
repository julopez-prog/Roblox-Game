-- The ordered index locates contenders. Only the settlement ledger changes rating.
local L={}
L.tiers={
 {"Driftwood",0,"D9AA72","Island pennant · no rating loss"},
 {"Bronze",400,"DE905B","+5% gold and wood at victory"},
 {"Slate",800,"B3CBD6","District and Harbor trim"},
 {"Sunbrass",1400,"FFCE63","+10% gold · gilded keep"},
 {"Prism",2000,"C597FF","Crystal beam and double trail"},
 {"Vanguard",2600,"92E3F0","Outpost crest · season crate"},
 {"Sovereign",3200,"FF8866","Global honors · animated banner"},
 {"Mythos",4000,"FFDC87","Top 500 · statue and reset award"},
}
function L.rank(score,rank)
 local i=7
 if score>=4000 and rank and rank>=1 and rank<=500 then return 8,"#"..rank end
 while score<L.tiers[i][2] do i-=1 end
 local a,b=L.tiers[i][2],L.tiers[i+1][2]
 return i,({"III","II","I"})[math.min(3,math.floor(3*(score-a)/(b-a))+1)]
end
function L.season() return math.floor(os.time()/7776000) end
function L.fresh(season)
 return {season=season,score=0,peak=1,wins=0,games=0,crates=0,laurels=0,gold=0,wood=0,ledger={}}
end
function L.refresh(old,season)
 if not old then return L.fresh(season) end
 -- Upgrade the retired balance exactly once in UpdateAsync.
 if old.stars~=nil then
  old.gold+=old.stars
  old.stars=nil
 end
 if old.season<season then
  if old.peak==8 then old.laurels+=1 end
  old.score=math.min(3200,math.floor(old.score*.75))
  old.season=season old.peak=L.rank(old.score) old.crated=false
 end
 return old
end
function L.settle(old,season,id,won,draw,loot)
 local p=L.refresh(old,season)
 if p.season~=season or table.find(p.ledger,id) then return p end
 table.insert(p.ledger,id)
 if #p.ledger>100 then table.remove(p.ledger,1) end
 local tier=L.rank(p.score)
 p.games+=1
 local delta=draw and 0 or won and 40 or tier==1 and 0 or -20
 p.score=math.max(0,p.score+delta)
 p.peak=math.max(p.peak,(L.rank(p.score)))
 if p.peak>=6 and not p.crated then p.crates+=1 p.crated=true end
 if won then
  p.wins+=1
  for _,k in {"gold","wood"} do
   local n=loot[k]
   local bonus=k=="gold" and tier>=4 and .1 or (tier>=2 and .05 or 0)
   p[k]+=n+math.floor(n*bonus+.5)
  end
 end
 return p
end
return L
