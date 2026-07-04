import Combine
import SpriteKit
import SwiftUI

/// UI bridge so the SpriteKit scene can drive SwiftUI overlays.
final class GameUIState: ObservableObject {
    @Published var showMarketplace = false
    @Published var showInventory = false
    @Published var showIncome = false
    @Published var welcomeBackAmount: Double = 0
}

struct GameView: View {
    @Environment(\.scenePhase) private var scenePhase

    @StateObject private var gameState: GameState
    @StateObject private var economy: EconomyEngine
    @StateObject private var stageController: StageController
    @StateObject private var ui: GameUIState
    @State private var scene: WorldScene

    // HUD band proportions — from Brett's GameView scaffold.
    private let topHUDHeightFraction: CGFloat = 0.12
    private let bottomHUDHeightFraction: CGFloat = 0.10

    init() {
        let gs = PersistenceController.load() ?? GameState()
        let stages = Stages.all
        let startStage = stages[min(gs.currentStageIndex, stages.count - 1)]
        let engine = EconomyEngine(gameState: gs, stage: startStage)
        let controller = StageController(stages: stages, gameState: gs)
        let uiState = GameUIState()
        let world = WorldScene(gameState: gs, economy: engine, stageController: controller)
        world.onOpenMarketplace = { [uiState] in uiState.showMarketplace = true }

        _gameState = StateObject(wrappedValue: gs)
        _economy = StateObject(wrappedValue: engine)
        _stageController = StateObject(wrappedValue: controller)
        _ui = StateObject(wrappedValue: uiState)
        _scene = State(initialValue: world)
    }

    var body: some View {
        ZStack {
            Color(PixelArtStyle.Palette.darkOutside).ignoresSafeArea()

            // Portrait layout on Brett's structure: top HUD band | game area | bottom HUD band.
            GeometryReader { geo in
                let topH = geo.size.height * topHUDHeightFraction
                let bottomH = geo.size.height * bottomHUDHeightFraction
                let gameH = max(0, geo.size.height - topH - bottomH)

                VStack(spacing: 0) {
                    TopHUDView()
                        .frame(width: geo.size.width, height: topH)

                    ZStack {
                        Color(PixelArtStyle.Palette.darkOutside)
                        SpriteView(scene: scene, options: [.ignoresSiblingOrder])
                            .frame(width: geo.size.width, height: gameH)
                            .clipped()
                        VStack {
                            Spacer()
                            OverclockButton(economy: economy, gameState: gameState)
                                .padding(.bottom, 8)
                        }
                    }
                    .frame(width: geo.size.width, height: gameH)

                    BottomHUDView()
                        .frame(width: geo.size.width, height: bottomH)
                }
            }
            .ignoresSafeArea()

            // Overlays
            if ui.showMarketplace {
                MarketplaceView(gameState: gameState, economy: economy) { ui.showMarketplace = false }
            }
            if ui.showInventory {
                InventoryView(gameState: gameState) { ui.showInventory = false }
            }
            if ui.showIncome {
                IncomeView(gameState: gameState, economy: economy) { ui.showIncome = false }
            }
            if ui.welcomeBackAmount >= 1 {
                WelcomeBackView(amount: ui.welcomeBackAmount) { ui.welcomeBackAmount = 0 }
            }
        }
        .onAppear { creditOfflineEarnings() }
        .onChange(of: scenePhase) { _, phase in
            switch phase {
            case .active:
                creditOfflineEarnings()
            case .background:
                gameState.lastSeen = Date()
                PersistenceController.save(gameState)
            default:
                break
            }
        }
    }

    private func creditOfflineEarnings() {
        let credited = economy.applyOfflineEarnings(now: Date())
        if credited >= 1 { ui.welcomeBackAmount = credited }
    }
}

// MARK: - Placeholder HUD bands (from Brett's scaffold)

private let hudFill = Color(red: 0.08, green: 0.11, blue: 0.15)
private let hudDivider = Color(red: 0.25, green: 0.34, blue: 0.43)
private let hudLabel = Color(red: 0.70, green: 0.78, blue: 0.86)

private struct TopHUDView: View {
    var body: some View {
        hudFill
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay(alignment: .bottom) {
                Text("Top HUD")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(hudLabel)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .padding(.bottom, 10)
            }
            .overlay(alignment: .bottom) {
                Rectangle().fill(hudDivider).frame(height: 1)
            }
    }
}

private struct BottomHUDView: View {
    var body: some View {
        hudFill
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay(alignment: .top) {
                Text("Bottom HUD")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(hudLabel)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .padding(.top, 10)
            }
            .overlay(alignment: .top) {
                Rectangle().fill(hudDivider).frame(height: 1)
            }
    }
}
