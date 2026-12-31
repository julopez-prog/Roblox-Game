local g=game.Players.LocalPlayer.PlayerGui.Cloudmarch local clip={}
for _,v in g:GetDescendants() do if v:IsA("TextLabel") and not v.TextFits and v.Visible then
 local p=v.Parent while p~=g and p.Visible do p=p.Parent end if p==g then table.insert(clip,v.Name.."/"..v.Text) end
end end
local names={} for _,o in g.Card.Orders:GetChildren() do table.insert(names,o.Name) end
local k=g:GetAttribute("LessonTarget")
local o=k and (k:match("^Pin") and g.Targets:FindFirstChild(k) or k=="End" and g.Card.End or k=="Back" and g.Card.Back or g.Card.Orders:FindFirstChild(k) or g.Observatory:FindFirstChild(k,true))
local dest=o local path={}
local available=o~=nil
while o and o~=g do
 if o:IsA("GuiObject") then
  if not o.Visible then available=false end
 end
 table.insert(path,1,o.Name)
 o=o.Parent
end
local function center(t) return t.AbsolutePosition+t.AbsoluteSize*.5 end
local ar=g.MiraPointer local d=dest and center(dest)
local aim=dest and (center(ar)-d).Magnitude
return {gap=aim and math.floor(aim),pos=d and tostring(d),to=tostring(center(ar)),path=table.concat(path,"."),available=available,turn=g.Treasury.Turn.Text,info=g:GetAttributes(),size=tostring(g.AbsoluteSize),arrow=g.MiraPointer.Visible,notice=g.Receipt.Text,title=g.Card.Heading.Text,line=g.Card.Instruction.Text,actions=table.concat(names," "),clipped=table.concat(clip," | ")}
