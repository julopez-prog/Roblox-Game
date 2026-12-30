# Tribes of Cloudmarch · Crown Passage

[Open the place](Cloudwatch.rbxl) · [Studio tests](QA/Campaign/README.md) · [Local Figma kit](Interface/README.md) · [Blender scene](E2/Crown/Crown.blend) · [Model gallery](E2/Crown/Crown.png)

![Ember Steps with the newly recruited Pikeman](QA/Campaign/Screens/Ember.jpg)

## First turn

Open **Cloudwatch.rbxl** in Roblox Studio and press **F5**. Edit mode shows a display island. A fresh player starts with Captain Mira. A returning player resumes their saved world.

1. Select **Hire a lumberjack**, then **Hire for 4 gold**. Select **Gather wood** and **Confirm gathering**. You have 2 spendable wood and 4 due at turn end.
2. Optionally select the gold warrior, pick the **+4 gold** beacon and confirm. Each unit can move or attack once per turn. Use **Defense** to select a unit from a list.
3. Press **End turn**. Check the wood counter for 6 and the pit for 4 gold. **Collect pit gold** orders the cart. The payout reaches your treasury at the end of that turn.
4. Compare a storehouse, a mine upgrade and Drill, or wait. Hold your keep through turn 8 or defeat both rivals. **Defense** lets you call archers or spend 2 wood to protect the keep for a turn.

**More → Tech tree** opens research. **More → Compare plans** shows the cards. **Defense → First contact** reports forces in sight. Use the command list on smaller displays. Drag to pan, pinch or use +/− to zoom and choose **Center** to return. **E** focuses End and **Enter** activates the focused control.

**Menu → Settings** adjusts motion, contrast, guide and type size. **Hide** collapses orders. Use **Orders** to restore them. Capture the beacon by the end of round 5 or by round 4 on Ember Steps. Without it, siege fire drains five keep HP per round, even through a shield.

**Village** and **Battle** now spend the same supplies. **More → Campaign record** opens standards, weekly scores and the Codex. Ranked play is opt-in. **Island route** previews the five keeps. Advance from the victory card and call the new unit under **Defense**. At Crownfall, Ascend resets the village and preserves the standard with a starting bonus of up to five gold. Legacy Classic R4 is available from the main menu.

![The Sky Route in Studio](QA/Campaign/Screens/SkyRoute.jpg)

## Saves and sound

The standalone file displays **Session**. Its progress lasts until Stop. Use the cloud-connected Cloudmarch place in Studio with DataStore access for cross-session saves. One campaign key replaces split saves. An existing Saffron village takes priority over the old Reach save. Legacy data stays intact. Queued work can settle for up to eight hourly shifts away. No offline enemy turns.

The original music, effects and ambience are bundled in [Audio](Audio). If a Studio update removes them, run [SetupCloudwatch.ps1](SetupCloudwatch.ps1) on Windows while Studio is open. **Menu → Sound** switches the three groups independently. Public Roblox playback still needs authorized audio asset IDs.

![The finished forge and observatory in Saffron](QA/E2/E2-Finished.jpg)

---

## Earlier milestones

The following notes describe the controls and builds at their original milestones.

## Tribes of Cloudmarch · E1

[Open Cloudwatch.rbxl](Cloudwatch.rbxl) · [E1 playtest record](QA/E1/README.md) · [Control sheet](E1/Saffron.svg) · [Blender source](E1/Saffron.blend) · [Terrain](E1/Saffron-Highlands.blend)

![Sunward village at the start of turn four in Studio](QA/E1/E1-03.jpg)

## First settlement

Select **Play (F5)**. The Edit preview preserves the original cloud ring and Phoenix. In Play, Saffron opens on a river valley. Tap buildings or labels, drag to pan and use the wheel, pinch or zoom buttons. **Home** centers the view. **Menu → Classic R4** opens the earlier game for this play session. Restart Play to return to E1.

1. Tap **Palace → Hire → Hire for 4**. Select the **Grove**, confirm **Gather** and end turn one.
2. Select **Crew → Collect** and end turn two. Keep the lumberjack idle.
3. Choose **Build → Storehouse → Confirm**, then **Worker → Grove → Gather** and end turn three. The other project upgrades the mine. **East gate** previews stand and retreat. These forecasts do not start combat.
4. Reopen the connected Cloudmarch experience and choose **Resume**. The storehouse has room for 24 wood. **History** reopens receipts without applying them again.

