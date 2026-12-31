# Ridgeline · Art direction archive

The notes below describe the initial Ridgeline release. For the current research, worker, defense and farm rules, see the [field trades guide](README.md) and [Studio test record](QA/Ridge/README.md).

# Ridgeline • Island 1 production guide

The player defends a sky keep and grows the village that supplies it. Every confirmed order spends from one campaign. The camera must preserve visible terrain while the player selects land, opens orders or zooms.

[Studio capture](QA/Ridge/Screens/OneField.jpg) · [Blender render](E2/Ridge/Ridge.png) · [Editable local interface](Interface/README.md) · [Studio evidence](QA/Ridge/README.md)

## Screenshot review

| Previous view | Current implementation | Further art and verification |
|---|---|---|
| Small board in empty space, risk of a blank island | RangeStage hosts client geometry in Workspace. The real camera projects the 3D pins. Camera replacement and viewport size changes reapply framing. The previous sector set stays until the replacement is ready. The scene retains its white cloud belt. | Exercise GPU memory pressure on a physical phone. A frame with scene geometry is not proof that every pixel was visible. |
| Both Center and Village | Buildings and roads use one battlefield. Select a site or tap Orders. Map → Return to keep focuses the keep. | The keyboard and gamepad retain camera reset commands. |
| Orange pillars | Three irregular ridges per Alpine cluster, broad rock base, mid-level strata, slope-driven snow, scree and firs | No geological simulation or texture-baked runoff streaks. |
| Empty orange and mint squares | Octagonal corners on a square footprint, exposed bands, relief, stones, grass and blooms on revealed campaign ground | The district planning grid and legacy scenarios retain simpler geometry. |
| Solid water blocks | Four edge tones, ripples, bright foam marks and a glass surface around bridge approaches | Depth uses authored color bands. There is no real-time fluid simulation, screen-space refraction or streamed normal map. |
| Bright unsupported crystals | Eight angled mineral shards set into seven dark host stones | The bright edges are authored colors. Blender materials do not transfer through the geometry table. |
| Floating pills and crowded controls | Bronze fasteners, graded borders, dark instrument faces, health marks, leader lines and an eight-step objective strip. Site cards appear on selection. | Narrow views abbreviate units and reserve the primary counters. The order list is the alternative when a badge cannot fit. |

## Terrain recipe and visual budget

Use a 4-stud center pitch. The relief mesh spans 3.84 studs. The upper lip has radius 1.96, extending to 1.996 below. Clip corners at 91% of half-width, giving a 0.176-stud chamfer along each edge. Stack six exposed rock and soil intervals from −2.94 to −0.02. Sample 11 × 11 points with four Perlin octaves at half amplitude and double frequency. Warp the local coordinates with the low-frequency field. Cut a sinuous channel 0.044 deep, then run three thermal passes, moving 33% of a height difference above 0.071 to the lowest cardinal neighbor. This is a baked erosion approximation. Scale water relief by 0.47. Terrain elevation steps are 0.35 studs. Bridges sit 0.29 above wet anchors.

Use 13 points per ridge ring. The seven ring heights are 0, 24, 51, 56, 78, 86 and 100 percent of crest elevation. Frost covers faces above normalized height 0.85 minus 0.16 times the upward normal. Rock color also varies by stratum. The map rotates mesh variants by right angles, preserving snap points.

### Scatter counts per 4 × 4 tile

The first two columns describe the kit. The last column is a close-up target for the next material pass, separate from shipped geometry. Dry tiles sample 24 candidates outside a protected 0.74-stud center. An occupied site suppresses extra tree clusters.

| Terrain | Baked and procedural distribution | Close-up target |
|---|---|---|
| Meadow | Up to 8 small stones and 16 four-blade tufts, up to 4 pale flowers | 2 shrubs, 1 root pair, 2 additional moss patches |
| Dry highland | Same 24 candidates with ochre grass and slate fragments | 4 pebble fans, 1 dry branch, 2 ruts |
| Forest | Forestbank adds 10 conifers and 17 stones to a land tile | 2 fallen logs, 3 roots, 5 shrubs |
| Alpine cliff | 3 crags, 17 scree stones and 5 conifers | 3 exposed seams and 2 melt streaks |
| Mineral vein | 7 host rocks, 8 crystals, 17 small rocks and 5 trees | 2 fissure decals, 3 ore chips |
| Shallows | 22 bright marks and 4 ripple bars on each visible wet cell | 4 contact foam patches, 2 driftwood pieces |
| Wetland | Land scatter in marsh tones with occasional Forestbank | 5 rushes, 2 roots and 2 wet banks |

