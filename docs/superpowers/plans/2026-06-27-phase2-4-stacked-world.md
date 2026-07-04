# Phase 2–4: Stacked World, Persistence & Stages — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Turn the single playable dorm into the full vision — a tall vertical world of stacked rooms (dorm → garage → office → warehouse) you scroll between through money-gated doors, with the next room visible-but-shrouded below, plus save/offline earnings.

**Architecture:** Refactor the single `DormRoomScene` into a `WorldScene` that stacks N `StageNode`s vertically by offset. Each `StageNode` builds a room (reusing the existing pixel-art builders) parameterized by a per-stage tint + name banner, and shows a lock shroud + price teaser while locked. A `CameraController` pans vertically; a `StageController` owns lock/unlock state. Persistence saves `GameState` to disk; offline earnings show a welcome-back popup.

**Tech Stack:** Swift 5, SpriteKit, SwiftUI, Combine. iOS 17+.

## Global Constraints

- New `.swift` files auto-include via the project's file-system-synchronized groups — no `.pbxproj` edits.
- Build/verify with: `xcodebuild -project tycoon.xcodeproj -scheme tycoon -destination 'platform=iOS Simulator,name=iPhone 17' build` → must print `** BUILD SUCCEEDED **`.
- Visual tasks are verified by clean build + manual run in Xcode (no rendering unit tests).
- Pure-logic files (`StageController`, `PersistenceController`) get XCTest unit tests under `tycoonTests/`.
- Do NOT commit (user instruction). No `git` commands in steps.
- Room width stays `384`. Each stage room is `384 × 512` in its own local coordinates; stacking is done by positioning the `StageNode`, not by changing room coords.
- Reuse existing code: `PixelArtStyle`, `PlayerNode`, `InteractiveFurnitureNode`, `DormRoomLayout`, `EconomyEngine`, `MarketplaceView`, `HUDView`.

---

## File Structure

**New:**
- `tycoon/Nodes/StageNode.swift` — an `SKNode` that builds one room from a `StageDefinition` at local coords, with tint, name banner, and lock shroud/teaser.
- `tycoon/Engine/StageController.swift` — owns stage list + lock/unlock state; pure logic.
- `tycoon/Engine/CameraController.swift` — vertical camera pan/snap between stage offsets.
- `tycoon/Engine/PersistenceController.swift` — save/load `GameState` Codable to disk.
- `tycoon/Views/WelcomeBackView.swift` — SwiftUI popup for offline earnings.
- `tycoonTests/StageControllerTests.swift`, `tycoonTests/PersistenceControllerTests.swift`.

**Modified:**
- `tycoon/Scenes/DormRoomScene.swift` → renamed/evolved into `WorldScene.swift` (stacks StageNodes, owns camera/player, doors, scrolling, unlock checks).
- `tycoon/Models/StageDefinition.swift` — add `roomTint`, `roomHeight`, `unlockPrice` (exists), `accentName`.
- `tycoon/Data/Stages.swift` — add garage/office/warehouse with distinct tints, economies, gear catalogs; `Stages.all` returns all four.
- `tycoon/Views/GameView.swift` — host `WelcomeBackView`; pass `StageController` through.
- `tycoon/Views/HUDView.swift` — add "progress to next unlock" line.

---

## Contracts (define once; all tasks build against these)

```swift
// StageDefinition gains visual fields (Task 1)
struct StageDefinition {
    let id: String
    let displayName: String
    let gearCatalog: [GearDefinition]
    let gearSlots: [CGPoint]
    let unlockPrice: Int          // cash to unlock THIS stage; dorm = 0
    let computeToCashRate: Double
    let roomTint: RGBA            // NEW: per-stage color wash (identity for dorm)
    let roomHeight: CGFloat       // NEW: 512 for all v1 stages
}

struct RGBA: Equatable { let r, g, b, a: CGFloat }   // a = tint strength (0 = none)

// StageController (Task 2)
final class StageController: ObservableObject {
    init(stages: [StageDefinition], gameState: GameState)
    var stages: [StageDefinition] { get }
    func isUnlocked(_ index: Int) -> Bool                 // index <= gameState.unlockedStageIndex
    func unlockPrice(forNext fromIndex: Int) -> Int?      // price of stage fromIndex+1, nil if none
    @discardableResult func tryUnlockNext(from index: Int) -> Bool  // if cash >= next price: advance unlockedStageIndex, return true
    func canUnlockNext(from index: Int) -> Bool
}

// CameraController (Task 3)
final class CameraController {
    init(camera: SKCameraNode, roomHeight: CGFloat, sceneCenter: CGPoint)
    func centerY(forStageIndex index: Int) -> CGFloat     // sceneCenter.y - index*roomHeight
    func snap(toStageIndex index: Int)                    // instant
    func glide(toStageIndex index: Int, duration: TimeInterval) // animated SKAction on camera
}

// PersistenceController (Task 6)
enum PersistenceController {
    static func save(_ state: GameState)                  // JSON to Application Support/tycoon_save.json
    static func load() -> GameState?                      // nil if no/corrupt save
}
```

