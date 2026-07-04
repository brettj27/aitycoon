# AI Tycoon — Core Gameplay Design

**Date:** 2026-06-27
**Status:** Approved design — ready for implementation planning
**Authors:** Parth & Brett (design), drafted via Claude Code

---

## 1. Vision

AI Tycoon is a top-down, pixel-art idle/tycoon game for iOS. You start as a founder
in a **dorm room** with a single laptop and grow an AI company by buying GPUs,
generating compute, and earning cash. As you get richer you **unlock and scroll down**
into bigger spaces — dorm → garage → office → warehouse — each a larger room that holds
more and better hardware.

The signature feel: the **next space is always visible below you, partially shrouded and
locked**, with a price tag on it. That visible-but-locked next room is the core motivation
to keep playing.

This document records the decisions, the reasoning behind each, and the architecture so
that dorm → garage → office → warehouse becomes a **repeatable template**, not four
hand-built scenes.

---

## 2. Glossary

| Term | Meaning |
|---|---|
| **Stage** | One room/space in the progression (dorm, garage, office, warehouse). |
| **Gear** | A purchasable hardware item (GPU, server rack, etc.) that produces compute. |
| **Compute** | A flowing resource produced by gear, automatically sold for cash. |
| **Cash** | The spendable currency: buys gear and pays the unlock price for the next stage. |
| **Marketplace** | The pop-up shop (opened by tapping the computer) where gear is bought. |
| **Y-sort** | Depth-sorting technique where draw order is derived from an object's vertical position. |

---

## 3. Locked Decisions & Rationale

Each decision below was chosen deliberately over alternatives. The "why" is the important part.

### D1 — One tall vertical world (camera scrolls)
**Decision:** All stages live in a single scrollable scene, stacked vertically. The camera
pans/snaps down to move between stages.
**Why:** The core vision is "two scenes on screen at once, the next one peeking below."
A single continuous world makes that peek and the scroll essentially free, with no
cross-scene plumbing. The alternative (separate `SKScene`s swapped with a transition) would
fight the always-visible-next-room goal and add state-handoff complexity for no benefit.

### D2 — Money-gated unlocks
**Decision:** Each stage has a cash unlock price. When `cash ≥ price`, the next stage's
shroud lifts and its door becomes usable. The locked stage shows a `STAGE — $price` teaser.
**Why:** It's the simplest, most legible tycoon goal — players always know exactly what
they're working toward, and the price tag on the peeking room turns the visual hook into a
concrete target. Rejected "fill every slot in the current room" (less obvious goal, harder
to communicate) and "money + milestone" (more to balance, no clearer player intent for v1).

### D3 — Two-currency economy: GPUs → compute → cash
**Decision:** Cash buys GPUs. GPUs generate **compute/sec**. Compute is automatically sold
(the company "serves AI requests") and converts to **cash/sec**. Cash buys more GPUs and
pays unlock prices.
**Why:** A two-stage production loop is more engaging and more on-theme for an *AI* company
than gear earning cash directly. Compute is the production engine you grow; cash is the
score you spend. It also creates a natural per-stage tuning knob (the compute→cash sell rate)
to make later stages feel more lucrative. Chosen over "compute as burst fuel you manually
spend" (more active than the desired idle-first feel) and "compute as a separate research
sink" (extra system, deferred — see §10 Non-goals).

