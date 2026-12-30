-- Pure edge cases. Run as Edit code in Studio, independent of player saves.
local R=require(game.ReplicatedStorage.Settlement)
local s=R.new()
local function doOrder(op)
 local before=s
 local req={op=op,id="qa"..s.revision,rev=s.revision}
 local nextState,receipt=R.order(s,req)
 assert(nextState,tostring(receipt))
 assert(before.revision==req.rev and nextState.revision==req.rev+1)
 local same,prev,duplicate=R.order(nextState,req)
 assert(same==nextState and prev.id==receipt.id and duplicate)
 s=nextState
end
local function reject(req)
 local bad,msg=R.order(s,req)
 assert(not bad and type(msg)=="string")
end
reject({op="Hire",rev=0,id="A",owner=12})
reject({op="Hire",rev=0,id="A",price=-9})
reject({op="Collect",rev=0,id="B"})
reject({op="Store",rev=0,id="B"})
reject({op="End",rev=0,id="B",wood=999})
reject({op="Gather",rev=0,id="B"})
local unknown=R.new()
unknown.schema=10
assert(not R.valid(unknown))
doOrder("Hire") doOrder("Gather") doOrder("End")
doOrder("Gather") doOrder("End")
assert(s.carried==2 and s.wood==8)
doOrder("Store") doOrder("End")
assert(s.carried==0 and s.wood==4 and s.store)
for _=1,70 do doOrder("End") end
assert(s.pit==12 and #s.receipts==64 and #s.log==36)
reject({op="Hire",rev=0,id="qa0"})
s=R.new()
doOrder("Salvage") doOrder("End")
assert(s.gold==12 and s.wood==4)
doOrder("Upgrade") doOrder("End")
assert(s.mine==2 and s.pit==8 and s.wood==0)
doOrder("Collect") doOrder("End")
assert(s.gold==8 and s.pit==10)
return "Pass | authority, bad schema, carryover, bounded receipts, replay, salvage and mine timing"
