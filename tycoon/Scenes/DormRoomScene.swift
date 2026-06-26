import SpriteKit

final class DormRoomScene: SKScene {
    private enum Constants {
        static let movementSpeed: CGFloat = 75
        static let targetStoppingDistance: CGFloat = 4
        static let laptopMessage = "Start building your first AI product"
    }

    private let gameState: GameState
    private let cameraNode = SKCameraNode()
    private let player = PlayerNode()
    private var movementTarget: CGPoint?
    private var lastUpdateTime: TimeInterval = 0
    private var dialogueNode: SKNode?
    private var interactiveNodes: [InteractiveFurnitureNode] = []
    private var referencedAtlas: SKTextureAtlas?
    private var sceneConfigured = false

    init(gameState: GameState) {
        self.gameState = gameState
        super.init(size: DormRoomLayout.sceneSize)
        scaleMode = .aspectFit
        anchorPoint = .zero
        backgroundColor = PixelArtStyle.Palette.darkOutside
    }

    required init?(coder aDecoder: NSCoder) {
        nil
    }

    override func didMove(to view: SKView) {
        guard !sceneConfigured else { return }
        sceneConfigured = true
        view.ignoresSiblingOrder = true
        view.shouldCullNonVisibleNodes = true
        view.allowsTransparency = false

        configurePhysics()
        configureCamera()
        createOutsideBackground()
        createRoomBorder()
        createFloor()
        createWalls()
        createWindows()
        createWallDecorations()
        createBeds()
        createDeskArea()
        createSideFurniture()
        createDoorway()
        createPlayer()
        createHUD()
        configureAnimations()
    }

    override func update(_ currentTime: TimeInterval) {
        let deltaTime: TimeInterval
        if lastUpdateTime == 0 {
            deltaTime = 0
        } else {
            deltaTime = min(currentTime - lastUpdateTime, 1.0 / 30.0)
        }
        lastUpdateTime = currentTime
        updatePlayerMovement(deltaTime: CGFloat(deltaTime))
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let location = touches.first?.location(in: self) else { return }
        handleTouch(at: PixelArtStyle.pixelSnap(location))
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let location = touches.first?.location(in: self) else { return }
        setMovementTarget(PixelArtStyle.pixelSnap(location))
    }

    private func configurePhysics() {
        physicsWorld.gravity = .zero
    }

    private func configureCamera() {
        cameraNode.position = PixelArtStyle.pixelSnap(
            CGPoint(x: size.width / 2, y: size.height / 2)
        )
        addChild(cameraNode)
        camera = cameraNode
    }

    private func createOutsideBackground() {
        let outside = SKSpriteNode(
            texture: PixelArtStyle.filledTexture(size: DormRoomLayout.sceneSize, color: PixelArtStyle.Palette.darkOutside),
            size: DormRoomLayout.sceneSize
        )
        outside.position = CGPoint(x: size.width / 2, y: size.height / 2)
        outside.zPosition = PixelArtStyle.Layer.outside
        outside.name = "outsideBackground"
        addChild(outside)
    }

    private func createFloor() {
        addSprite(
            named: "dorm_floor",
            rect: DormRoomLayout.floorRect,
            zPosition: PixelArtStyle.Layer.floor,
            nodeName: "floor"
        )

        let wallBody = SKNode()
        wallBody.name = "roomWallCollision"
        wallBody.physicsBody = SKPhysicsBody(edgeLoopFrom: DormRoomLayout.floorRect)
        wallBody.physicsBody?.categoryBitMask = PhysicsCategory.wall
        wallBody.physicsBody?.collisionBitMask = PhysicsCategory.player
        addChild(wallBody)
    }

