local Q={
 low={samples=4,trees=1,shadows=false,rays=false,dof=false,blur=false},
 medium={samples=6,trees=2,shadows=true,rays=true,dof=false,blur=false},
 high={samples=8,trees=3,shadows=true,rays=true,dof=true,blur=true},
}
function Q.choose(v)
 local side=math.min(v.X,v.Y)
 return side<520 and "low" or side<690 and "medium" or "high"
end
return table.freeze(Q)
