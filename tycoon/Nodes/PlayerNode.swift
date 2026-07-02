import SpriteKit

final class PlayerNode: SKSpriteNode {
    enum Direction: String {
        case down
        case up
        case left
        case right
    }

    private enum AnimationConstants {
        static let spriteSheetName = "player_sprite_sheet"
        static let columns = 4
        static let rows = 5
        static let walkFrameDuration: TimeInterval = 0.12
    }

    private struct AnimationSet {
        let idle: [Direction: SKTexture]
        let walk: [Direction: [SKTexture]]
    }

    private(set) var facingDirection: Direction = .down
    private var isWalking = false
    private let playerSize = CGSize(width: 54, height: 78)
    private static let animations = PlayerNode.loadAnimations()

    init() {
        let texture = Self.animations.idle[.down]
        super.init(texture: texture, color: .clear, size: playerSize)
        name = "player"
        zPosition = PixelArtStyle.Layer.player
        anchorPoint = CGPoint(x: 0.5, y: 0.28)
        physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: 14, height: 10), center: CGPoint(x: 0, y: 4))
        physicsBody?.categoryBitMask = PhysicsCategory.player
        physicsBody?.collisionBitMask = PhysicsCategory.wall | PhysicsCategory.furniture
        physicsBody?.contactTestBitMask = PhysicsCategory.interactive
        physicsBody?.affectedByGravity = false
        physicsBody?.allowsRotation = false
        physicsBody?.linearDamping = 1
    }

    required init?(coder aDecoder: NSCoder) {
        nil
    }

    func updateAnimation(direction: Direction, moving: Bool) {
        guard direction != facingDirection || moving != isWalking else { return }

        facingDirection = direction
        isWalking = moving
        removeAction(forKey: "playerAnimation")

        if moving {
            let textures = walkingTextures(for: direction)
            let animation = SKAction.repeatForever(
                SKAction.animate(
                    with: textures,
                    timePerFrame: AnimationConstants.walkFrameDuration,
                    resize: false,
                    restore: false
                )
            )
            run(animation, withKey: "playerAnimation")
        } else {
            texture = idleTexture(for: direction)
        }
    }

    private func idleTexture(for direction: Direction) -> SKTexture {
        Self.animations.idle[direction] ?? Self.animations.idle[.down]!
    }

    private func walkingTextures(for direction: Direction) -> [SKTexture] {
        Self.animations.walk[direction] ?? [idleTexture(for: direction)]
    }

    private static func loadAnimations() -> AnimationSet {
        let sheet = SKTexture(imageNamed: AnimationConstants.spriteSheetName)
        sheet.filteringMode = .nearest

        let idle: [Direction: SKTexture] = [
            .down: texture(from: sheet, column: 0, row: 0),
            .up: texture(from: sheet, column: 1, row: 0),
            .left: texture(from: sheet, column: 2, row: 0),
            .right: texture(from: sheet, column: 3, row: 0)
        ]

        let walk: [Direction: [SKTexture]] = [
            .down: walkingRow(from: sheet, row: 1),
            .up: walkingRow(from: sheet, row: 2),
            .left: walkingRow(from: sheet, row: 3),
            .right: walkingRow(from: sheet, row: 4)
        ]

        idle.values.forEach { $0.filteringMode = .nearest }
        walk.values.flatMap { $0 }.forEach { $0.filteringMode = .nearest }

        return AnimationSet(idle: idle, walk: walk)
    }

    private static func walkingRow(from sheet: SKTexture, row: Int) -> [SKTexture] {
        (0..<AnimationConstants.columns).map { column in
            texture(from: sheet, column: column, row: row)
        }
    }

    private static func texture(from sheet: SKTexture, column: Int, row: Int) -> SKTexture {
        let frameWidth = 1 / CGFloat(AnimationConstants.columns)
        let frameHeight = 1 / CGFloat(AnimationConstants.rows)

        let rect = CGRect(
            x: CGFloat(column) * frameWidth,
            y: 1 - CGFloat(row + 1) * frameHeight,
            width: frameWidth,
            height: frameHeight
        )

        let texture = SKTexture(rect: rect, in: sheet)
        texture.filteringMode = .nearest
        return texture
    }
}