The simulation covers 64 × 64 cells. Render revealed cells in 8 × 8 sectors and update changed cell signatures. The lighter setting halves the 32 perimeter mist placements and omits drifting ripples and weather. Target budgets for future LOD authoring are 1,600 triangles per ground tile, 2,500 per ridge group, 2,500 per focused building and 600 per distant silhouette. The measured counts for this package are in [binary.json](QA/Ridge/binary.json). There is no automatic distance decimator in this release.

### Blender material specification

These are look-development targets for a texture bake. The source scene uses procedural noise into bump at strength 0.19 and distance 0.025, scale 12 for metals and 28 otherwise. Its shared metal preset has roughness 0.29 and metalness 0.76. Nonmetals use 0.79 roughness except for select polished accents at 0.15. The Roblox atlas contains face colors, vertices and triangles. It does not embed those shader nodes or the following texture maps.

| Surface | sRGB base | Roughness | Metalness | Normal strength | Height and wear mask in local studs |
|---|---|---|---|---|---|
| Wet river stone | #384951 | 0.18–0.34 | 0 | 0.32 | 0.018 pits, fade wetness 0.24 above line |
| Dry ochre soil | #BC8D58 | 0.76–0.94 | 0 | 0.42 | 0.044 runoff, rough grit on crowns |
| Mossy slate | #596069 | 0.54–0.88 | 0 | 0.34 | 0.026 strata, moss on sheltered upward faces |
| Industrial steel | #414F5B | 0.22–0.43 | 0.85–1 | 0.13 | 0.003 scratches along rolling direction |
| Aged timber | #82543D | 0.55–0.82 | 0 | 0.22 | 0.011 lengthwise grooves, raised end grain |
| Oxidized bronze | #BB7847 | 0.28–0.67 | 0.12–0.95 | 0.17 | 0.006 patina in recesses, exposed metal along edges |
| Quartz in basalt | #76E4ED and #343D48 | 0.08–0.18 and 0.72–0.91 | 0 | 0.04 and 0.35 | 0.002 facets and 0.029 host fractures |

## Five production lines

Open **Orders → Develop → Production**. Select a trade to inspect its current output and quote its next upgrade. The models are distinct baked meshes at all 15 levels. A single plot remains reserved per site to avoid moving adjacent structures. The art scales vertically and adds machinery within that footprint.

| Structure | Level 1 | Level 2 | Level 3 | Active cue and transition |
|---|---|---|---|---|
| Aurum • gold | Timber lintel, ore cart, lantern, 4 gold per shift | Masonry, brass hoist, 6 gold | Twin tracks and hot stacks, 9 gold | Aurum1–3, gold burst and 530 ms spring |
| Facet • diamond | Basalt, ladder and blue crystals, 1 diamond after excavation | Steel lift and cylinders, 2 diamonds | Faceted canopy, spire and second cart, 3 diamonds | Facet1–3, crystalline pulse and ring |
| Timber • wood | Lean-to, logs and axe, 4 wood | Red roof, wheel and crane, 5 wood | Braced mill and tall stacks, 6 wood | Timber1–3, wood impact, dust and spring |
| Arc • metal | Furnace, anvil and awning, 2 metal | Steel roof, gantry and cylinders, 4 metal | Twin exhausts and foundry detail, 6 metal | Arc1–3, hiss and gold burst |
| Bore • stone | Open cut, wedges and cart, 3 stone | Hoist and steel supports, 4 stone | Twin rails and mechanized rig, 5 stone | Bore1–3, impact and perimeter pulse |