---

### Task 1: StageDefinition visual fields + four-stage data

**Files:**
- Modify: `tycoon/Models/StageDefinition.swift`
- Modify: `tycoon/Data/Stages.swift`

**Interfaces:**
- Produces: `RGBA` struct; `StageDefinition.roomTint`, `.roomHeight`; `Stages.all: [StageDefinition]` (4 stages).

- [ ] **Step 1:** Add `RGBA` struct and the two fields to `StageDefinition` (defaults: `roomTint = RGBA(r:0,g:0,b:0,a:0)`, `roomHeight = 512`).
- [ ] **Step 2:** In `Stages.swift`, keep `dorm` (tint a:0). Add `garage`, `office`, `warehouse`, each with: a distinct `roomTint` (garage cool gray-blue, office warm, warehouse green-industrial), rising `unlockPrice` (dorm 0 → garage 5_000 → office 75_000 → warehouse 1_000_000), rising `computeToCashRate`, and a gear catalog of progressively stronger GPUs (reuse the four-tier shape, scaled). `Stages.all = [dorm, garage, office, warehouse]`.
- [ ] **Step 3:** Build. Expected `** BUILD SUCCEEDED **`.

---

### Task 2: StageController (lock/unlock logic) — TDD

**Files:**
- Create: `tycoon/Engine/StageController.swift`
- Test: `tycoonTests/StageControllerTests.swift`

**Interfaces:**
- Consumes: `GameState` (`cash: Double`, `unlockedStageIndex: Int`), `[StageDefinition]`.
- Produces: `StageController` per the contract above.

- [ ] **Step 1:** Write failing tests: dorm (0) always unlocked; stage 1 locked when cash < garage price; `tryUnlockNext(from:0)` returns false when poor, true + advances `unlockedStageIndex` when `cash >= price`; `unlockPrice(forNext:)` returns nil past the last stage.
- [ ] **Step 2:** Run tests → FAIL (type not defined).
- [ ] **Step 3:** Implement `StageController` minimally to pass.
- [ ] **Step 4:** Run tests → PASS. Build whole project → SUCCEEDED.

---

### Task 3: CameraController (vertical movement)

**Files:**
- Create: `tycoon/Engine/CameraController.swift`

**Interfaces:**
- Consumes: `SKCameraNode`, `roomHeight: CGFloat`, `sceneCenter: CGPoint`.
- Produces: `CameraController` per contract. `glide` runs `SKAction.moveTo` on the camera (`0.6s`, `.easeInEaseOut`).

- [ ] **Step 1:** Implement `centerY(forStageIndex:)`, `snap`, `glide`.
- [ ] **Step 2:** Build → SUCCEEDED. (Movement verified manually in Task 5.)

---

### Task 4: StageNode (one room, tinted, with shroud/teaser)

**Files:**
- Create: `tycoon/Nodes/StageNode.swift`

**Interfaces:**
- Consumes: `StageDefinition`, the existing room-building routines (extracted from `DormRoomScene`).
- Produces: `StageNode: SKNode` with `init(stage:, isLocked:)`, `func setLocked(_:)`, `var computerNode`, `var doorNode`, `var gearSlots`, `func placeGear(_:)`. Builds room in LOCAL coords (origin at room bottom-left, size 384×roomHeight).

- [ ] **Step 1:** Extract the dorm room-building (floor/walls/border/windows/beds/desk/decorations/door) into `StageNode`, adding children to `self` instead of the scene, using `DormRoomLayout` local coords. Add the computer (laptop) and expose `computerNode`; expose `doorNode` at the bottom.
- [ ] **Step 2:** Apply `roomTint` as a full-room `SKSpriteNode` overlay (color = tint, alpha = tint.a, zPosition just above floor, below furniture) so each stage reads as a different space.
- [ ] **Step 3:** Add a name banner (`SKLabelNode`, the stage `displayName`) near the top of the room.
- [ ] **Step 4:** Add lock shroud (dark translucent full-room overlay, high z) + a price teaser label (`"\(displayName) — $\(unlockPrice)"`), shown when `isLocked`. `setLocked(false)` removes them with a fade.
- [ ] **Step 5:** Build → SUCCEEDED.

---

### Task 5: WorldScene (stack, scroll, doors, unlock) — central integration