    private func createRoomBorder() {
        let room = DormRoomLayout.roomRect
        let doorway = DormRoomLayout.doorwayRect
        let outerThickness: CGFloat = 5
        let trimThickness: CGFloat = 3
        let bottomLeftWidth = doorway.minX - room.minX
        let bottomRightX = doorway.maxX
        let bottomRightWidth = room.maxX - doorway.maxX

        addBorderStrip(
            rect: CGRect(x: room.minX, y: room.maxY - outerThickness, width: room.width, height: outerThickness),
            color: PixelArtStyle.Palette.wallHighlight,
            nodeName: "topOuterBorder"
        )
        addBorderStrip(
            rect: CGRect(x: room.minX, y: room.minY, width: bottomLeftWidth, height: outerThickness),
            color: PixelArtStyle.Palette.wallHighlight,
            nodeName: "bottomLeftOuterBorder"
        )
        addBorderStrip(
            rect: CGRect(x: bottomRightX, y: room.minY, width: bottomRightWidth, height: outerThickness),
            color: PixelArtStyle.Palette.wallHighlight,
            nodeName: "bottomRightOuterBorder"
        )
        addBorderStrip(
            rect: CGRect(x: room.minX, y: room.minY, width: outerThickness, height: room.height),
            color: PixelArtStyle.Palette.wallHighlight,
            nodeName: "leftOuterBorder"
        )
        addBorderStrip(
            rect: CGRect(x: room.maxX - outerThickness, y: room.minY, width: outerThickness, height: room.height),
            color: PixelArtStyle.Palette.wallHighlight,
            nodeName: "rightOuterBorder"
        )

        addBorderStrip(
            rect: CGRect(x: room.minX + outerThickness, y: room.maxY - outerThickness - trimThickness, width: room.width - outerThickness * 2, height: trimThickness),
            color: PixelArtStyle.Palette.woodDarkest,
            nodeName: "topInnerTrim"
        )
        addBorderStrip(
            rect: CGRect(x: room.minX + outerThickness, y: room.minY + outerThickness, width: bottomLeftWidth - outerThickness, height: trimThickness),
            color: PixelArtStyle.Palette.woodDarkest,
            nodeName: "bottomLeftInnerTrim"
        )
        addBorderStrip(
            rect: CGRect(x: bottomRightX, y: room.minY + outerThickness, width: bottomRightWidth - outerThickness, height: trimThickness),
            color: PixelArtStyle.Palette.woodDarkest,
            nodeName: "bottomRightInnerTrim"
        )
        addBorderStrip(
            rect: CGRect(x: room.minX + outerThickness, y: room.minY + outerThickness, width: trimThickness, height: room.height - outerThickness * 2),
            color: PixelArtStyle.Palette.woodDarkest,
            nodeName: "leftInnerTrim"
        )
        addBorderStrip(
            rect: CGRect(x: room.maxX - outerThickness - trimThickness, y: room.minY + outerThickness, width: trimThickness, height: room.height - outerThickness * 2),
            color: PixelArtStyle.Palette.woodDarkest,
            nodeName: "rightInnerTrim"
        )
    }

    private func createWalls() {
        addSprite(
            named: "dorm_wall",
            rect: DormRoomLayout.wallRect,
            zPosition: PixelArtStyle.Layer.floorDetails,
            nodeName: "upperWall"
        )

        addSprite(
            named: "dorm_chair_rail",
            rect: DormRoomLayout.chairRailRect,
            zPosition: PixelArtStyle.Layer.decorations,
            nodeName: "chairRail"
        )

        addSprite(
            named: "dorm_baseboard",
            rect: DormRoomLayout.baseboardRect,
            zPosition: PixelArtStyle.Layer.decorations,
            nodeName: "baseboard"
        )

        addHighlight(rect: DormRoomLayout.leftWallHighlightRect)
        addHighlight(rect: DormRoomLayout.rightWallHighlightRect)
    }

    private func createWindows() {
        let leftWindow = addSprite(
            named: "dorm_window_01",
            rect: DormRoomLayout.leftWindowRect,
            zPosition: PixelArtStyle.Layer.decorations,
            nodeName: "leftWindow"
        )
        addAnimatedFoliage(to: leftWindow)

        let rightWindow = addSprite(
            named: "dorm_window_01",
            rect: DormRoomLayout.rightWindowRect,
            zPosition: PixelArtStyle.Layer.decorations,
            nodeName: "rightWindow"
        )
        addAnimatedFoliage(to: rightWindow)
    }

    private func createWallDecorations() {
        addSprite(
            named: "dorm_pennant",
            rect: DormRoomLayout.pennantRect,
            zPosition: PixelArtStyle.Layer.decorations,
            nodeName: "pennant"
        )

        addSprite(
            named: "dorm_poster",
            rect: DormRoomLayout.posterRect,
            zPosition: PixelArtStyle.Layer.decorations,
            nodeName: "poster"
        )
    }

    private func createBeds() {
        addFurniture(
            named: "dorm_bed_blue",
            rect: DormRoomLayout.leftBedRect,
            nodeName: "leftBed",
            blocksMovement: true
        )
        addFurniture(
            named: "dorm_bed_green",
            rect: DormRoomLayout.rightBedRect,
            nodeName: "rightBed",
            blocksMovement: true
        )
    }

