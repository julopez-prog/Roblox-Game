-- Isolated campaign migration check. Match the last pre-district map,
-- reject lookalikes, and never mutate the input table.
local rs=game.ReplicatedStorage
local G=require(rs.Watershed)
local m=G.get(2974)
local old={seed=2974,signature=941804126,keep=m.keep,flag=m.flag,profile=G.version,
 attempt=m.attempt,rot=m.rot,theme=m.theme,sites=m.stores[1],bridges=m.bridges}
local current=assert(G.upgrade(old))
assert(old.signature==941804126 and current.signature==m.signature and current~=old)
assert(G.upgrade(current)==current)
local fake=table.clone(old) fake.signature+=1 assert(not G.upgrade(fake))
fake=table.clone(old) fake.keep+=1 assert(not G.upgrade(fake))
return {migrated=true,source=old.signature,destination=m.signature,rejected=2}
