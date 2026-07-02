import SpriteKit
import UIKit

final class WorldScene: SKScene {
    static let defaultSize = CGSize(width: 512, height: 640)

    private let gameBackgroundColor = SKColor(
        red: 6 / 255,
        green: 24 / 255,
        blue: 55 / 255,
        alpha: 1
    )
    private let glowColor = SKColor(
        red: 42 / 255,
        green: 94 / 255,
        blue: 155 / 255,
        alpha: 1
    )
    private let referenceCanvasWidth: CGFloat = 496
    private let topWallReferenceHeight: CGFloat = 141
    private let sideWallBottomCapReferenceHeight: CGFloat = 26
    private let dormBottomGapRatio: CGFloat = 40.0 / 640.0
    private let floorReferenceX: CGFloat = 29
    private let floorReferenceWidth: CGFloat = 439
    private let bottomWallReferenceX: CGFloat = 29
    private let bottomWallReferenceWidth: CGFloat = 439
    private let bottomWallDoorReferenceX: CGFloat = 168
    private let bottomWallDoorReferenceWidth: CGFloat = 102
    private let maximumShellOverlapPixels: CGFloat = 1
    private let tableXRatio: CGFloat = 0.50
    private let tableYRatio: CGFloat = 1
    private let tableScaleMultiplier: CGFloat = 0.2
    private let tableVisibleMinX: CGFloat = 203
    private let tableVisibleMaxX: CGFloat = 1342
    private let tableVisibleMinY: CGFloat = 247
    private let tableVisibleMaxY: CGFloat = 718
    private let tableDeskTopInset: CGFloat = 347
    private let leftBedXRatio: CGFloat = 0.0
    private let leftBedYRatio: CGFloat = 1.0
    private let leftBedScaleMultiplier: CGFloat = 0.15
    private let leftBedVisibleMinX: CGFloat = 224
    private let leftBedVisibleMaxX: CGFloat = 799
    private let leftBedVisibleMinY: CGFloat = 115
    private let leftBedVisibleMaxY: CGFloat = 1258
    private let leftBedBodyTopInset: CGFloat = 143
    private let playerDoorSpawnYOffset: CGFloat = 18
    private let playerMoveSpeed: CGFloat = 120
    private let destinationTolerance: CGFloat = 3
    private let playerFootprintSize = CGSize(width: 14, height: 10)

    private let backgroundLayer = SKNode()
    private let solidBackgroundNode: SKSpriteNode
    private let glowNode = SKShapeNode()
    private let roomContainer = SKNode()
    private let topWallNode = SKSpriteNode()
    private let leftWallNode = SKSpriteNode()
    private let rightWallNode = SKSpriteNode()
    private let bottomAssembly = SKNode()
    private let leftWallBottomCornerNode = SKSpriteNode()
    private let rightWallBottomCornerNode = SKSpriteNode()
    private let floorNode = SKSpriteNode()
    private let tableNode = SKSpriteNode()
    private let leftBedNode = SKSpriteNode()
    private let bottomWallNode = SKSpriteNode()
    private let playerNode = PlayerNode()

    private var sceneConfigured = false
    private var hasConfiguredTopWall = false
    private var hasMovedPlayerFromSpawn = false
    private var playerDestination: CGPoint?
    private var lastUpdateTime: TimeInterval?
    private var currentFloorFrame = CGRect.zero
    private var furnitureCollisionFrames: [CGRect] = []

    override init(size: CGSize = WorldScene.defaultSize) {
        solidBackgroundNode = SKSpriteNode(color: gameBackgroundColor, size: .zero)

        super.init(size: size)
        scaleMode = .resizeFill
        anchorPoint = .zero
        backgroundColor = gameBackgroundColor
    }

    required init?(coder aDecoder: NSCoder) {
        nil
    }