Values precede research, adjacency, storage and ascent bonuses. The diamond bin holds three. Mine II costs 8 gold and 4 wood. Mine III costs 18 gold and 4 stone. The existing Mine IV produces 13 and reuses the level 3 exterior. Other lines cost 5 gold plus 2 wood, then 9 gold plus 3 stone. Each needs its trade unlocked. Quoted costs are validated again on the server.

The current industrial effects use a common upgrade burst plus dedicated sounds. Moving saw blades, independent laser and welder rigs, local heat haze, hydraulic hoses and true spray simulation remain art targets. No additional income is granted by the visuals.

## Motion and the six-second opening

On an untouched campaign, the client starts the timeline once controls are available. A command or **Skip intro** settles the camera. Resume, reduced motion and skipped guidance bypass the opening. The cue is eligible on the next render update when hints are enabled.

| Window | Camera and stage | Sound |
|---|---|---|
| 0–1,500 ms | Begin at about 1.55 times normal distance and 43° off axis. Ease toward the keep. No input lock. | Gust and a quiet Bloom over the music transport |
| 1,500–3,500 ms | Height offset starts at −1.16 studs. Stagger from 1,380 to 2,850 ms by cell position with 670 ms Back Out recovery. | Four soft Step taps approximately 570 ms apart |
| 3,500–5,000 ms | Spring the fort, timber yard, mineral site and gold mine 240 ms apart. Brightness peaks at 4,800 ms. | Keep the base layer playing during the reveal |
| 5,000–6,000 ms | Finish the orbit. Restore every cached cell pivot, clear brightness, release the guide suppression and remove Skip. | Reveal chime at settlement |

### Event direction

Times are client targets. No hit stop pauses server simulation. Basic board units are rigid assemblies. They use the Blender-sampled curve. Separate mounted and boss timing is available when those actors are present. Campaign defeat affects the keep, not a permanently deleted tribe.

| Event | Duration | Motion or rig | Curve | Effect | Camera | Audio | Cleanup |
|---|---:|---|---|---|---|---|---|
| Foot soldier falls | 650 ms | 46 ms anticipation then tip and sink | 37 Blender samples, shrink after 72% | 8 dust chips and HP delta | 240 ms impulse | Gravel | Remove actor at end |
| Mounted fall | 790 ms | 75 ms hold, heavier drop | Same curve stretched | Dust | Same impulse | Hoof | Transient actor only |
| Boss falls | 960 ms | Hold 120 ms, then stagger | Sampled fall, final shrink | 4-edge shock ring | Same impulse | Ruin | Release edges after 570 ms |
| Nonlethal hit | 220 ms flash | Preserve live pose | Fade highlight | Damage label lasts 860 ms | Damped kick up to 0.12 stud | Impact when applicable | Destroy highlight by 250 ms |
| Unit or builder moves | About 275 / 660 ms | Walk in from previous cell or work route | Sine hop / Quad Out | Golden delivery chevrons | Hold pan | Step or order receipt | Stop on actor replacement |
| Structure placed | 530 ms | Show scaffold during queued work, scale completed structure | Back Out from 1.8% to full size | Gold motes and 570 ms footprint | Stable | Gravel | Existing model remains |
| Upgrade | 530 ms | Replace level shell and preserve plot anchor | Back Out | Up to 18 motes | Stable | Trade and tier sample | Remove prior pieces after replacement |
| City grows or Mythos found | 530–1,650 ms | Fort pulse or search receipt | Back Out and Quad label lift | Warm burst and square ring | Stable | Reveal | Return motes in 410–665 ms |
| Keep destroyed | 920 ms plus 2,000 ms receipt | Drop 1.1 studs and roll 0.24 rad | Quad Out | Rubble spray | Damage impulse | Ruin | No deletion from saved village |
| Rival eliminated, island secured | 2,100 ms | Final enemy fall when killed, banner on any victory | Quad lift | 20 warm motes and outline | Preserve the victory view | Bloom and Sky layer | Retire banner at end |
| Beacon captured | 570–740 ms | Raise a pennant | Quad ring, adjacent rings after 170 ms | Gold flash, short seam wave | Stable | Latch | Return pooled edges |