    private func createDeskArea() {
        addFurniture(
            named: "dorm_desk",
            rect: DormRoomLayout.deskRect,
            nodeName: "sharedDesk",
            blocksMovement: true
        )
        addFurniture(
            named: "dorm_drawers",
            rect: DormRoomLayout.leftDrawerRect,
            nodeName: "leftDrawerUnit",
            blocksMovement: true
        )
        addFurniture(
            named: "dorm_drawers",
            rect: DormRoomLayout.rightDrawerRect,
            nodeName: "rightDrawerUnit",
            blocksMovement: true
        )
        addFurniture(
            named: "dorm_chair",
            rect: DormRoomLayout.leftChairRect,
            nodeName: "leftChair",
            blocksMovement: true
        )
        addFurniture(
            named: "dorm_chair",
            rect: DormRoomLayout.rightChairRect,
            nodeName: "rightChair",
            blocksMovement: true
        )

        addDeskObjects()
    }

    private func addDeskObjects() {
        addSprite(
            named: "dorm_picture_frame",
            rect: DormRoomLayout.pictureFrameRect,
            zPosition: PixelArtStyle.Layer.decorations,
            nodeName: "pictureFrame"
        )
        addLaptop(
            namedPrefix: "laptop_left",
            position: DormRoomLayout.leftLaptopPosition,
            size: CGSize(width: 30, height: 20),
            nodeName: "leftLaptop",
            initialDelay: 0
        )
        addSprite(
            named: "dorm_mug_white",
            rect: DormRoomLayout.whiteMugRect,
            zPosition: PixelArtStyle.Layer.decorations,
            nodeName: "whiteCoffeeMug"
        )
        addSteam(at: DormRoomLayout.steamPosition)
        addSprite(
            named: "dorm_books",
            rect: DormRoomLayout.booksRect,
            zPosition: PixelArtStyle.Layer.decorations,
            nodeName: "books"
        )
        addSprite(
            named: "dorm_desk_plant",
            rect: DormRoomLayout.deskPlantRect,
            zPosition: PixelArtStyle.Layer.decorations,
            nodeName: "deskPlant"
        )
        addLaptop(
            namedPrefix: "laptop_right",
            position: DormRoomLayout.rightLaptopPosition,
            size: CGSize(width: 30, height: 20),
            nodeName: "rightLaptop",
            initialDelay: 0.35
        )
        addSprite(
            named: "dorm_mug_striped",
            rect: DormRoomLayout.stripedMugRect,
            zPosition: PixelArtStyle.Layer.decorations,
            nodeName: "stripedMug"
        )
    }

    private func createSideFurniture() {
        addFurniture(
            named: "dorm_dresser",
            rect: DormRoomLayout.leftDresserRect,
            nodeName: "leftDresser",
            blocksMovement: true
        )
        addSprite(
            named: "dorm_large_plant",
            rect: DormRoomLayout.largePlantRect,
            zPosition: PixelArtStyle.Layer.decorations,
            nodeName: "largePlant"
        )
        addSprite(
            named: "dorm_backpack",
            rect: DormRoomLayout.backpackRect,
            zPosition: PixelArtStyle.Layer.furniture,
            nodeName: "backpack"
        )

        addFurniture(
            named: "dorm_dresser",
            rect: DormRoomLayout.rightDresserRect,
            nodeName: "rightDresser",
            blocksMovement: true
        )
        addSprite(
            named: "dorm_box",
            rect: DormRoomLayout.movingBoxRect,
            zPosition: PixelArtStyle.Layer.decorations,
            nodeName: "movingBox"
        )
        addSprite(
            named: "dorm_trash",
            rect: DormRoomLayout.trashCanRect,
            zPosition: PixelArtStyle.Layer.furniture,
            nodeName: "trashCan"
        )
    }

    private func createDoorway() {
        addSprite(
            named: "dorm_door",
            rect: DormRoomLayout.doorwayRect,
            zPosition: PixelArtStyle.Layer.foreground + 1,
            nodeName: "doorway"
        )
        addSprite(
            named: "dorm_threshold",
            rect: DormRoomLayout.thresholdRect,
            zPosition: PixelArtStyle.Layer.foreground + 1,
            nodeName: "thresholdMat"
        )
    }

    private func createPlayer() {
        player.position = PixelArtStyle.pixelSnap(DormRoomLayout.playerSpawn)
        player.updateAnimation(direction: .up, moving: false)
        addChild(player)
    }

