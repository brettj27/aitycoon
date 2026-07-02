import SpriteKit
import SwiftUI

struct GameView: View {
    private let topHUDHeightFraction: CGFloat = 0.12
    private let bottomHUDHeightFraction: CGFloat = 0.10

    @State private var worldScene: WorldScene

    init() {
        assert(
            topHUDHeightFraction + bottomHUDHeightFraction < 1,
            "Top and bottom HUD height fractions must leave room for the game area."
        )

        let scene = WorldScene(size: WorldScene.defaultSize)
        _worldScene = State(initialValue: scene)
    }

    var body: some View {
        GeometryReader { geometry in
            let totalHeight = geometry.size.height
            let topHUDHeight = totalHeight * topHUDHeightFraction
            let bottomHUDHeight = totalHeight * bottomHUDHeightFraction
            let gameAreaHeight = max(
                0,
                totalHeight - topHUDHeight - bottomHUDHeight
            )

            VStack(spacing: 0) {
                TopHUDView()
                    .frame(
                        width: geometry.size.width,
                        height: topHUDHeight
                    )

                ZStack {
                    Color(PixelArtStyle.Palette.darkOutside)

                    SpriteView(
                        scene: worldScene,
                        options: [.ignoresSiblingOrder]
                    )
                    .frame(
                        width: geometry.size.width,
                        height: gameAreaHeight
                    )
                    .clipped()
                }
                .frame(
                    width: geometry.size.width,
                    height: gameAreaHeight
                )

                BottomHUDView()
                    .frame(
                        width: geometry.size.width,
                        height: bottomHUDHeight
                    )
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .ignoresSafeArea()
        .background(Color(PixelArtStyle.Palette.darkOutside).ignoresSafeArea())
    }
}

private struct TopHUDView: View {
    var body: some View {
        hudContainer
            .overlay(alignment: .bottom) {
                Text("Top HUD")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color(red: 0.70, green: 0.78, blue: 0.86))
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .padding(.bottom, 10)
            }
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(Color(red: 0.25, green: 0.34, blue: 0.43))
                    .frame(height: 1)
            }
    }
}

private struct BottomHUDView: View {
    var body: some View {
        hudContainer
            .overlay(alignment: .top) {
                Text("Bottom HUD")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color(red: 0.70, green: 0.78, blue: 0.86))
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .padding(.top, 10)
            }
            .overlay(alignment: .top) {
                Rectangle()
                    .fill(Color(red: 0.25, green: 0.34, blue: 0.43))
                    .frame(height: 1)
            }
    }
}

private var hudContainer: some View {
    Color(red: 0.08, green: 0.11, blue: 0.15)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
}
