import SpriteKit
import UIKit

final class DormRoomNode: SKNode {
    static let logicalSize = CGSize(width: 496, height: 416)

    private enum Constants {
        static let shellAssetName = "dorm_room_shell"
        static let shellNodeName = "dormRoomShell"
    }

    override init() {
        super.init()
        addRoomShell()
    }

    required init?(coder aDecoder: NSCoder) {
        nil
    }

    private func addRoomShell() {
        let texture = SKTexture(imageNamed: Constants.shellAssetName)
        texture.filteringMode = .nearest

        let shell = SKSpriteNode(texture: texture)
        shell.name = Constants.shellNodeName
        shell.anchorPoint = CGPoint(x: 0.5, y: 0.5)
        shell.position = .zero
        shell.zPosition = 0
        addChild(shell)
    }
}
