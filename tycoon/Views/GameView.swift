import SpriteKit
import SwiftUI

struct GameView: View {
    @StateObject private var gameState: GameState
    @State private var dormRoomScene: DormRoomScene

    init(gameState: GameState = GameState()) {
        _gameState = StateObject(wrappedValue: gameState)
        _dormRoomScene = State(initialValue: DormRoomScene(gameState: gameState))
    }

    var body: some View {
        SpriteView(
            scene: dormRoomScene,
            options: [.ignoresSiblingOrder]
        )
        .ignoresSafeArea()
        .background(Color(PixelArtStyle.Palette.darkOutside))
    }
}