    override func didMove(to view: SKView) {
        super.didMove(to: view)

        view.ignoresSiblingOrder = true
        view.shouldCullNonVisibleNodes = true
        view.allowsTransparency = false
        view.backgroundColor = gameBackgroundColor

        configureSceneIfNeeded()
        configureRoomContainer()
        configureTopWall()
        configureSideWalls()
        configureFloor()
        configureLeftBed()
        configureTable()
        configureBottomWall()
        configurePlayer()
        layoutBackground()
        layoutDormShell()
    }

    override func didChangeSize(_ oldSize: CGSize) {
        super.didChangeSize(oldSize)
        guard sceneConfigured else { return }

        layoutBackground()
        layoutDormShell()
    }

    override func update(_ currentTime: TimeInterval) {
        defer { lastUpdateTime = currentTime }

        guard let lastUpdateTime else {
            playerNode.updateAnimation(direction: playerNode.facingDirection, moving: false)
            updatePlayerDepth()
            return
        }

        let deltaTime = min(CGFloat(currentTime - lastUpdateTime), 1 / 20)
        updatePlayerMovement(deltaTime: deltaTime)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }

        let location = touch.location(in: roomContainer)
        setPlayerDestinationIfValid(location)
    }

    private func configureSceneIfNeeded() {
        guard !sceneConfigured else { return }
        sceneConfigured = true

        backgroundLayer.name = "backgroundLayer"

        backgroundLayer.zPosition = -100
        solidBackgroundNode.zPosition = -100
        glowNode.zPosition = -90

        glowNode.fillColor = glowColor.withAlphaComponent(0.18)
        glowNode.strokeColor = .clear
        glowNode.lineWidth = 0
        glowNode.isUserInteractionEnabled = false

        backgroundLayer.addChild(solidBackgroundNode)
        backgroundLayer.addChild(glowNode)

        addChild(backgroundLayer)
    }

    private func configureRoomContainer() {
        guard roomContainer.parent == nil else { return }

        roomContainer.name = "roomContainer"
        roomContainer.position = .zero
        roomContainer.xScale = 1
        roomContainer.yScale = 1
        roomContainer.zPosition = 10

        addChild(roomContainer)

        bottomAssembly.name = "bottomAssembly"
        bottomAssembly.position = .zero
        bottomAssembly.xScale = 1
        bottomAssembly.yScale = 1
        bottomAssembly.zPosition = 10
        bottomAssembly.isUserInteractionEnabled = false

        roomContainer.addChild(bottomAssembly)
    }

    private func configureTopWall() {
        guard !hasConfiguredTopWall else { return }
        hasConfiguredTopWall = true

        let texture = SKTexture(imageNamed: "dorm_top_wall")
        texture.filteringMode = .nearest

        topWallNode.name = "topWallNode"
        topWallNode.texture = texture
        topWallNode.anchorPoint = CGPoint(x: 0.5, y: 1.0)
        topWallNode.zPosition = 20
        topWallNode.xScale = 1
        topWallNode.yScale = 1
        topWallNode.isUserInteractionEnabled = false

        roomContainer.addChild(topWallNode)
    }

    private func configureSideWalls() {
        guard leftWallNode.parent == nil,
              rightWallNode.parent == nil,
              leftWallBottomCornerNode.parent == nil,
              rightWallBottomCornerNode.parent == nil else {
            return
        }

        let leftTexture = SKTexture(imageNamed: "dorm_left_wall")
        let rightTexture = SKTexture(imageNamed: "dorm_right_wall")

        leftTexture.filteringMode = .nearest
        rightTexture.filteringMode = .nearest

        let leftTextureSize = leftTexture.size()
        let rightTextureSize = rightTexture.size()
        let leftCornerRatio = min(1, sideWallBottomCapReferenceHeight / max(1, leftTextureSize.height))
        let rightCornerRatio = min(1, sideWallBottomCapReferenceHeight / max(1, rightTextureSize.height))
        let leftWallBodyTexture = SKTexture(
            rect: CGRect(x: 0, y: leftCornerRatio, width: 1, height: 1 - leftCornerRatio),
            in: leftTexture
        )
        let rightWallBodyTexture = SKTexture(
            rect: CGRect(x: 0, y: rightCornerRatio, width: 1, height: 1 - rightCornerRatio),
            in: rightTexture
        )
        let leftCornerTexture = SKTexture(
            rect: CGRect(x: 0, y: 0, width: 1, height: leftCornerRatio),
            in: leftTexture
        )
        let rightCornerTexture = SKTexture(
            rect: CGRect(x: 0, y: 0, width: 1, height: rightCornerRatio),
            in: rightTexture
        )

        leftWallBodyTexture.filteringMode = .nearest
        rightWallBodyTexture.filteringMode = .nearest
        leftCornerTexture.filteringMode = .nearest
        rightCornerTexture.filteringMode = .nearest

        leftWallNode.name = "leftWallNode"
        rightWallNode.name = "rightWallNode"
        leftWallBottomCornerNode.name = "leftWallBottomCornerNode"
        rightWallBottomCornerNode.name = "rightWallBottomCornerNode"

        leftWallNode.texture = leftWallBodyTexture
        rightWallNode.texture = rightWallBodyTexture
        leftWallBottomCornerNode.texture = leftCornerTexture
        rightWallBottomCornerNode.texture = rightCornerTexture

        leftWallNode.anchorPoint = CGPoint(x: 0.5, y: 0.0)
        rightWallNode.anchorPoint = CGPoint(x: 0.5, y: 0.0)
        leftWallBottomCornerNode.anchorPoint = CGPoint(x: 0.5, y: 1.0)
        rightWallBottomCornerNode.anchorPoint = CGPoint(x: 0.5, y: 1.0)

        leftWallNode.zPosition = 20
        rightWallNode.zPosition = 20
        leftWallBottomCornerNode.zPosition = 20
        rightWallBottomCornerNode.zPosition = 20

        topWallNode.zPosition = 20

        leftWallNode.xScale = 1
        leftWallNode.yScale = 1
        rightWallNode.xScale = 1
        rightWallNode.yScale = 1
        bottomAssembly.xScale = 1
        bottomAssembly.yScale = 1
        leftWallBottomCornerNode.xScale = 1
        leftWallBottomCornerNode.yScale = 1
        rightWallBottomCornerNode.xScale = 1
        rightWallBottomCornerNode.yScale = 1

        leftWallNode.isUserInteractionEnabled = false
        rightWallNode.isUserInteractionEnabled = false
        leftWallBottomCornerNode.isUserInteractionEnabled = false
        rightWallBottomCornerNode.isUserInteractionEnabled = false

        roomContainer.addChild(leftWallNode)
        roomContainer.addChild(rightWallNode)
        bottomAssembly.addChild(leftWallBottomCornerNode)
        bottomAssembly.addChild(rightWallBottomCornerNode)
    }

    private func configureFloor() {
        guard floorNode.parent == nil else { return }

        let texture = SKTexture(imageNamed: "dorm_floor")
        texture.filteringMode = .nearest

        floorNode.name = "floorNode"
        floorNode.texture = texture
        floorNode.anchorPoint = CGPoint(x: 0.5, y: 1.0)
        floorNode.zPosition = 0
        floorNode.xScale = 1
        floorNode.yScale = 1
        floorNode.isUserInteractionEnabled = false

        roomContainer.addChild(floorNode)
    }

    private func configureTable() {
        guard tableNode.parent == nil else { return }

        let texture = SKTexture(imageNamed: "dorm_table")
        texture.filteringMode = .nearest

        tableNode.name = "tableNode"
        tableNode.texture = texture
        tableNode.anchorPoint = CGPoint(x: 0.5, y: 1.0)
        tableNode.zPosition = 30
        tableNode.xScale = 1
        tableNode.yScale = 1
        tableNode.isUserInteractionEnabled = false

        roomContainer.addChild(tableNode)
    }

    private func configureLeftBed() {
        guard leftBedNode.parent == nil else { return }

        let texture = SKTexture(imageNamed: "dorm_left_bed")
        texture.filteringMode = .nearest

        leftBedNode.name = "leftBedNode"
        leftBedNode.texture = texture
        leftBedNode.anchorPoint = CGPoint(x: 0.0, y: 1.0)
        leftBedNode.zPosition = 30
        leftBedNode.xScale = 1
        leftBedNode.yScale = 1
        leftBedNode.isUserInteractionEnabled = false

        roomContainer.addChild(leftBedNode)
    }

    private func configureBottomWall() {
        guard bottomWallNode.parent == nil else { return }

        let texture = SKTexture(imageNamed: "dorm_bottom_wall")
        texture.filteringMode = .nearest

        bottomWallNode.name = "bottomWallNode"
        bottomWallNode.texture = texture
        bottomWallNode.anchorPoint = CGPoint(x: 0.5, y: 1.0)
        bottomWallNode.zPosition = 20
        bottomWallNode.xScale = 1
        bottomWallNode.yScale = 1
        bottomWallNode.isUserInteractionEnabled = false

        bottomAssembly.addChild(bottomWallNode)
    }

    private func configurePlayer() {
        guard playerNode.parent == nil else { return }

        playerNode.name = "playerNode"
        playerNode.xScale = 1
        playerNode.yScale = 1
        playerNode.isUserInteractionEnabled = false
        roomContainer.addChild(playerNode)
    }

    private func layoutBackground() {
        let sceneCenter = CGPoint(x: size.width / 2, y: size.height / 2)

        solidBackgroundNode.position = sceneCenter
        solidBackgroundNode.size = size

        let glowSize = CGSize(
            width: size.width * 1.08,
            height: size.height * 0.72
        )
        glowNode.path = CGPath(
            ellipseIn: CGRect(
                x: -glowSize.width / 2,
                y: -glowSize.height / 2,
                width: glowSize.width,
                height: glowSize.height
            ),
            transform: nil
        )
        glowNode.position = sceneCenter
    }

    private func snapToDevicePixel(_ value: CGFloat) -> CGFloat {
        let screenScale = UIScreen.main.scale
        return round(value * screenScale) / screenScale
    }

    private func snapPositionToDevicePixel(_ node: SKNode) {
        node.position = CGPoint(
            x: snapToDevicePixel(node.position.x),
            y: snapToDevicePixel(node.position.y)
        )
    }

    private func layoutDormShell() {
        guard
            let topTexture = topWallNode.texture,
            let leftTexture = leftWallNode.texture,
            let rightTexture = rightWallNode.texture,
            let leftCornerTexture = leftWallBottomCornerNode.texture,
            let rightCornerTexture = rightWallBottomCornerNode.texture,
            let floorTexture = floorNode.texture,
            let leftBedTexture = leftBedNode.texture,
            let tableTexture = tableNode.texture,
            let bottomWallTexture = bottomWallNode.texture
        else {
            return
        }

        let topTextureSize = topTexture.size()
        let leftTextureSize = leftTexture.size()
        let rightTextureSize = rightTexture.size()
        let leftCornerTextureSize = leftCornerTexture.size()
        let rightCornerTextureSize = rightCornerTexture.size()
        let floorTextureSize = floorTexture.size()
        let leftBedTextureSize = leftBedTexture.size()
        let tableTextureSize = tableTexture.size()
        let bottomWallTextureSize = bottomWallTexture.size()

        guard
            topTextureSize.width > 0,
            topTextureSize.height > 0,
            leftTextureSize.width > 0,
            leftTextureSize.height > 0,
            rightTextureSize.width > 0,
            rightTextureSize.height > 0,
            leftCornerTextureSize.width > 0,
            leftCornerTextureSize.height > 0,
            rightCornerTextureSize.width > 0,
            rightCornerTextureSize.height > 0,
            floorTextureSize.width > 0,
            floorTextureSize.height > 0,
            leftBedTextureSize.width > 0,
            leftBedTextureSize.height > 0,
            tableTextureSize.width > 0,
            tableTextureSize.height > 0,
            bottomWallTextureSize.width > 0,
            bottomWallTextureSize.height > 0
        else {
            return
        }

        let shellScale = size.width / referenceCanvasWidth
        let shellTopY = size.height
        let shellOverlap = maximumShellOverlapPixels / UIScreen.main.scale
        let targetBottomGap = size.height * dormBottomGapRatio
        let topWallHeight = topWallReferenceHeight * shellScale
        let topWallBottomY = shellTopY - topWallReferenceHeight * shellScale
        let bottomWallHeight = bottomWallTextureSize.height * shellScale
        let bottomAssemblyTopY = targetBottomGap + bottomWallHeight
        let wallBodyBottomY = bottomAssemblyTopY - shellOverlap
        let wallBodyTopY = topWallBottomY + shellOverlap
        let wallBodyHeight = max(0, wallBodyTopY - wallBodyBottomY)
        let sideWallWidth = referenceCanvasWidth * shellScale
        let sideWallCapHeight = sideWallBottomCapReferenceHeight * shellScale
        let floorWidth = floorReferenceWidth * shellScale
        let floorHeight = max(0, topWallBottomY - bottomAssemblyTopY + shellOverlap)
        let floorCenterX = (floorReferenceX + floorReferenceWidth / 2) * shellScale
        let leftBedScale = shellScale * leftBedScaleMultiplier
        let leftBedWidth = leftBedTextureSize.width * leftBedScale
        let leftBedHeight = leftBedTextureSize.height * leftBedScale
        let leftBedVisibleLeftOffsetX = leftBedVisibleMinX * leftBedScale
        let leftBedBodyTopOffsetY = leftBedBodyTopInset * leftBedScale
        let tableScale = shellScale * tableScaleMultiplier
        let tableWidth = tableTextureSize.width * tableScale
        let tableHeight = tableTextureSize.height * tableScale
        let tableVisibleCenterX = (tableVisibleMinX + tableVisibleMaxX) / 2
        let tableVisibleCenterOffsetX = (tableVisibleCenterX - tableTextureSize.width / 2) * tableScale
        let tableDeskTopOffsetY = tableDeskTopInset * tableScale
        let bottomWallWidth = bottomWallReferenceWidth * shellScale
        let bottomWallCenterX = (bottomWallReferenceX + bottomWallReferenceWidth / 2) * shellScale
        let bottomWallLeftX = bottomWallCenterX - bottomWallWidth / 2

        topWallNode.size = CGSize(
            width: size.width,
            height: topWallHeight
        )

        topWallNode.position = CGPoint(
            x: snapToDevicePixel(size.width / 2),
            y: snapToDevicePixel(shellTopY)
        )

        leftWallNode.size = CGSize(
            width: sideWallWidth,
            height: wallBodyHeight
        )

        rightWallNode.size = CGSize(
            width: sideWallWidth,
            height: wallBodyHeight
        )

        leftWallNode.position = CGPoint(
            x: snapToDevicePixel(sideWallWidth / 2),
            y: snapToDevicePixel(wallBodyBottomY)
        )

        rightWallNode.position = CGPoint(
            x: snapToDevicePixel(sideWallWidth / 2),
            y: snapToDevicePixel(wallBodyBottomY)
        )

        bottomAssembly.position = CGPoint(
            x: 0,
            y: snapToDevicePixel(bottomAssemblyTopY)
        )

        leftWallBottomCornerNode.size = CGSize(
            width: sideWallWidth,
            height: sideWallCapHeight
        )

        rightWallBottomCornerNode.size = CGSize(
            width: sideWallWidth,
            height: sideWallCapHeight
        )

        leftWallBottomCornerNode.position = CGPoint(
            x: snapToDevicePixel(sideWallWidth / 2),
            y: 0
        )

        rightWallBottomCornerNode.position = CGPoint(
            x: snapToDevicePixel(sideWallWidth / 2),
            y: 0
        )

        bottomWallNode.size = CGSize(
            width: bottomWallWidth,
            height: bottomWallHeight
        )

        bottomWallNode.position = CGPoint(
            x: snapToDevicePixel(bottomWallCenterX),
            y: 0
        )

        floorNode.size = CGSize(
            width: floorWidth,
            height: floorHeight
        )

        floorNode.position = CGPoint(
            x: snapToDevicePixel(floorCenterX),
            y: snapToDevicePixel(topWallBottomY)
        )

        let floorFrame = CGRect(
            x: floorCenterX - floorWidth / 2,
            y: topWallBottomY - floorHeight,
            width: floorWidth,
            height: floorHeight
        )

        tableNode.size = CGSize(
            width: tableWidth,
            height: tableHeight
        )

        tableNode.position = CGPoint(
            x: snapToDevicePixel(
                floorFrame.minX + floorFrame.width * tableXRatio - tableVisibleCenterOffsetX
            ),
            y: snapToDevicePixel(
                floorFrame.minY + floorFrame.height * tableYRatio + tableDeskTopOffsetY
            )
        )

        leftBedNode.size = CGSize(
            width: leftBedWidth,
            height: leftBedHeight
        )

        leftBedNode.position = CGPoint(
            x: snapToDevicePixel(
                floorFrame.minX + floorFrame.width * leftBedXRatio - leftBedVisibleLeftOffsetX
            ),
            y: snapToDevicePixel(
                floorFrame.minY + floorFrame.height * leftBedYRatio + leftBedBodyTopOffsetY
            )
        )

        currentFloorFrame = floorFrame
        furnitureCollisionFrames = [
            CGRect(
                x: tableNode.position.x + (tableVisibleMinX - tableTextureSize.width / 2) * tableScale,
                y: tableNode.position.y - tableVisibleMaxY * tableScale,
                width: (tableVisibleMaxX - tableVisibleMinX) * tableScale,
                height: (tableVisibleMaxY - tableVisibleMinY) * tableScale
            ),
            CGRect(
                x: leftBedNode.position.x + leftBedVisibleMinX * leftBedScale,
                y: leftBedNode.position.y - leftBedVisibleMaxY * leftBedScale,
                width: (leftBedVisibleMaxX - leftBedVisibleMinX) * leftBedScale,
                height: (leftBedVisibleMaxY - leftBedVisibleMinY) * leftBedScale
            )
        ]

        let doorFrame = CGRect(
            x: bottomWallLeftX + bottomWallDoorReferenceX * shellScale,
            y: bottomAssemblyTopY - bottomWallHeight,
            width: bottomWallDoorReferenceWidth * shellScale,
            height: bottomWallHeight
        )
        updatePlayerSpawnIfNeeded(doorFrame: doorFrame)

        topWallNode.texture?.filteringMode = .nearest
        leftWallNode.texture?.filteringMode = .nearest
        rightWallNode.texture?.filteringMode = .nearest
        leftWallBottomCornerNode.texture?.filteringMode = .nearest
        rightWallBottomCornerNode.texture?.filteringMode = .nearest
        floorNode.texture?.filteringMode = .nearest
        leftBedNode.texture?.filteringMode = .nearest
        tableNode.texture?.filteringMode = .nearest
        bottomWallNode.texture?.filteringMode = .nearest

        topWallNode.xScale = 1
        topWallNode.yScale = 1
        leftWallNode.xScale = 1
        leftWallNode.yScale = 1
        rightWallNode.xScale = 1
        rightWallNode.yScale = 1
        leftWallBottomCornerNode.xScale = 1
        leftWallBottomCornerNode.yScale = 1
        rightWallBottomCornerNode.xScale = 1
        rightWallBottomCornerNode.yScale = 1
        floorNode.xScale = 1
        floorNode.yScale = 1
        leftBedNode.xScale = 1
        leftBedNode.yScale = 1
        tableNode.xScale = 1
        tableNode.yScale = 1
        bottomWallNode.xScale = 1
        bottomWallNode.yScale = 1
    }

    private func setPlayerDestinationIfValid(_ destination: CGPoint) {
        let snappedDestination = CGPoint(
            x: snapToDevicePixel(destination.x),
            y: snapToDevicePixel(destination.y)
        )

        guard isPointWalkable(snappedDestination) else { return }

        hasMovedPlayerFromSpawn = true
        playerDestination = snappedDestination
    }

    private func updatePlayerMovement(deltaTime: CGFloat) {
        guard let destination = playerDestination else {
            playerNode.updateAnimation(direction: playerNode.facingDirection, moving: false)
            updatePlayerDepth()
            return
        }

        let dx = destination.x - playerNode.position.x
        let dy = destination.y - playerNode.position.y
        let distance = hypot(dx, dy)

        guard distance > destinationTolerance else {
            playerNode.position = destination
            playerDestination = nil
            playerNode.updateAnimation(direction: playerNode.facingDirection, moving: false)
            updatePlayerDepth()
            return
        }

        let direction = movementDirection(dx: dx, dy: dy)
        let stepDistance = min(playerMoveSpeed * deltaTime, distance)
        let nextPosition = CGPoint(
            x: snapToDevicePixel(playerNode.position.x + dx / distance * stepDistance),
            y: snapToDevicePixel(playerNode.position.y + dy / distance * stepDistance)
        )

        guard isPointWalkable(nextPosition) else {
            playerDestination = nil
            playerNode.updateAnimation(direction: direction, moving: false)
            updatePlayerDepth()
            return
        }

        playerNode.position = nextPosition
        playerNode.updateAnimation(direction: direction, moving: true)
        updatePlayerDepth()
    }

    private func movementDirection(dx: CGFloat, dy: CGFloat) -> PlayerNode.Direction {
        if abs(dx) > abs(dy) {
            return dx > 0 ? .right : .left
        } else {
            return dy > 0 ? .up : .down
        }
    }

    private func updatePlayerSpawnIfNeeded(doorFrame: CGRect) {
        guard !hasMovedPlayerFromSpawn else {
            if !isPointWalkable(playerNode.position) {
                playerNode.position = nearestWalkablePoint(to: playerNode.position)
                playerDestination = nil
            }
            updatePlayerDepth()
            return
        }

        let spawnPoint = nearestWalkablePoint(
            to: CGPoint(
                x: doorFrame.midX,
                y: doorFrame.maxY + playerDoorSpawnYOffset
            )
        )

        playerNode.position = CGPoint(
            x: snapToDevicePixel(spawnPoint.x),
            y: snapToDevicePixel(spawnPoint.y)
        )
        playerNode.updateAnimation(direction: .up, moving: false)
        updatePlayerDepth()
    }

    private func isPointWalkable(_ point: CGPoint) -> Bool {
        let footprint = playerFootprint(at: point)

        guard rect(currentFloorFrame, contains: footprint) else {
            return false
        }

        return !furnitureCollisionFrames.contains { $0.intersects(footprint) }
    }

    private func nearestWalkablePoint(to point: CGPoint) -> CGPoint {
        guard !currentFloorFrame.isEmpty else { return point }

        let halfWidth = playerFootprintSize.width / 2
        let halfHeight = playerFootprintSize.height / 2
        let clampedPoint = CGPoint(
            x: min(max(point.x, currentFloorFrame.minX + halfWidth), currentFloorFrame.maxX - halfWidth),
            y: min(max(point.y, currentFloorFrame.minY + halfHeight), currentFloorFrame.maxY - halfHeight)
        )

        if isPointWalkable(clampedPoint) {
            return clampedPoint
        }

        return playerNode.position
    }

    private func playerFootprint(at point: CGPoint) -> CGRect {
        CGRect(
            x: point.x - playerFootprintSize.width / 2,
            y: point.y - playerFootprintSize.height / 2,
            width: playerFootprintSize.width,
            height: playerFootprintSize.height
        )
    }

    private func rect(_ outer: CGRect, contains inner: CGRect) -> Bool {
        outer.minX <= inner.minX &&
            outer.maxX >= inner.maxX &&
            outer.minY <= inner.minY &&
            outer.maxY >= inner.maxY
    }

    private func updatePlayerDepth() {
        let depthBase: CGFloat = 2_000
        playerNode.zPosition = depthBase - playerNode.position.y
        tableNode.zPosition = depthBase - tableNode.frame.minY
        leftBedNode.zPosition = depthBase - leftBedNode.frame.minY
    }
}