### Saves and sound

The cloud-connected Studio place uses a separate Studio DataStore. The local file has no universe ID and displays **Session only**. Each confirmed order persists before the server acknowledges it. Save failures prompt a reload. A player record retains 64 recent receipts, 36 history entries and a monotonic revision. Older retries fail the revision check.

Local audio uses the bundled original Ogg files through CloudAudio. If Studio updates, run [SetupCloudwatch.ps1](SetupCloudwatch.ps1) with the new Studio version open to restore the local audio folder. Menu → Sound toggles music, ambience and effects. Public game audio needs authorized Roblox asset IDs. This build is a Studio save.

### Sources

[Settlement](E1/Settlement.luau) owns gold, wood, crew, carryover and construction. [E1Server](E1/E1Server.server.luau) validates each request again inside UpdateAsync. [E1Client](E1/E1Client.luau) and [SaffronView](E1/SaffronView.luau) bind Figma controls and Blender models to these receipts. See [the build notes](E1/README.md).

## Classic R4 reference



[Open the Studio place](Cloudwatch.rbxl) · [Studio test record](QA/R4-Verification.md) · [Figma prototype](https://www.figma.com/design/6uIkczmwCungiuv9m00y8s/Roblox-Game?node-id=21-2204) · [Blender project](R4/Cloudmarch-R4.blend)

![Sunward at Saffron, captured in Studio](R4/DesktopR4Title.jpg)

### Playing the Classic R4 option

1. Open **Cloudwatch.rbxl** from this folder. Saffron, the Phoenix and an electric Rider stand above the clouds in Edit mode. Press **F5** to start a player session. Studio's **Run** command skips the player.
2. Select **Menu → Main menu → Classic R4** and choose **New Game**. The name below the diorama cycles through four previews. You always command Sunward against Rainvale, Nightfin and Rosethorn.
3. Select the Warrior to the right of Saffron. Pick the blue destination one tile east. Five newly discovered tiles raise your score from 545 to 570. Drag empty space to pan. Use **Map** to change scale.
4. Open **Tech Tree** and research Riding for five stars. Use **Next Turn** to let your rivals act. Tap Saffron to train a Rider when you can afford it and the city tile is free. Tap an enemy in range to check the forecast before choosing whether to attack.
5. **Menu → Settings** controls motion, music, ambience and effects independently. **Resume Game** returns to the current server's match. Stopping Studio resets it.

## Local audio

The authoring installation already has the sounds. On another Windows machine, extract the complete kit, open the place and run `.\SetupCloudwatch.ps1` in PowerShell from this folder with Studio open. Start a fresh Play session. Run the installer again after Studio updates if needed. It checks the Ogg copies under the running Studio version's content/sounds/CloudmarchR4 and refuses to overwrite any different file.

Music, district loops and effects use local Studio paths. Public playback needs authorized Roblox audio asset IDs, updated routing and a test in the intended experience. No publish or audio upload is included.

## Source and scope

- [Studio opening](R4/StudioFront.jpg) uses persistent pieces. Play builds the [angled board](R4/DesktopR4.jpg) from the Blender triangles in [Atlas](R4/Atlas.luau). If runtime mesh allocation fails, the client uses simplified parts. The old naval previews are archived in ServerStorage.
- [Focus studies](R4/Studies-Focus.png), [Map studies](R4/Studies-Map.png), [troops](R4/Forces.png) and [buildings](R4/Works.png) document the art pass. [Figma frame IDs](R4/Figma.json) identify the 36 editable interface screens. See [tokens](R4/Tokens.luau) for live colors.
- [The supplied 100-page guide](Guide/Tribes-of-Cloudmarch.pdf) and [master prompt](Guide/Cloudmarch-Master-Prompt.md) describe the original baseline and roadmap. The R4 test record supersedes the older v2 verification. Mythology is a preview. Home guardians cannot fight. Field allies and their quest economy belong to R5.
- Edit this place directly in Studio. The older root build script produces a separate place. Use this folder's **CloudClient** and **CloudAudio**, plus **R4/Atlas**, **R4/Highlands** and **R4/Tokens**. Realm, RealmTests, CloudServer, CloudKit and Vista are in the repository root. Run the checks in the [test record](QA/R4-Verification.md) after saving.
