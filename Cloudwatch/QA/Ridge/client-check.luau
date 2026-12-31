local g=game.Players.LocalPlayer.PlayerGui.Cloudmarch local clip={}
for _,v in g:GetDescendants() do if v:IsA("TextLabel") and not v.TextFits and v.Visible then
 local p=v.Parent while p~=g and p.Visible do p=p.Parent end if p==g then table.insert(clip,v.Name.."/"..v.Text) end
end end
local names={} for _,o in g.Card.Orders:GetChildren() do table.insert(names,o.Name) end
return {info=g:GetAttributes(),size=tostring(g.AbsoluteSize),arrow=g.MiraPointer.Visible,notice=g.Receipt.Text,title=g.Card.Heading.Text,line=g.Card.Instruction.Text,actions=table.concat(names," "),clipped=table.concat(clip," | ")}
