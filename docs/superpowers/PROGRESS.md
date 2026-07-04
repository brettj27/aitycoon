# AI Tycoon — Progress & Change Log

A living record of what's built, what's in flight, and every change made. Newest entries at the top of the Change Log.

**Spec:** `docs/superpowers/specs/2026-06-27-core-gameplay-design.md`
**Plan (Phase 2–4):** `docs/superpowers/plans/2026-06-27-phase2-4-stacked-world.md`
**Branch:** `parth` · **Committed:** no (all changes are uncommitted working copy)

---

## Phase Status

| Phase | Scope | Status |
|---|---|---|
| **1** | Dorm + economy loop (marketplace, GPUs, compute→cash, overclock, HUD) | ✅ Built & runs (via Xcode) |
| **2** | Stacked world: scroll, locked next-room teaser, money-gated door, garage | ✅ Built (needs your visual check) |
| **3** | Persistence, offline-earnings popup, HUD unlock-progress | ✅ Built (needs your visual check) |
| **4** | Office + warehouse stages | ✅ Built (data; needs your visual check) |

---

## Task Checklist (Phase 2–4)

- [x] **T1** StageDefinition visual fields + four-stage data (dorm/garage/office/warehouse)
- [x] **T2** StageController (lock/unlock logic) + unit tests
- [x] **T3** CameraController (vertical pan/snap)
- [x] **T4** StageNode (one tinted room + shroud/teaser)
- [x] **T5** WorldScene (stack, scroll, doors, unlock) — central integration
- [x] **T6** PersistenceController (save/load) + unit tests
- [x] **T7** Wire persistence + offline-earnings popup
- [x] **T8** HUD progress-to-next-unlock

---

## Verification Checks