### D4 — Hybrid earning (idle base + active **tap-to-overclock** boost)
**Decision:** Gear earns compute continuously, even offline. The active layer is a
**tap-to-overclock** mechanic on the GPU rig: rapid tapping raises a **heat gauge**; the
hotter the rig runs, the higher the compute multiplier (up to ~4×) — but pushing past the
redline **overheats** the rig, which throttles it (sub-1× output) for a cooldown. See §6a for
the full mechanic.
**Why:** A flat "tap for 2× for 30s" boost is shallow — one tap, then wait. Tying the boost to
a **heat gauge with overheat risk** makes tapping a genuine skill/risk-reward action that is
thematically perfect for *overclocking* (you push hardware hot for more performance and risk
thermal throttling). It rewards engaged players with a meaningful decision ("how hard do I
push?") while idle players still progress on the base rate. The mechanic is deliberately bound
to the **rig**, not the computer, so the computer's tap stays reserved for the marketplace
(no single object carries two actions). It is available only once the player owns at least one
piece of compute gear (there is nothing to overclock in an empty room).

### D5 — Marketplace as a pop-up shop on the computer
**Decision:** Tapping the computer opens a **SwiftUI modal marketplace** listing gear
(GPUs, racks, etc.) with cost and compute output. Buying deducts cash and **places the gear
visibly in the room**.
**Why:** Matches the stated vision ("a computer pop-up screen… marketplace for GPUs"). A
SwiftUI modal over the SpriteKit scene is the least-friction way to build a scrollable,
readable shop UI, and reuses the existing `InteractiveFurnitureNode` to trigger it. Visible
gear placement reinforces the "outgrowing the space" feeling that motivates the next unlock.

### D6 — True y-sort depth layering (Brett's flag)
**Decision:** Replace the fixed furniture layer with dynamic depth where an object's draw
order is a function of its **base Y** (lower on screen = drawn in front). The player joins
the same sort.
**Why:** Brett correctly identified that fixed layering makes the room look flat (the player
always floats on top of furniture). Y-sorting is the standard top-down solution and makes the
room feel solid — you pass behind the head of a bed and in front of its foot. It's a small,
contained change to the existing `PixelArtStyle.Layer` system.

### D7 — Stage progression: dorm → garage → office → warehouse
**Decision:** Four stages, each defined as **data** (a `StageDefinition`), built by one
generic builder.
**Why:** This is the "template for the rest of the game" goal stated directly. Encoding a
stage as data (size, layout, art, gear catalog, unlock price, sell rate) means new stages
cost a config file, not a new scene. It also keeps each stage independently understandable
and testable.

---

## 4. Architecture

The current `DormRoomScene` hardcodes a single room. We generalize it into a data-driven,
multi-stage world while preserving the existing pixel-art rendering and movement code.

```
WorldScene  (one tall scrollable scene; evolved from DormRoomScene)
│
├─ CameraController   → vertical pan/snap; keeps current stage centered, next peeking
├─ EconomyEngine      → per-frame compute/cash tick, overclock boost, offline earnings
├─ StageController    → owns the stack of stages; lock state; unlock checks
│
└─ StageNode × N   (stacked by vertical offset: dorm on top, garage below, …)
     │  built from a StageDefinition (data)
     ├─ room art (floor / walls / decorations)   ← existing builders, generalized
     ├─ gear slots (laptop, GPUs, racks)         ← purchased gear appears here
     ├─ door (bottom edge)                       ← usable once stage unlocked
     └─ lock shroud + price teaser               ← shown while locked
```

**Supporting UI (SwiftUI, over the scene):**
- HUD — cash, compute/sec (live production rate), cash/sec, progress toward next unlock.
- Marketplace modal — opened from the computer; buy gear.
- "Welcome back" popup — offline earnings on launch.

### Key files

**New:**
- `Models/StageDefinition.swift` — data describing one stage.
- `Models/GearDefinition.swift` — data describing one purchasable gear item.
- `Engine/EconomyEngine.swift` — currency tick, boost, offline calculation.
- `Engine/StageController.swift` — stage stack, lock/unlock logic.
- `Engine/CameraController.swift` — vertical camera movement.
- `Nodes/StageNode.swift` — generic room builder (generalized from `DormRoomScene`).
- `Views/MarketplaceView.swift` — SwiftUI shop modal.
- `Data/Stages.swift` — the four `StageDefinition` values (dorm/garage/office/warehouse).

**Changed:**
- `GameState.swift` — change `cash` to `Double`; add `ownedGear`, current stage index, unlock
  state, and `lastSeen` timestamp. (No stored compute — it's a derived rate; see §5.)
- `DormRoomScene.swift` → becomes/feeds `WorldScene` + `StageNode`; room-building code
  generalized to read from `StageDefinition` instead of `DormRoomLayout` constants.
- `PixelArtStyle.swift` — `Layer` extended with the y-sort helper.
- `GameView.swift` — host the HUD + marketplace modal alongside the `SpriteView`.

**Reused as-is (or lightly):** `PlayerNode`, `InteractiveFurnitureNode`, `PhysicsCategory`,
the pixel-art drawing routines, the dialogue system.

---

## 5. Data Model

```
GameState (ObservableObject, Codable)
  cash: Double               // stored as Double (fractional accrual); displayed floored
  ownedGear: [GearID: Int]   // how many of each gear the player owns
  currentStageIndex: Int     // which stage the camera is centered on
  unlockedStageIndex: Int    // highest stage unlocked
  lastSeen: Date             // for offline earnings
```

> **Compute is a derived rate, not stored state (v1).** Compute is produced and sold
> continuously, so there is no saved compute balance — `computePerSec` is *derived* each frame
> from `ownedGear` and surfaced in the HUD as a live rate. This keeps the model free of a
> production/selling balance that would otherwise hover near zero. A visible compute *buffer*
> (stockpile that drains to cash) is the deferred alternative noted in §12.

```
StageDefinition (data)
  id, displayName
  size, layout              // room dimensions + furniture placement
  artPalette                // reuses PixelArtStyle palette
  gearCatalog: [GearDefinition]   // what the marketplace offers in this stage
  gearSlots: [CGPoint]      // where purchased gear appears in the room
  unlockPrice: Int          // cash needed to unlock THIS stage
  computeToCashRate: Double  // sell rate; higher in later stages
```

```
GearDefinition (data)
  id, displayName
  cost: Int                 // cash price
  computePerSecond: Double  // production added per unit owned
  spriteName: String        // pixel-art texture (placeholder until real art)
```

---

## 6. Economy Engine

- **Tick (per frame):** `cash += computePerSec × computeToCashRate × boostMultiplier × dt`.
  Compute is produced and sold continuously (no stored balance in v1): `computePerSec` is the
  live production rate, the stage's `computeToCashRate` turns it into **cash/sec**, and
  `boostMultiplier` (§6a) scales it during an overclock. `dt` is the frame delta already
  computed in the scene's `update(_:)`.
- **`computePerSec`** = sum over `ownedGear` of `count × gear.computePerSecond`. Derived each
  frame; surfaced in the HUD as a live rate.
- **Overclock boost:** the active multiplier feeding the tick. Driven by the heat gauge in
  §6a, not a flat timer. Defaults to 1.0 (no boost) when the rig is cold/idle.
- **Offline earnings:** on launch, `elapsed = now − lastSeen`, credit
  `idleIncome × min(elapsed, cap)` where cap ≈ 8h. Show a "Welcome back, you earned $X" popup.
  The overclock boost does **not** apply offline (offline always uses the base 1.0 multiplier),
  so the heat gauge can never run while the app is closed.

## 6a. Active Overclock (the tap mechanic)

Tapping the **rig** runs it hot for more compute, with overheating as the risk that keeps it
from being free.

**State (in `EconomyEngine`):**
- `heat: Double` — 0…100, the current thermal level.
- `overheated: Bool` + `throttleEndsAt` — whether the rig is in a forced cooldown.

**Per-tap (rig is not overheated):**
- Each tap adds heat: `heat = min(100, heat + tapHeat)` (default `tapHeat = 8`).

**Per-frame decay (always):**
- Heat passively cools toward 0 when not being tapped: `heat = max(0, heat − coolRate × dt)`
  (default `coolRate = 18/sec`). So sustaining a boost requires sustained tapping; stop and it
  fades.

**Multiplier from heat (when not overheated):**
- `boostMultiplier = 1 + (heat / 100) × (maxBoost − 1)` with `maxBoost = 4.0`.
  → cold = 1.0×, redline = 4.0×, scaling smoothly between.

**Overheat (the risk):**
- The top band `heat ≥ redline` (default `redline = 90`) is the danger zone — sustainable for a
  moment, but if `heat` reaches 100 the rig **overheats**: `overheated = true`,
  `boostMultiplier` drops to `throttleMultiplier = 0.5` for `throttleSeconds = 12`, during which
  taps do nothing and heat bleeds off. When the timer ends, it resets to cold (1.0×).

**Net feel:** tap hard to climb toward 4×, hold it in the 70–89 band for big sustained output,
but greed past 90→100 punishes you with a throttle. Idle players ignore it entirely and earn at
1.0×.

**Reuses existing code:** the rig is an `InteractiveFurnitureNode`; taps route through the
scene's existing touch handling. A small heat-bar renders above the rig + mirrors in the HUD.

**Tuning knobs (all defaults above, balanced later):** `tapHeat`, `coolRate`, `maxBoost`,
`redline`, `throttleMultiplier`, `throttleSeconds`.

## 6b. Worked example (sanity-check of the loop)

Illustrative starting numbers (not final balance) to confirm the loop is coherent end-to-end.

- Start: `cash = 500`, dorm `computeToCashRate = 0.5` ($ per compute-sec).
- Buy 1 × **RTX 4090** ($800)… but you only have $500. So the **opening move is forced to be
  the cheapest gear** — the dorm catalog must include a sub-$500 entry (e.g. a **Used GPU**:
  `+4 compute/s`, `$150`). *This is a real constraint the catalog must satisfy: the player must
  be able to afford their first purchase from the $500 start. Flagged for the balancing pass.*
- Buy 1 × Used GPU ($150) → `cash = 350`, `computePerSec = 4`.
  - Idle cash/sec = `4 × 0.5 × 1.0 = $2/s`.
  - Overclock held near redline (≈3.8×) → `4 × 0.5 × 3.8 = $7.6/s` while tapping.
- Reinvest into more GPUs → `computePerSec` climbs → cash/sec climbs → save toward the
  **garage unlock price** (e.g. $5,000). At $2/s idle that's ~40 min idle, far less if buying
  more gear and overclocking — which is exactly the intended "idle works, active accelerates"
  pacing.

**Conclusion:** the loop closes (cash → gear → compute → cash → unlock) with no dead ends,
*provided* the first-purchasable gear costs ≤ the $500 start. That affordability rule is the
one hard constraint this example surfaced; everything else is free tuning.

---

## 7. Stage Progression & Camera

- Stages are stacked vertically; the next stage sits below the current one with roughly **¼
  peeking** into view, rendered **shrouded** (darkened/obscured) with a `NAME — $price` teaser.
- When `cash ≥ nextStage.unlockPrice`: shroud lifts, the door at the bottom of the current
  room activates, and `unlockedStageIndex` advances.
- Walking the player into an **unlocked** door triggers the `CameraController` to **glide
  down** until the next stage is centered; it becomes the current stage.
- **Lazy build:** a `StageNode` is constructed when it first scrolls near view, not all at
  once, to keep memory and load time reasonable.

---

## 8. Marketplace UI

- Triggered by tapping the computer (`InteractiveFurnitureNode` → notifies SwiftUI to present
  the modal).
- A SwiftUI sheet/overlay listing the current stage's `gearCatalog`: name, compute/sec, price,
  owned count, and a Buy button (disabled when `cash < cost`).
- Buying: deduct cash, increment `ownedGear[id]`, and place a gear sprite at the next free
  `gearSlot` in the room.
- Closing returns to the scene. HUD reflects the new compute/sec immediately.

---

## 9. Y-Sort Depth Layering

- Introduce a depth band for "sortable" objects (player + furniture/gear that the player can
  pass around). Within that band, `zPosition = constant − baseY`, where `baseY` is the
  object's foot/contact line.
- The player's z updates each frame from its position (the movement code already snaps and
  repositions the player every frame — this hooks in there).
- Static background layers (floor, walls, far decorations) and overlay layers (HUD, dialogue,
  shroud) keep fixed z-positions outside the sortable band.

---

## 10. Scope: Non-goals for v1 (YAGNI)

Explicitly **not** in the first version, to keep it focused:
- A research/tech tree spending compute separately (compute is sold to cash only for now).
- Staff/employee hiring as a mechanic.
- Random events, prestige/reset, achievements.
- Real pixel-art PNG assets — the existing procedural placeholders carry v1; real art drops in
  later by adding image files with matching names (the loader already prefers real images).
- Sound/music.

These are compatible with the architecture and can be added later.

---

## 11. Build Phases (each phase leaves the game runnable)

**Phase 1 — Playable single stage, data-driven.**
Refactor the dorm into `StageDefinition` + `StageNode`. Add the two-currency `EconomyEngine`
(idle compute → cash), the marketplace modal, buying GPUs that appear in the room, the
tap-to-overclock mechanic (§6a), and y-sort depth. *Outcome: the dorm alone is a complete
little tycoon.*

**Phase 2 — The hook.**
Add the garage as a second `StageDefinition`. Implement the stacked world, camera scroll,
the shrouded locked teaser with price, and the money-gated door. *Outcome: the peek → unlock
→ scroll-down core loop is playable across two stages.*

**Phase 3 — Persistence & polish.**
Save/load `GameState` (Codable), offline earnings + "welcome back" popup, HUD progress toward
next unlock, boost cooldown feedback. *Outcome: progress persists; the game respects idle time.*

**Phase 4 — Scale it.**
Add office + warehouse as two more `StageDefinition` data files, with tuned prices, gear
catalogs, and sell rates. *Outcome: full dorm → garage → office → warehouse progression.*

---

## 12. Open Questions (resolve during implementation planning)

- ~~Exact compute→cash model: continuous conversion vs. a compute buffer.~~ **Resolved (§5):**
  v1 uses continuous conversion with compute as a derived rate; a stockpile buffer is a
  deferred future option.
- Concrete starting numbers: gear prices, compute outputs, unlock prices, sell rates per stage,
  and the §6a overclock tuning knobs (a balancing pass, not an architecture question).
- Overclock scope: a single global heat/multiplier on the rig (default, simplest) vs. per-rig
  heat once multiple rigs exist. Default global for v1.
- Overclock input: tap-only (default) vs. an optional press-and-hold to sustain heat. Tap-only
  for v1; hold can layer on later without changing the model.
