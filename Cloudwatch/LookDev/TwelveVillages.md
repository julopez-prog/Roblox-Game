# Cloudmarch • World sizes

## Play and scope

Choose **New game → Dominion** for AI or ranked PvP, or **New game → Sandbox** to set custom rules. Tap **Size** to cycle Tiny (15 × 15), Small (20 × 20), Medium (25 × 25) and Large (60 × 60). Match the same size on the same server to play PvP. Sandbox pairs identical custom rules. A coin flip assigns the first side, which defends its original Palace in Defend. Only Dominion PvP changes the league rating.

Tiny contains five villages, Small six and the two larger maps twelve each. A duel occupies two at the start. The others begin neutral. AI games support up to four other tribes. The same terrain continues beyond the camera. **Map** shows palace markers over explored terrain. Select a region to pan. A gold marker can mean neutral or unscouted. Blue is yours. Red is a discovered rival. Attack from an adjacent tile until the palace falls, then march a troop onto the ruins. An eliminated faction loses its army. At the conquest turn limit the most palaces wins, with a draw for a tie. Island campaign saves remain independent. A skirmish ends on exit or disconnect.

![Tiny Dominion](../QA/Ridge/Screens/GreyEdge.jpg)
![World survey](../QA/Ridge/Screens/WorldAtlas.jpg)

## Generator contract

[SkyTerrain.luau](../E2/SkyTerrain.luau) contains the running implementation. [Fronts.luau](../E2/Fronts.luau) owns troop movement, stockpiles and visibility. [AtlasDesk.luau](../E2/AtlasDesk.luau) reconstructs the visible slice. Store a generation version alongside a seed when archiving scenarios. Replays should use the same generator and Roblox noise implementation.

```luau
local terrain = require(game.ReplicatedStorage.SkyTerrain)
-- Full unsigned 64-bit seed. Preserve leading zeroes when writing JSON.
local world = terrain.generateWorld("c1017ede12345678", {
    mapSize = 25, islandShapeFalloff = 2.8, seaLevel = 0.32,
    elevationOctaves = 5, domainWarpStrength = 0.136,
    erosionIterations = 3, moistureBias = 0.04, tempGradient = 0.48,
    mineralRichness = 1, biomeContrast = 1.3,
})
-- Coordinates start at 0. Dense tile slots start at 1.
local i = world.villages[1]
local tile = world.tiles[i]
print(tile.biomeId, tile.elevation, tile.moisture, tile.slope,
    tile.resourceNode, tile.isBuildable, tile.riverFlowDir)
local reachable = terrain.validate(world)
print(reachable, #world.villages)
```

| Field | Default | Supported input and meaning |
|---|---:|---|
| worldSeed | 0000000000000001 | 16 hex characters representing 0 through 2⁶⁴−1. Integer shorthand below 2⁵³. The menu offers five presets and a random seed. |
| mapSize | 15 | Supports 15, 20, 25 and 60. |
| islandShapeFalloff | 2.8 | 2–5. Higher values widen the land shelf. |
| seaLevel | 0.32 | 0.22–0.41. Deep ocean starts 0.085 below sea level. |
| elevationOctaves | 5 | 2–7 whole layers, frequency ×2.07 and amplitude ×0.51 per octave |
| domainWarpStrength | 0.136 | 0–0.24 in normalized map coordinates |
| erosionIterations | 3 | 0–6 whole passes before drainage |
| moistureBias | 0.04 | −0.35 to +0.35, added to rainfall |
| tempGradient | 0.48 | 0–1 cooling from equator to pole |
| mineralRichness | 1 | 0–2 multiplier for stone, gold and diamond weights |
| biomeContrast | 1.3 | 0.5–2 wetness noise multiplier |

The two exact 32-bit halves feed the noise domain, with a rotated high word mixed into the low word for the private Random stream. Traversal is row-major. No wall clock, shared random draws or client frame times enter terrain generation. The lobby resolves random seed once on the server. Repeated worlds can still share localized variations.

## Pipeline

1. Warp the two normalized coordinates independently with Perlin noise. Subtract 0.44 times warped radius raised to the shape exponent. The initial border is submerged before the settlement pass. Classify deep water, shelf and land at separate thresholds.
2. Add fBm plus a squared ridge contribution. Route 22% of excess slope above 0.073 to the steepest neighbor per pass. Deposit 82% of the displaced height. Apply each pass as a delta buffer to avoid scan-direction erosion.
3. Flood from sea outlets through 513 height buckets. The first assigned receiver was already drained. Accumulate contributing tiles in reverse order. Carve channels above floor(0.42 × width), up to 0.095 deep. A pool of up to 22 glints follows visible water currents at a capped update rate. Low graphics and reduced motion disable the drift. River direction is a signed slot delta, ±1 or ±width. Zero denotes no outgoing modeled channel. A local village canal uses a southward delta. These are authored crossings superimposed on the drainage field. The runoff model approximates erosion and does not simulate fluid mass.
4. Derive moisture from 0.46 + bias + 0.65 × contrast × rainfall. Reduce by 0.74 times the positive obstruction four cells upwind. Add 0.24 near drainage. Cool by latitude and 1.47 times elevation above 0.44. Clamp to [0,1].
5. Classify in the priority order below, apply resource scatter, then reserve settlement approach tiles. Gameplay overrides win over biome art. The final walkability flood removes isolated pockets by converting them to shallows. Slopes describe the source surface before the settlement pass. A clear starter cell has zero slope.
6. Geometry uses 4-stud centers, rounded corners, a 3.92-stud top rim and 3.84-stud relief patch. Snap rendered heights to 0.19 studs. Blender bakes multi-frequency vertex relief, micro-scatter and strata into the tile. The runtime blend mask is the fraction of unlike cardinal neighbors. Apply 0.11 + 0.43 × mask to a biome-dependent transition tint while preserving the rim. For texture authoring, feather slope and moisture masks across the outer 0.36 studs and stop 0.04 studs before the bevel. The shipped meshes use vertex tint instead of a runtime splat shader.