| Check | How | Last result |
|---|---|---|
| Compiles | `xcodebuild ... build` → `BUILD SUCCEEDED` | ✅ Phase 2–4 (2026-06-27) |
| Test bundle compiles | `xcodebuild build-for-testing` → `TEST BUILD SUCCEEDED` | ✅ (2026-06-27) |
| Unit tests executed | `xcodebuild test` / Xcode ⌘U (StageController, Persistence) | ⚠️ not run — needs sim (Claude's is broken); run via Xcode ⌘U |
| Visual / runs | Manual run in Xcode (⌘R) — Claude's `simctl` is broken | ⏳ awaiting your check of Phase 2–4 |

> **Note on verification:** Claude cannot launch the simulator (an earlier `launchctl` mistake broke `simctl`'s install path; only Xcode's run path works). So all **visual** checks rely on the user running in Xcode. Claude verifies via clean build + unit tests only.

---

## Known Simplifications (not hidden)

- **Phase 2–4 rooms reuse the dorm geometry with a per-stage color tint + name banner**, not bespoke garage/office/warehouse art. Delivers the stacked-scroll-unlock *feel* now; unique per-room art is a later polish pass.

---

## Change Log

### 2026-07-02 — Swapped to Brett's placeholder HUD (per user)
- Replaced my SF-symbol stat/nav bars with Brett's placeholder HUD bands ("Top HUD"/"Bottom HUD" dark bands, divider). Deleted `TopStatBarView.swift`/`BottomNavBarView.swift`. Marketplace still opens via in-scene computer tap; Inventory/Income overlays kept but unwired (no button until the real HUD lands). Build: `BUILD SUCCEEDED`.

### 2026-07-02 — Adopted Brett's HUD structure + imported his room art
- Imported Brett's room-art imagesets into `Assets.xcassets` (floor/walls/bed/table/player sheet). `dorm_floor` auto-swaps via the `UIImage(named:)` fast-path → room floor is now Brett's real wood art. Walls/bed/table/player still need code wiring to use his assets.
- Adopted Brett's `GameView` HUD scaffold: portrait `GeometryReader` with `topHUDHeightFraction = 0.12` and `bottomHUDHeightFraction = 0.10`, game area between. Stat bar → top band, nav bar → bottom band.
- Confirmed via full git audit: Brett's branch (tip `0aff518`) has room art + a placeholder HUD scaffold (top/bottom fraction bands) but NO HUD graphic assets anywhere in history. The reference HUD image is an uncommitted mockup.
- OPEN: exact HUD visuals need pixel-art icon/panel files (not in git) OR a hand-drawn code recreation.

### 2026-07-02 — HUD corrected to PORTRAIT (top bar + bottom nav)
- Orientation was wrong (I built landscape). Reverted to **portrait-only**. Reference photo was rotated; upright it's a top stat bar + bottom nav bar, room in the middle.
- **Top stat bar** (`TopStatBarView.swift`): settings gear, 💎 compute (as gem number), 🪙 cash (with +), Lv badge + XP bar (stage progress). Blue pixel-cozy styling.
- **Bottom nav bar** (`BottomNavBarView.swift`): Campus · Inventory · Quests · Shop · Dorm (Dorm highlighted). Matches the reference labels.
- `GameView` → portrait `VStack [top bar | map+overclock | bottom bar]`. Deleted the landscape `StatRailView`/`NavRailView`.
- Wired: Shop/coins+/gems+ → marketplace; Inventory → inventory panel; Dorm/Campus → recenter camera. **Stubs (visual only for now):** Settings, Quests. Build: `BUILD SUCCEEDED`.

### 2026-07-02 — Landscape sidebar HUD (parallel build) [SUPERSEDED — wrong orientation]
- Game is now **landscape-only** (locked via `INFOPLIST_KEY_UISupportedInterfaceOrientations_iPhone`). The procedural map renders in the **center column between two rails** — Brett's pixel art deliberately parked for now.
- **Left stat rail** (`StatRailView.swift`) wired to real economy: Cash (+cash/sec), Compute (c/s), Stage-progress bar (cash → next unlock), Stage tier (n/4), settings gear. Navy pill styling to match the reference HUD.
- **Right nav rail** (`NavRailView.swift`): Inventory / Shop / Income / Dorm tiles (Tasks dropped per decision). Built by parallel agents.
- **Inventory panel** (`InventoryView.swift`) — owned GPUs; **Income panel** (`IncomeView.swift`) — per-GPU compute/cash breakdown + totals. Both wired to `gameState`/`economy`/`Stages.gearByID`.
- `GameView` restructured to `HStack [stat rail | map + overclock | nav rail]`; `WorldScene.recenterOnCurrentStage()` added for the Dorm button; `GameUIState` gained `showInventory`/`showIncome`. Fixed a `fileprivate` scoping bug in NavRailView. Build: `BUILD SUCCEEDED`.
- Mapping decisions: coins=cash, gems=compute (shown as live rate, no economy change), level=stage progress/tier. Old top-left `HUDView` superseded by the stat rail.

### 2026-07-02 — UI polish: computer screen + dedicated overclock button
- **Marketplace redesigned** as a clean computer/terminal screen (`MarketplaceView.swift`): terminal title bar (window dots + `gpu.market`), amber bezel/glow, green prompt status line showing the current stage, clearer gear rows (name + ×owned + compute/s), and a single "BUY $price" CTA per row (≥44pt touch target). Uses compact K/M/B formatting and tabular digits.
- **Overclocking moved off the map into a real button** (`OverclockButton.swift`): a bottom-center control with a live heat gauge (+ redline marker), current multiplier (e.g. `2.4×`), and an OVERHEATED state. Press-and-hold to keep overclocking (auto-repeats), release to cool. Only shows once the player owns gear.
- Removed the old "tap GPU sprites on the map to overclock" mechanic from `WorldScene`. GPUs still appear on the floor as your visible rig.
- `GameView` layout restructured: HUD top-left, overclock bottom-center (in the letterbox area below the room, so it doesn't block door navigation). Build: `BUILD SUCCEEDED`.

### 2026-06-27 — Bug audit & fixes (parallel-agent review + systematic debugging)
Three parallel agents adversarially audited economy/progression, scene/rendering, and SwiftUI/state. Found and fixed 7 bugs:
- 🔴 **Cross-stage income loss** — `EconomyEngine.computePerSec` only summed the current stage's catalog, so advancing zeroed income from earlier GPUs. Fixed: global `Stages.gearByID` registry; income now sums ALL owned gear.
- 🔴 **Progression soft-lock** — players entered a new room at local y=380, boxed in by beds+desk with no path to the door. Fixed: `entryLocalY` → 120 (open floor by the door).
- 🔴 **Offline earnings never applied on resume** — only on cold launch; and `lastSeen` was clobbered on `.inactive`. Fixed: credit on `scenePhase == .active`, save/stamp only on `.background`.
- 🟠 **Stale marketplace on stage swap** — `economy.currentStage` wasn't `@Published`. Fixed.
- 🟡 **Unlock could skip stages** — `canUnlockNext` now requires the immediate frontier.
- 🟡 **`Int(cash)` crash risk at huge values + ugly raw digits** — added `CurrencyFormat`/`NumberFormatShort` (K/M/B/T); applied across HUD, Marketplace, WelcomeBack.
- 🟡 **Overclock tap matched off-screen stage gear** — scoped to the active stage.
- Verification: `BUILD SUCCEEDED`. New file: `Utilities/Formatting.swift`.

### 2026-06-27 — Phase 2–4 built
- **New files:** `Models/StageDefinition.swift` (+`RGBA`, `roomTint`, `roomHeight`), `Engine/StageController.swift`, `Engine/CameraController.swift`, `Engine/PersistenceController.swift`, `Nodes/StageNode.swift`, `Scenes/WorldScene.swift`, `Views/WelcomeBackView.swift`, plus `tycoonTests/StageControllerTests.swift` & `tycoonTests/PersistenceControllerTests.swift`.
- **Built via parallel agents:** StageController, CameraController, PersistenceController, WelcomeBackView (4 agents in parallel). Claude wrote the contract (T1) + central integration (StageNode/WorldScene).
- **Refactor:** `Data/Stages.swift` now defines all four stages (dorm/garage/office/warehouse) with distinct tints, economies, gear catalogs. `DormRoomScene.swift` DELETED → replaced by `WorldScene` (stacks `StageNode`s, camera scroll, gated doors, unlock checks). `GameView.swift` rewired (StageController, persistence load/save, welcome-back popup). `HUDView.swift` gained an unlock-progress bar. Fixed stale `tycoonTests.swift` (old `companyStage`).
- **Verification:** `BUILD SUCCEEDED` + `TEST BUILD SUCCEEDED`. Unit tests not executed (Claude's simulator broken) — run via Xcode ⌘U. Visual check pending (user).
- **Planning:** Wrote Phase 2–4 plan (`plans/2026-06-27-phase2-4-stacked-world.md`) and this progress doc.
- **Phase 1 (earlier):** Built the dorm economy loop. New files: `Models/GearDefinition.swift`, `Models/StageDefinition.swift`, `Data/Stages.swift`, `Engine/EconomyEngine.swift`, `Views/MarketplaceView.swift`, `Views/HUDView.swift`, `Utilities/DepthSorting.swift`. Modified: `Models/GameState.swift` (cash→Double, ownedGear, stage indices, lastSeen, Codable), `Scenes/DormRoomScene.swift` (economy tick, gear placement, overclock taps, marketplace trigger), `Views/GameView.swift` (HUD + marketplace host).
- **Fix:** Reverted an over-eager y-sort that made furniture draw over desk items; removed the proximity gate so the marketplace opens on any computer tap; moved GPU slots to open floor. `BUILD SUCCEEDED`.
