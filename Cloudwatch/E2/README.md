# E2 · Village economy and Lantern Reach

The [turn redesign](../QA/Redesign/README.md) updates the opening, new practice maps, controls, art and verification results. The sections below describe the original E2 economy and historical asset pass. See [current controls](../README.md) for the playable version.

The 150-page expansion guide defines the E2 acceptance tests on page 143. Pages 17–34 describe local production, storage, siting and research. Lantern Reach adds a guided practice campaign to the same economy. The older 100-page guide in the repository covers the original game.

## The two save slots

**Home** opens Saffron. **Reach** opens an independent practice world within the same Roblox place. The practice village and battlefield share a clock, inventory and research. Neither spends Home supplies. A new rehearsal resets the practice state and retains its sequence number and recent receipts to handle late requests. A loss never changes Saffron. The two rivals follow paths around mountains, engage nearby troops and strike the keep when in range. The last enemy falls during your action and the end-turn step confirms the outcome.

[VillageWorld](VillageWorld.luau) converts valid E1 records to schema 2, including jobs in progress. The old [Settlement](../E1/Settlement.luau) remains available for reading saves. The entry point starts [Expedition](Expedition.luau), and E1Server stays disabled. [E2Server](E2Server.server.luau) accepts Home or Reach, checks the order ID and revision, applies the order again in UpdateAsync and acknowledges it after storage. The server draws a single random value outside the retrying transform. The current record retains 64 receipts and 60 journal entries. Older duplicate commands fail the revision check.

| Environment | Saves |
| --- | --- |
| Local file with universe ID zero | In memory per player for the current Play session |
| Connected Studio | Cloudmarch_E2_Studio, with read-only fallback to Cloudmarch_E1_Studio on first Home load |
| Connected Studio with explicit QA attributes | Cloudmarch_E2_Checks, isolated keys and optional forced search misses |
| Roblox server outside Studio | Cloudmarch_E2, with read-only fallback to Cloudmarch_E1 |

## Village orders

[VillageBook](VillageBook.luau) supplies the same numbers to preview and settlement. A village can only spend what is available locally. The pit, cargo and reservations are separate. Gold carts collect from the previous payout. New production follows. Wood, stone and metal remain in cargo when the bay is full. A worker cannot start another trip with that resource until the load clears.

- The lumberjack, stonekeeper and blacksmith have independent jobs. The Palace crew handles construction, pit collections and surveys. Palace level 2 opens a second crew and five more sites.
- The district has twenty one-lot pads including the Palace. South doors face service lanes. Some perimeter sites also allow an outward door. Check fertility, road access, occupancy, site limits and reservations before charging.
- A sawmill gains up to three neighboring huts. A windmill improves two adjacent farms. Reaching four surplus food adds a resident. A shortage pauses growth. Two ore mines beside a forge allow a larger smelting batch.
- A workshop reserves 8 wood and 4 stone. Cancellation before the first turn returns all of it. Once its frame stands, cancellation returns the remaining 4 wood and 2 stone. Resume or dismantle that frame from the queue.
- Mine levels produce 4, 6, 9 or 13 gold per turn. Dispatch raises cart size from 4 to 8. Survey and excavate a seam for diamonds. Prospect and stabilize a ridge for Logiae. A storehouse has two secure slots. An eligible Palace can assemble a rail prototype.
- Sixteen studies include Tools, Trade, Banking, Lore, Bond and Drill. Military and mythical studies beyond the practice battle prepare for later milestones. E2 uses an authored service grid. A second connected settlement, destructible logistics and full siege campaigns remain future work.
- Each completed Mythos search costs 2 gold and a turn. A natural hit has a 15% chance. If the first two miss, search three grants one. An earlier hit consumes the guarantee.

## Art and interface

![Blender render of the Skyglass observatory, Mira and the foundry](Lantern.png)

Blender 5.3.1 generated [Lantern.blend](Lantern.blend) with three collections. Mira uses 956 triangles, the foundry 336 and Skyglass 472. [foundry.py](foundry.py) rebuilds the scene and geometry data. [bake.py](bake.py) compresses the geometry for the LanternAtlas module with Python zstandard. [lookbook.py](lookbook.py) renders the scene in Cycles. Regeneration replaces the corresponding outputs. Save modified originals first.

[Islands](Islands.luau) places the models through the existing Highlands renderer, using its simplified parts when editable meshes cannot allocate. It keeps the original Saffron valley and adds the battle island and district. [Preview](Preview.luau) builds the Studio Edit display. The guide portrait is a live miniature of Mira.

In **Roblox Game → Cloudmarch | World and interface**, select **E2-Lantern-Reach** (node 28:19283). The six editable groups show the opening lesson, defense, workshop, research, Mythos and cancellation states. [Orders](Orders.luau) provides their live text and quotes. Expedition lays them out for desktop or phone. Art and controls run locally without a Figma request.

The existing CloudAudio mix supplies the original March score, Tension layer, Bloom victory cue and district ambience. Orders trigger movement, impact, reveal, construction and reward sounds. Audio is configured for Studio. See the [playtest report](../QA/E2/README.md) for the live checks.