## Biome matrix

Use the first matching row. H is elevation, S the sea level, M moisture, T temperature and Δ the greatest cardinal slope. W/S/G/D/F are weights out of 100 for wood, stone, gold, diamond and food at richness 1. The remaining mass leaves the cell open. Production is governed by village buildings. Scatter values describe full-detail art. Roughness values are PBR authoring targets.

| ID and biome | H and climate gate | Slope | Surface / roughness | Scatter per tile | W/S/G/D/F |
|---|---|---|---|---|---|
| 7 River estuary & shallows | H ≤ S or channel, also H ≤ S+0.052 with M > 0.46 | <0.13 for wet margin | Turquoise shoal 0.12–0.24, wet slate 0.24–0.36 | 0–1 reeds or bridge, 3 bank glints | 12/7/1/0/7 on land |
| 1 Alpine peaks & snowfield | H > 0.78 or H > 0.65 and T < 0.34 | any | Snow and scree 0.66–0.9 | One fractured ridge or vein cluster | 4/47/6/5/1 |
| 6 Mineral basalt basin | H > S+0.07, geology noise > 0.19, any M | <0.16 | Basalt 0.68–0.84, exposed crystal 0.12–0.24 | 0–1 lode or shale group | 2/29/13/26/0 |
| 5 Coastal desert & dunes | H < S+0.12, M ≤ 0.46 | any | Rippled sand 0.74–0.92 | 0–1 palm or gold grass | 7/12/4/1/2 |
| 4 Dry highland | H > 0.59, M < 0.47 or steep | >0.105 for moist slopes | Ochre layers 0.64–0.86 | 0–1 shale group or scrub | 4/52/9/2/2 |
| 2 Temperate pine grove | Remaining land with M > 0.54 | any remaining | Moss and needles 0.62–0.81 | One forest cluster on wood, incidental ground cover | 67/6/3/1/4 |
| 3 Grassland plains | Remaining land, M ≤ 0.54 | <0.15 for ordinary buildable cells | Soil and grass 0.72–0.9 | Baked tufts plus 0–1 resource group | 17/4/2/1/16 |

## Starter guarantees and structures

Opposite corners become the first two capitals. Tiny uses four corners and a central valley. Small uses a 3 × 2 layout. Medium and Large use 4 × 3. Compact pads occupy 5 × 5 squares. Large uses 7 × 7. Each pad reserves a flat 3 × 3 core. Local coordinates below face inward. The three key supplies are facilities on top of reserved resource cells. Terrain generation does not place a mountain over a mine. Dark contours leave room for campaign arrows. The strict Island 1 and 2 guide remains in the separate campaign.

| Offset from palace | Asset | Behavior |
|---|---|---|
| −2,0 | Timber1–3 | 2 wood × level |
| 0,−2 | Bore1–3 | 2 stone × level |
| 0,+2 | Aurum1–3 | 2 gold × level |
| −2,−2 | Facet1–3 | 1 diamond × level |
| −2,+2 | Arc1–3 | Mint, 1 gold × level |
| +2,0 | StoneSpan | Walkable crossing, separate from river cells |
| −1,+2 and +1,+2 | Market and TerraceFarm | 1 gold and 2 food |
| −1,−2 and +1,−2 | Granary and Barracks | 1 food and a recruitment point |
| −2,+1 and −2,−1 (Large +3,+1 and −3,+1) | Outpost and Haven2 | +4 adjacent healing and access to research |
| +2,+2 (Large +1,+3) | Wharf | 1 gold |

Automatic collection fills stores at round start and refills them after spending. A red background indicates full storage. Producers hold up to four turns of surplus. Level 2 costs 4 gold, 2 wood and 2 stone. Tools opens Masonry, which enables a second farm, an additional outpost and most level 3 upgrades. Military bases require Drill then Engineering. Level 3 costs 8 gold, 4 wood, 4 stone and 1 diamond. Capture transfers the village and its facilities. This ruleset reuses the island meshes with a streamlined economy. Campaign worker routes and manual wall building remain campaign mechanics.

## Runtime and acceptance

- Stream by tile window. Retain overlapping tiles. Queue nearest cells first, yield every 16 creations and cap cached scatter at 16 clones per model. The coarse public survey contains biome classes only. The server omits undiscovered troops, owners and stock. A terrain update uses four printable bytes per square. At 60² that is 14,400 bytes plus entity data. Idle polling returns a revision acknowledgement.
- Target 16.67 ms per frame. The previous build’s 84² clear-weather desktop Studio sample measured 240 frames with 60.04 FPS mean and 18.01 ms p95. This sample excludes initial mesh creation. Mobile and console hardware remain unmeasured. Low graphics limits zoom and scatter.
- [Generation sweep](../QA/Ridge/harbour-sweep6.luau) ran 1,000 seeds across four sizes, 1,212,500 cells. Check all village sites for reachability, a flat unoccupied 3 × 3 core, the three supplies and a bridge within two orthogonal steps. Four seeds per fifty also regenerated and compared all tile fields. All seven biomes appeared in the aggregate.
- [Rule checks](../QA/Ridge/harbour-rules6.luau) cover 396 assertions, including 40 upgrades, village transfer, hidden information, defense and ranking boundaries. See [Studio evidence](../QA/Ridge/Guide.json) for the tests and isolated DataStore probe. [Prior build](../QA/Ridge/Harbour.json) includes a two-client duel.