The 36-piece pool caps each burst at 24 pieces or five with fewer details. The pool can drop decoration when exhausted. It never drops an order. Motion reduction keeps state changes and receipts. Dedicated tribe-wide destruction, a slow-motion world clock, physical ragdolls and a spread across every border are not gameplay mechanics in this version.

### Implementation notes

The complete client is [EventFXService.luau](E2/EventFXService.luau). [E2Server](E2/E2Server.server.luau) fires PlayWorldFX only after an accepted change. Store the committed before/after pair by revision until both signals have arrived. Ignore duplicate receipts. These excerpts illustrate the contract.

```luau
-- Single client subscription. join consumes one matched revision.
bind(rs.PlayWorldFX.OnClientEvent, function(revision, action)
    received[revision] = action
    join(revision)
end)

-- The original scale belongs to the model. Keep the root above zero scale.
local function springPopStructure(model)
    local base = model:GetScale()
    animate(0.53, function(t)
        if not model.Parent then return false end
        local u = tween:GetValue(t, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        model:ScaleTo(base * math.max(0.018, u))
    end)
end

-- Reuse one burst chip. The actual service also moves and spins it.
local function emit(pool)
    local chip = table.remove(pool)
    if not chip then return end
    animate(0.58, function(t)
        if not chip.Parent then return false end
        chip.Transparency = t*t
        if t == 1 then table.insert(pool, chip) end
    end)
end

-- Only use an approved animation on a compatible rig.
local function prepare(animator, clip)
    game:GetService("ContentProvider"):PreloadAsync({clip})
    local track = animator:LoadAnimation(clip)
    track.Priority = Enum.AnimationPriority.Action
    track:Play(0.12)
end
```

### Blender export checklist

1. Open [Ridge.blend](E2/Ridge/Ridge.blend). ReachActor contains HumanoidRootPart and UpperTorso. Inspect the six poses on frames 1, 5, 13, 23, 28 and 37 at 60 fps. Check anticipation, overshoot and landing in the Graph Editor.
2. Export the selected armature only. Bake every frame, disable simplification and leaf bones. The included [GuardFall.fbx](E2/Ridge/GuardFall.fbx) is an animation source, not a published asset ID.
3. Retain [Motion.json](E2/Ridge/Motion.json) for rigid pieces. When changing the source action, update the embedded samples in EventFXService and compare its array to this file before packaging. For a skinned rig verify bone naming and creator ownership first.
4. Use [build.py](E2/Ridge/build.py) only in a separate background Blender process. It resets that process to an empty scene. Rebuild the atlas with [bakeCampaign.py](E2/bakeCampaign.py). Review the mesh count and the source parity test before updating Studio.

## Sound and timing

Music and looped ambience use persistent AudioPlayer objects in SoundService. Moving between menus and the battlefield changes gain targets. The session clock supplies phase for a late-loading loop. Never stop a playing voice to fire a new short cue. A busy voice pool can skip a retrigger. Select and Step have four slots. Other ordinary cues use three. A level-specific sample gets one slot. Four small speed offsets vary repeat sounds. The order cooldowns are 60 ms for Select and 95 ms for other cues.

| Trigger | Layer or sample | Timing and gain |
|---|---|---|
| Explore | March and current district | March base 0.43, district changes after 380 ms |
| Threat | Tension, Rain, Heartbeat | Tension base 0.23, heartbeat every 1.36 s |
| Ceremony and victory | Sky plus continuing March | Sky 0.31, March at 48% of base. Bloom is a separate one-shot |
| Industrial upgrades | Tension tone and selected Aurum, Facet, Timber, Arc or Bore | Each of ten upgrade steps adds 0.036 to the minimum Tension mix. Selected work sounds recur after 4.45 s |
| Environment | Stream and Gust | Alternate every 8 s, scaled to 0.37 |
| Impact and payout | Impact or Reward | Duck score to 82% for 350 ms and ease back |

For a selected worksite, camera range scales the recurrent sample by 46 divided by distance in studs, clamped to 0.25–1.3. This is mix attenuation, not binaural positioning or an occlusion model. The score reuses the project's original parts. New Foley is generated by [yards.py](Audio/yards.py). Studio local audio requires the bundled installation. Public playback requires permissioned IDs on CloudAudio. No copyrighted recordings were fetched.
