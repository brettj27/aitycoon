import SpriteKit

final class DormRoomScene: SKScene {
    static let logicalSize = DormRoomNode.logicalSize
    private let dormRoomNode = DormRoomNode()

    override init(size: CGSize = DormRoomScene.logicalSize) {
        super.init(size: size)
        scaleMode = .aspectFit
        anchorPoint = CGPoint(x: 0.5, y: 0.5)
        backgroundColor = PixelArtStyle.Palette.darkOutside
    }

    required init?(coder aDecoder: NSCoder) {
        nil
    }

    override func didMove(to view: SKView) {
        view.ignoresSiblingOrder = true
        view.shouldCullNonVisibleNodes = true
        view.allowsTransparency = false
        view.backgroundColor = PixelArtStyle.Palette.darkOutside

        addDormRoomIfNeeded()
    }

    private func addDormRoomIfNeeded() {
        guard dormRoomNode.parent == nil else { return }
        addChild(dormRoomNode)
    }
}