    private func createHUD() {
        let containerSize = CGSize(width: 112, height: 32)
        let background = SKSpriteNode(
            texture: PixelArtStyle.filledTexture(
                size: containerSize,
                color: PixelArtStyle.Palette.uiBrown,
                outline: PixelArtStyle.Palette.darkOutline
            ),
            size: containerSize
        )
        background.name = "hud"
        background.zPosition = PixelArtStyle.Layer.hud
        background.position = CGPoint(x: -size.width / 2 + 64, y: size.height / 2 - 19)

        let accent = SKSpriteNode(
            texture: PixelArtStyle.filledTexture(size: CGSize(width: 4, height: 24), color: PixelArtStyle.Palette.uiAccent),
            size: CGSize(width: 4, height: 24)
        )
        accent.position = CGPoint(x: -48, y: 0)
        accent.zPosition = PixelArtStyle.Layer.hud + 1
        background.addChild(accent)

        let nameLabel = makeLabel(text: gameState.companyName, size: 9, horizontalAlignment: .left)
        nameLabel.position = CGPoint(x: -39, y: 3)
        background.addChild(nameLabel)

        let cashLabel = makeLabel(text: "$\(gameState.cash)", size: 8, horizontalAlignment: .left)
        cashLabel.position = CGPoint(x: -39, y: -10)
        background.addChild(cashLabel)

        cameraNode.addChild(background)
    }

    private func configureAnimations() {
        referencedAtlas = SKTextureAtlas(named: "DormRoom")
        referencedAtlas?.preload(completionHandler: {})
    }

    @discardableResult
    private func addSprite(
        named textureName: String,
        rect: CGRect,
        zPosition: CGFloat,
        nodeName: String
    ) -> SKSpriteNode {
        let texture = PixelArtStyle.loadPixelTexture(named: textureName, size: rect.size)
        let node = SKSpriteNode(texture: texture, size: rect.size)
        node.name = nodeName
        node.position = PixelArtStyle.pixelSnap(CGPoint(x: rect.midX, y: rect.midY))
        node.zPosition = zPosition
        addChild(node)
        return node
    }

    @discardableResult
    private func addFurniture(
        named textureName: String,
        rect: CGRect,
        nodeName: String,
        blocksMovement: Bool
    ) -> SKSpriteNode {
        addContactShadow(for: rect)
        let node = addSprite(
            named: textureName,
            rect: rect,
            zPosition: PixelArtStyle.Layer.furniture,
            nodeName: nodeName
        )
        if blocksMovement {
            addCollisionBody(to: node, size: rect.size)
        }
        return node
    }

    private func addCollisionBody(to node: SKNode, size: CGSize) {
        node.physicsBody = SKPhysicsBody(rectangleOf: size)
        node.physicsBody?.isDynamic = false
        node.physicsBody?.categoryBitMask = PhysicsCategory.furniture
        node.physicsBody?.collisionBitMask = PhysicsCategory.player
        node.physicsBody?.contactTestBitMask = PhysicsCategory.none
    }

    private func addContactShadow(for rect: CGRect) {
        let shadowRect = rect.offsetBy(dx: 3, dy: -4)
        let shadow = SKSpriteNode(
            texture: PixelArtStyle.filledTexture(
                size: shadowRect.size,
                color: PixelArtStyle.Palette.deepShadow.withAlphaComponent(0.36)
            ),
            size: shadowRect.size
        )
        shadow.name = "contactShadow"
        shadow.position = PixelArtStyle.pixelSnap(CGPoint(x: shadowRect.midX, y: shadowRect.midY))
        shadow.zPosition = PixelArtStyle.Layer.shadows
        addChild(shadow)
    }

    private func addHighlight(rect: CGRect) {
        let node = SKSpriteNode(
            texture: PixelArtStyle.filledTexture(size: rect.size, color: PixelArtStyle.Palette.wallHighlight),
            size: rect.size
        )
        node.position = PixelArtStyle.pixelSnap(CGPoint(x: rect.midX, y: rect.midY))
        node.zPosition = PixelArtStyle.Layer.decorations
        addChild(node)
    }

    private func addBorderStrip(rect: CGRect, color: UIColor, nodeName: String) {
        let node = SKSpriteNode(
            texture: PixelArtStyle.filledTexture(size: rect.size, color: color),
            size: rect.size
        )
        node.name = nodeName
        node.position = PixelArtStyle.pixelSnap(CGPoint(x: rect.midX, y: rect.midY))
        node.zPosition = PixelArtStyle.Layer.foreground
        addChild(node)
    }

