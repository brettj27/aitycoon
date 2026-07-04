import Combine
import Foundation

/// The persistent player/company state.
///
/// Per the design (§5), `cash` is stored as a `Double` so per-frame fractional income
/// accrues correctly; it is displayed floored. Compute is NOT stored — it is a derived
/// rate computed each frame from `ownedGear` (see EconomyEngine).
final class GameState: ObservableObject, Codable {
    @Published var companyName: String
    @Published var cash: Double
    /// How many of each gear the player owns, keyed by GearDefinition.id.
    @Published var ownedGear: [String: Int]
    /// Which stage the camera is centered on (0 = dorm).
    @Published var currentStageIndex: Int
    /// Highest stage index unlocked so far.
    @Published var unlockedStageIndex: Int
    /// Timestamp of when the game was last seen, used for offline earnings.
    @Published var lastSeen: Date

    init(
        companyName: String = "Dorm Room Labs",
        cash: Double = 500,
        ownedGear: [String: Int] = [:],
        currentStageIndex: Int = 0,
        unlockedStageIndex: Int = 0,
        lastSeen: Date = Date()
    ) {
        self.companyName = companyName
        self.cash = cash
        self.ownedGear = ownedGear
        self.currentStageIndex = currentStageIndex
        self.unlockedStageIndex = unlockedStageIndex
        self.lastSeen = lastSeen
    }

    // MARK: - Convenience

    /// Total count of a given gear id currently owned.
    func ownedCount(of gearID: String) -> Int {
        ownedGear[gearID, default: 0]
    }

    /// Whether the player owns at least one piece of compute gear (gates overclocking).
    var ownsAnyGear: Bool {
        ownedGear.values.contains { $0 > 0 }
    }

    // MARK: - Codable

    private enum CodingKeys: String, CodingKey {
        case companyName, cash, ownedGear, currentStageIndex, unlockedStageIndex, lastSeen
    }

    convenience init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            companyName: try c.decode(String.self, forKey: .companyName),
            cash: try c.decode(Double.self, forKey: .cash),
            ownedGear: try c.decode([String: Int].self, forKey: .ownedGear),
            currentStageIndex: try c.decode(Int.self, forKey: .currentStageIndex),
            unlockedStageIndex: try c.decode(Int.self, forKey: .unlockedStageIndex),
            lastSeen: try c.decode(Date.self, forKey: .lastSeen)
        )
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(companyName, forKey: .companyName)
        try c.encode(cash, forKey: .cash)
        try c.encode(ownedGear, forKey: .ownedGear)
        try c.encode(currentStageIndex, forKey: .currentStageIndex)
        try c.encode(unlockedStageIndex, forKey: .unlockedStageIndex)
        try c.encode(lastSeen, forKey: .lastSeen)
    }
}
