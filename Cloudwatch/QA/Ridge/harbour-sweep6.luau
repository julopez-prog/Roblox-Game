local g=require(game.ReplicatedStorage.SkyTerrain:Clone())
local rs=game.ReplicatedStorage
local report=Instance.new("Folder",game.ServerStorage)
report.Name="BiomeCheck"
task.spawn(function()
 local ok,e=pcall(function()
  local coverage=table.create(7,0)
  local count=0 local worst=0 local t=os.clock()
  for test=1,1000 do
   local opts={mapSize=({15,20,25,60})[test%4+1]}
   local style=math.floor(test/4)%4
   if style==1 then opts.seaLevel=.41 opts.moistureBias=.21
   elseif style==2 then opts.moistureBias=.29
   elseif style==3 then opts.islandShapeFalloff=4 opts.tempGradient=.85 end
   local ts=os.clock()
   local w=g.generateWorld(test,opts)
   worst=math.max(worst,os.clock()-ts)
   assert(#w.tiles==opts.mapSize^2 and #w.villages==g.presets[opts.mapSize].villages)
   local other=test%50<4 and g.generateWorld(test,opts)
   for i,tile in w.tiles do
    if other then
     for k,v in tile do assert(other.tiles[i][k]==v,"Non-repeatable "..test.." "..i.." "..k) end
    end
    coverage[tile.biomeId]+=1
   end
   count+=#w.tiles
   report:SetAttribute("Seeds",test)
   if test%2==0 then task.wait() end
  end
  report:SetAttribute("Biomes",table.concat(coverage,","))
  report:SetAttribute("Tiles",count) report:SetAttribute("Worst",worst) report:SetAttribute("Time",os.clock()-t)
 end)
 report:SetAttribute("Outcome",ok and "PASS" or tostring(e))
end)
return report.Name