    private func addLaptop(
        namedPrefix: String,
        position: CGPoint,
        size: CGSize,
        nodeName: String,
        initialDelay: TimeInterval
    ) {
        let frames = (1...4).map {
            PixelArtStyle.loadPixelTexture(named: "\(namedPrefix)_0\($0)", size: size)
        }
        let laptop = InteractiveFurnitureNode(
            texture: frames[0],
            size: size,
            interactionMessage: Constants.laptopMessage,
            interactionPoint: position
        )
        laptop.name = nodeName
        laptop.position = PixelArtStyle.pixelSnap(position)
        laptop.zPosition = PixelArtStyle.Layer.decorations
        laptop.physicsBody = SKPhysicsBody(rectangleOf: size)
        laptop.physicsBody?.isDynamic = false
        laptop.physicsBody?.categoryBitMask = PhysicsCategory.interactive
        laptop.physicsBody?.collisionBitMask = PhysicsCategory.none
        laptop.physicsBody?.contactTestBitMask = PhysicsCategory.player
        addChild(laptop)
        interactiveNodes.append(laptop)

        let animation = SKAction.repeatForever(
            SKAction.animate(with: frames, timePerFrame: 0.18, resize: false, restore: true)
        )
        laptop.run(SKAction.sequence([.wait(forDuration: initialDelay), animation]), withKey: "laptopScreen")

        let cursor = SKSpriteNode(
            texture: PixelArtStyle.filledTexture(size: CGSize(width: 2, height: 4), color: PixelArtStyle.Palette.wallHighlight),
            size: CGSize(width: 2, height: 4)
        )
        cursor.position = CGPoint(x: size.width / 2 - 8, y: 2)
        cursor.zPosition = PixelArtStyle.Layer.foreground
        laptop.addChild(cursor)
        cursor.run(
            SKAction.repeatForever(
                SKAction.sequence([
                    .unhide(),
                    .wait(forDuration: 0.55),
                    .hide(),
                    .wait(forDuration: 0.35)
                ])
            ),
            withKey: "cursorBlink"
        )
    }

    private func addAnimatedFoliage(to window: SKSpriteNode) {
        let size = CGSize(width: 48, height: 7)
        let foliage = SKSpriteNode(
            texture: PixelArtStyle.loadPixelTexture(named: "window_foliage_01", size: size),
            size: size
        )
        foliage.position = CGPoint(x: 0, y: -9)
        foliage.zPosition = PixelArtStyle.Layer.foreground
        window.addChild(foliage)

        let frames = (1...3).map {
            PixelArtStyle.loadPixelTexture(named: "window_foliage_0\($0)", size: size)
        }
        foliage.run(
            SKAction.repeatForever(SKAction.animate(with: frames, timePerFrame: 0.4, resize: false, restore: true)),
            withKey: "foliageMovement"
        )
    }

    private func addSteam(at position: CGPoint) {
        let size = CGSize(width: 16, height: 14)
        let steam = SKSpriteNode(
            texture: PixelArtStyle.loadPixelTexture(named: "coffee_steam_01", size: size),
            size: size
        )
        steam.position = PixelArtStyle.pixelSnap(position)
        steam.zPosition = PixelArtStyle.Layer.foreground
        addChild(steam)

        let frames = (1...3).map {
            PixelArtStyle.loadPixelTexture(named: "coffee_steam_0\($0)", size: size)
        }
        steam.run(
            SKAction.repeatForever(
                SKAction.sequence([
                    SKAction.animate(with: frames, timePerFrame: 0.18, resize: false, restore: true),
                    .wait(forDuration: 1.1)
                ])
            ),
            withKey: "coffeeSteam"
        )
    }

    private func handleTouch(at point: CGPoint) {
        if let interactive = interactiveNode(at: point), interactive.canInteract(playerPosition: player.position) {
            showDialogue(text: interactive.interactionMessage)
            movementTarget = nil
            player.updateAnimation(direction: player.facingDirection, moving: false)
            return
        }

        setMovementTarget(point)
    }

    private func interactiveNode(at point: CGPoint) -> InteractiveFurnitureNode? {
        nodes(at: point).compactMap { node in
            if let interactive = node as? InteractiveFurnitureNode {
                return interactive
            }
            return node.parent as? InteractiveFurnitureNode
        }.first
    }

