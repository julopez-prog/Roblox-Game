# Cloudmarch · Research and field orders

[Open the place](../../Cloudwatch.rbxl) · [Five Studio runs](studio.json) · [Binary audit](binary.json) · [Map sweep](sweep.json) · [How to play](../../README.md)

## Studio run log

Each Play session started from Edit in the connected Cloudmarch Studio place. The isolated Cloudmarch_E2_Checks DataStore used a fresh trial prefix and map seed 9. Server reads bypassed the cache. The next launch reloaded each saved revision. No production player key was used. The trial attributes were removed before saving.

| Play | Start → end revision | Observed outcome |
|---|---|---|
| 1 | 0 → 6 | Opted in on test profile, studied Forestry, placed woodcutters, hired, walked two tiles and cut wood. Stores changed from 2 to 6. |
| 2 | 6 → 10 | Captured the beacon, collected 5 food, placed a base, opened the archer card and trained for 4 gold. |
| 3 | 10 → 15 | Placed an outpost. Checked the living roster and 5 spaces. Ordered the gold cart, built a wall and upgraded it to level 2. |
| 4 | 15 → 26 | Read the saved level 2 edge, upgraded to level 3, used shields and won the first defense. |
| 5 | 26 → 27 | Reloaded the victory, advanced to island 2, verified crown, retained Forestry and new field state. |

[Orders](Screens/OrdersFinal.jpg) · [Wheel](Screens/TreeFinal.jpg) · [Narrow screen](Screens/ResearchCircle.jpg) · [Worker](Screens/CrewField.jpg) · [Army](Screens/TrainCards.jpg) · [Outpost](Screens/OutpostAlive.jpg) · [Upgraded wall](Screens/WallThree.jpg) · [Victory](Screens/FieldVictory.jpg) · [Island two](Screens/IslandTwo.jpg)

## Coverage and limits

- Each Studio run also ran [field-tests.luau](field-tests.luau) on the server. It checked 327 orders with duplicate receipts, locked and invalid actions, 30 studies, five trades, gold and gem training for six troops, population, worker refresh, attack sight, wall breaches and upgrades, friendly and lost posts, and 12 sites taken, destroyed and recovered. [features.luau](features.luau) isolates the previous economy for compatibility checks. The legacy tests bypass field initialization only in their test fixtures.
- No character spawned in the five sampled sessions. The health interface stayed off. In a separate local session, the camera recovered after a scene interruption. All 21 damaged model variants passed the fire and reduced motion checks. The local audio probe observed 6,291 frames in 105 seconds, two music loops, zero missing scenes, stops or stalls, and 71 loaded audio players. This measures local playback. Public audio IDs still need a separate release step.
- [The map runner](check.mjs) verified 1,000 distinct seeds, 20,000 district slots and four defended bridge configurations per map. No fallback maps or passive wins occurred. [The campaign runner](progress.mjs) checked ten five-island campaigns. These are automated rules checks. The five Studio runs exercised the table above, with additional server fixtures for cases such as the gem fallback.
- The [Blender file](../../E2/Ridge/Frontier.blend) includes new lodges, bases and outposts with damaged variants. The [local Figma kit](../../Interface/README.md) was tested with its offline importer mock. The release uses Roblox controls and the same models in Studio. No online Figma file was changed.
- The audit compares 20 Studio source fingerprints before and after testing and reads all executable sources directly from the saved place. Earlier evidence is available in commit `33fee04`.

## Reproduce the automated checks

Run from the repository root with Node, the locked dependencies, Python, FFmpeg and ffprobe available.

```powershell
npm ci
node Cloudwatch/QA/Ridge/check.mjs
node Cloudwatch/QA/Ridge/progress.mjs
node Cloudwatch/QA/Redesign/input.mjs
node Cloudwatch/Interface/check.cjs
uv run --with zstandard --with pillow python Cloudwatch/QA/Ridge/verify.py
```

The Python check inspects the saved place, compares code and mesh data, decodes the audio files and checks the recorded play sessions. It does not launch Studio. The standalone file uses session storage. Connected Studio saves and public player saves have different scopes. Local Studio sound files still require Roblox asset IDs for public deployment.