**Files:**
- Modify→Rename: `tycoon/Scenes/DormRoomScene.swift` → `WorldScene.swift` (keep class usable from `GameView`).
- Modify: `tycoon/Views/GameView.swift`

**Interfaces:**
- Consumes: `StageNode`, `StageController`, `CameraController`, `EconomyEngine`, `PlayerNode`, `Stages.all`.
- Produces: `WorldScene(gameState:economy:stageController:)`; `onOpenMarketplace` closure (unchanged).

- [ ] **Step 1:** Build all `Stages.all` as `StageNode`s, positioned at `y = -index * roomHeight` (dorm at top, stacked downward). Locked stages start shrouded.
- [ ] **Step 2:** Keep player + camera on the scene. Player spawns in the dorm; `EconomyEngine` ticks current stage; `economy.currentStage` updates when the active stage changes.
- [ ] **Step 3:** Each frame: `stageController.tryUnlockNext(from: currentIndex)`; if it newly unlocks, call `currentStageNode`'s next neighbor `setLocked(false)` and activate its door.
- [ ] **Step 4:** When the player walks into an UNLOCKED door at the room bottom, `cameraController.glide(toStageIndex: next)`, set `currentStageIndex`, move player to the next room's spawn, point `economy.currentStage` at the new stage.
- [ ] **Step 5:** Tapping the active stage's `computerNode` → `onOpenMarketplace?()` (marketplace already reads `economy.currentStage`). Tapping placed gear → `economy.registerTap()`.
- [ ] **Step 6:** Update `GameView` to construct `StageController` and pass it in.
- [ ] **Step 7:** Build → SUCCEEDED. **Manual check:** dorm shows, garage peeks below shrouded with price; earning to the garage price lifts the shroud; walking through the door scrolls down to the garage.

---

### Task 6: PersistenceController (save/load) — TDD

**Files:**
- Create: `tycoon/Engine/PersistenceController.swift`
- Test: `tycoonTests/PersistenceControllerTests.swift`

**Interfaces:**
- Consumes: `GameState` (Codable, already conforms).
- Produces: `PersistenceController.save/load` per contract.

- [ ] **Step 1:** Write failing test: `save` then `load` round-trips `cash`, `ownedGear`, `unlockedStageIndex`; `load` returns nil when no file.
- [ ] **Step 2:** Run → FAIL.
- [ ] **Step 3:** Implement save/load via `JSONEncoder`/`Decoder` to Application Support.
- [ ] **Step 4:** Run → PASS. Build → SUCCEEDED.

---

### Task 7: Wire persistence + offline earnings popup

**Files:**
- Modify: `tycoon/Views/GameView.swift`
- Create: `tycoon/Views/WelcomeBackView.swift`

**Interfaces:**
- Consumes: `PersistenceController`, `economy.applyOfflineEarnings(now:)`.
- Produces: `WelcomeBackView(amount: Double, onClose: () -> Void)`.

- [ ] **Step 1:** On launch, load saved `GameState` (fall back to fresh). On `scenePhase` → `.background`/`.inactive`, `PersistenceController.save(gameState)` and set `lastSeen`.
- [ ] **Step 2:** On appear, capture `credited = economy.applyOfflineEarnings(now: Date())`; if `credited >= 1`, present `WelcomeBackView`.
- [ ] **Step 3:** Build → SUCCEEDED. **Manual check:** buy a GPU, background the app, wait, reopen → cash jumped + popup.

---

### Task 8: HUD progress-to-next-unlock

**Files:**
- Modify: `tycoon/Views/HUDView.swift`

**Interfaces:**
- Consumes: `StageController` (or current/next price), `gameState.cash`.

- [ ] **Step 1:** Add a line: `"Next: \(nextName)  $\(Int(cash))/$\(price)"` with a thin progress bar `cash/price`, hidden when on the last stage.
- [ ] **Step 2:** Build → SUCCEEDED. **Manual check:** HUD shows progress climbing toward the garage price.

---

## Self-Review

- **Spec coverage:** Phase 2 (stacked world, scroll, locked teaser, money-gated door, garage) → Tasks 1–5. Phase 3 (persistence, offline popup, HUD progress) → Tasks 6–8. Phase 4 (office + warehouse) → Task 1 data (+ they render via the same StageNode/tint path). ✔
- **Placeholders:** none — each task names exact files, interfaces, and a concrete verification.
- **Type consistency:** `StageController`, `CameraController`, `PersistenceController`, `StageNode`, `RGBA`, `Stages.all` used consistently across tasks. ✔
- **Known simplification (logged, not hidden):** v1 stages reuse the dorm room geometry with a per-stage color tint + banner rather than bespoke garage/office/warehouse art. This delivers the stacked-scroll-unlock *feel* now; bespoke per-room art is a later polish pass. Flagged in the progress doc.