    private func setMovementTarget(_ point: CGPoint) {
        guard DormRoomLayout.isPointWalkable(point) else {
            movementTarget = nil
            return
        }
        dialogueNode?.removeFromParent()
        dialogueNode = nil
        movementTarget = point
    }

    private func updatePlayerMovement(deltaTime: CGFloat) {
        guard let target = movementTarget else {
            player.updateAnimation(direction: player.facingDirection, moving: false)
            return
        }

        let delta = CGVector(dx: target.x - player.position.x, dy: target.y - player.position.y)
        let distance = hypot(delta.dx, delta.dy)
        guard distance > Constants.targetStoppingDistance else {
            movementTarget = nil
            player.position = PixelArtStyle.pixelSnap(player.position)
            player.updateAnimation(direction: player.facingDirection, moving: false)
            return
        }

        let step = min(Constants.movementSpeed * deltaTime, distance)
        let nextPosition = PixelArtStyle.pixelSnap(
            CGPoint(
                x: player.position.x + delta.dx / distance * step,
                y: player.position.y + delta.dy / distance * step
            )
        )

        guard DormRoomLayout.isPointWalkable(nextPosition) else {
            movementTarget = nil
            player.updateAnimation(direction: player.facingDirection, moving: false)
            return
        }

        player.position = nextPosition
        player.zPosition = PixelArtStyle.Layer.player
        player.updateAnimation(direction: direction(for: delta), moving: true)
    }

    private func direction(for delta: CGVector) -> PlayerNode.Direction {
        if abs(delta.dx) > abs(delta.dy) {
            return delta.dx < 0 ? .left : .right
        }
        return delta.dy < 0 ? .down : .up
    }

    private func showDialogue(text: String) {
        dialogueNode?.removeFromParent()

        let root = SKNode()
        root.zPosition = PixelArtStyle.Layer.dialogue
        root.position = CGPoint(x: 0, y: -size.height / 2 + 54)

        let outerSize = CGSize(width: 300, height: 48)
        let outer = SKSpriteNode(
            texture: PixelArtStyle.filledTexture(
                size: outerSize,
                color: PixelArtStyle.Palette.uiBrown,
                outline: PixelArtStyle.Palette.darkOutline
            ),
            size: outerSize
        )
        outer.zPosition = PixelArtStyle.Layer.dialogue
        root.addChild(outer)

        let inner = SKSpriteNode(
            texture: PixelArtStyle.filledTexture(
                size: CGSize(width: 288, height: 36),
                color: PixelArtStyle.Palette.uiBrown,
                outline: PixelArtStyle.Palette.uiCream
            ),
            size: CGSize(width: 288, height: 36)
        )
        inner.zPosition = PixelArtStyle.Layer.dialogue + 1
        root.addChild(inner)

        let highlight = SKSpriteNode(
            texture: PixelArtStyle.filledTexture(size: CGSize(width: 286, height: 1), color: PixelArtStyle.Palette.wallHighlight),
            size: CGSize(width: 286, height: 1)
        )
        highlight.position = CGPoint(x: 0, y: 17)
        highlight.zPosition = PixelArtStyle.Layer.dialogue + 2
        root.addChild(highlight)

        let accent = SKSpriteNode(
            texture: PixelArtStyle.filledTexture(size: CGSize(width: 8, height: 8), color: PixelArtStyle.Palette.uiAccent),
            size: CGSize(width: 8, height: 8)
        )
        accent.position = CGPoint(x: -130, y: 0)
        accent.zPosition = PixelArtStyle.Layer.dialogue + 2
        root.addChild(accent)

        let label = makeLabel(text: text, size: 12, horizontalAlignment: .left)
        label.position = CGPoint(x: -116, y: -5)
        label.zPosition = PixelArtStyle.Layer.dialogue + 3
        root.addChild(label)

        cameraNode.addChild(root)
        dialogueNode = root
    }

    private func makeLabel(
        text: String,
        size: CGFloat,
        horizontalAlignment: SKLabelHorizontalAlignmentMode
    ) -> SKLabelNode {
        let label = SKLabelNode(fontNamed: "Menlo-Bold")
        label.text = text
        label.fontSize = size
        label.fontColor = PixelArtStyle.Palette.uiCream
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = horizontalAlignment
        label.zPosition = PixelArtStyle.Layer.hud + 1
        return label
    }
}
