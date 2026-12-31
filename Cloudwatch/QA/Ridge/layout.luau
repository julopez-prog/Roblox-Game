local g=game.Players.LocalPlayer.PlayerGui.Cloudmarch
local results={}
for _,size in {Vector2.new(390,790),Vector2.new(720,390),Vector2.new(1024,760),Vector2.new(1366,768)} do
 g.Sky.Size=UDim2.fromOffset(size.X,size.Y)
 task.wait(.24)
 local t={}
 for _,v in g:GetDescendants() do
  if v:IsA("TextLabel") and v.Visible and not v.TextFits then
   local p=v.Parent
   while p~=g and p.Visible do p=p.Parent end
   if p==g then table.insert(t,v.Name.."/"..v.Text) end
  end
 end
 local gap=g.Tasks.AbsolutePosition.Y-g.World.AbsolutePosition.Y-g.World.AbsoluteSize.Y
 results[tostring(size)]={gap=gap,action=g.Card.Heading.Text,clipped=table.concat(t," | "),tasks=g.Tasks.Visible}
end
g.Sky.Size=UDim2.fromScale(1,1) task.wait(.25)
return results
