# Saffron build notes

This is E1 from the 150-page Tribes of Cloudmarch expansion guide, First settlement and pages 1–10, 137–139. R4 remains accessible in the menu. E2 is outside this change.

## Art and audio

* Blender 5.3.1 produced the forester (352 triangles), storehouse (576) and gate (208). Run Blender in background mode with --factory-startup --python forge.py, then run Blender with Saffron.blend and --python highlands.py. The second pass creates the terrain study in Saffron-Highlands.blend and Relief.json. These rebuild commands replace generated outputs, so save any custom variants elsewhere.
* Run python bake.py with zstandard installed to regenerate E1Atlas.luau. Keep the sibling Forge folder for R4 cloud input. Set the E1Atlas module to that output. Highlands converts Blender coordinates to Studio, keeps the zero pivots and uses simplified geometry if editable meshes cannot allocate.
* Seed 1755 fixes the tutorial locations. The river cuts a winding channel into a noise-shaped rim. Two thermal smoothing passes, bank depth, slope, moisture and baked exposure control the 6,668-triangle terrain. Higher ridges carry snow. The R4 billows now have rounded bases. The wind displayed at the pass also sets drift speed. A reduced detail fallback uses the old grid. This is one authored village with generated relief. Ocean simulation, vessel damage, changing regional climates and multiple playable biomes are outside E1.
* The **Roblox Game** Figma page **Cloudmarch | World and interface** contains **E1 / Saffron / First settlement** (node 24:19187). The source sheet is [Saffron.svg](Saffron.svg). Its six groups correspond to Palace, Hire, Gather, Crew, Store and Report in E1Client. The implementation adapts the labels and dimensions to the available width and uses R4/Tokens. It does not fetch Figma at runtime.
* The original March music plays under the village. Opening an alerted gate or the stand forecast brings in Tension. Court, Cistern, Quay and Glass follow local selection. Select, Reward, Hoof, Step, Gravel and Bloom follow interactions. The Studio test covered loaded assets, active gain, playhead progress and mute switches.

## Studio structure

Install Settlement, SaffronView, E1Atlas and E1Client as ModuleScripts in ReplicatedStorage. Keep E1Server as a Script in ServerScriptService and CloudClient as a LocalScript in StarterPlayerScripts. The supplied place already contains these. Preview.luau is edit-time setup. StudioChecks.luau is optional pure test code. Neither should run on player join.

The server uses the authenticated player and a single fixed site per order. The grove, haul route and roadside plot are fixed and open in this tutorial. E1 has one civilian job plus the free Palace crew. The warning at the pass uses illustrative forecasts. No other professions, army casualties or campaign turns are simulated here. Saving a standalone file does not publish it to Roblox.
