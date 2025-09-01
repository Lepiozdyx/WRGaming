import SpriteKit

class GameScene: SKScene {
    // MARK: - Constants
    
    private enum Constants {
        static let moveAnimationDuration: TimeInterval = 0.2
        static let boardScale: CGFloat = 0.9 // Increased from 0.8 to 0.95
        static let cellOverlapFactor: CGFloat = 0.55
        static let topBarOffset: CGFloat = 20 // Offset for GameTopBarView
        
        enum NodeScale {
            static let player: CGFloat = 0.7 // Increased from 0.6 to 0.7
            static let obstacle: CGFloat = 0.7 // Increased from 0.6 to 0.7
        }
        
        enum ZPosition {
            // Base layers
            static let background: CGFloat = -1000
            static let boardBase: CGFloat = 0
            static let gameObjects: CGFloat = 1000
            
            // Object types z-offset within their row
            enum GameObjectType {
                case player
                case enemy
                case obstacle
                case decorative
                
                var zOffset: CGFloat {
                    switch self {
                    case .player: return 5
                    case .enemy: return 4
                    case .obstacle: return 3
                    case .decorative: return 1
                    }
                }
            }
            
            // Calculate z-position for game objects
            static func forGameObject(at row: Int, type: GameObjectType) -> CGFloat {
                // Higher rows (further from screen) should have lower z-index
                let baseZ = gameObjects + CGFloat(1000 - row * 10)
                return baseZ + type.zOffset
            }
        }
    }
    
    // MARK: - Properties
    
    var viewModel: GameViewModel!
    var gameOverCallback: ((Bool) -> Void)?
    var victoryCallback: (() -> Void)?
    
    // MARK: - Gesture Properties
    
    private var touchStartPoint: CGPoint?
    private var touchStartTime: TimeInterval?
    private let minimumSwipeDistance: CGFloat = 30
    private let maximumTapDuration: TimeInterval = 0.3
    
    private var backgroundController: BackgroundController?
    private var boardNode: SKNode!
    private var playerNode: SKSpriteNode!
    private var obstacleNodes: [SKSpriteNode] = []
    private var decorativeElementNodes: [SKSpriteNode] = []
    private var enemyNodes: [UUID: EnemyNode] = [:]
    private var resourceNodes: [UUID: SKSpriteNode] = [:]
    
    // MARK: - Movement Control
    private var isPlayerMoving: Bool = false
    
    private var cellSize: CGFloat {
        let maxWidth = availableGameArea.width * Constants.boardScale
        let maxHeight = availableGameArea.height * Constants.boardScale
        
        let cellSizeByWidth = maxWidth / CGFloat(viewModel.gridWidth)
        
        let totalHeightByWidth = cellSizeByWidth + (cellSizeByWidth - (cellSizeByWidth * Constants.cellOverlapFactor)) * CGFloat(viewModel.gridHeight - 1)
        
        if totalHeightByWidth > maxHeight {
            let factor = 1 + (1 - Constants.cellOverlapFactor) * CGFloat(viewModel.gridHeight - 1)
            return maxHeight / factor
        }
        
        return cellSizeByWidth
    }
    
    private var availableGameArea: CGRect {
        // Reserve space at the top for GameTopBarView and add some padding
        let topOffset = Constants.topBarOffset
        return CGRect(
            x: 0,
            y: 0,
            width: size.width,
            height: size.height - topOffset
        )
    }
    
    private var boardWidth: CGFloat {
        cellSize * CGFloat(viewModel.gridWidth)
    }
    
    private var boardHeight: CGFloat {
        cellSize + (cellSize - cellOverlap) * CGFloat(viewModel.gridHeight - 1)
    }
    
    private var cellOverlap: CGFloat {
        cellSize * Constants.cellOverlapFactor
    }
    
    private var actualBoardHeight: CGFloat {
        cellSize + (cellSize - cellOverlap) * CGFloat(viewModel.gridHeight - 1)
    }
    
    // MARK: - Scene Lifecycle
    
    override func didMove(to view: SKView) {
        guard viewModel != nil else {
            fatalError("GameScene requires a viewModel")
        }
        
        setupScene()
        setupBoard()
        setupGameObjects()
    }
    
    // MARK: - Public Methods
    
    func resetScene() {
        // Stop all animations and clear state
        playerNode?.removeAllActions()
        isPlayerMoving = false
        
        boardNode.removeAllChildren()
        obstacleNodes.removeAll()
        decorativeElementNodes.removeAll()
        enemyNodes.removeAll()
        resourceNodes.removeAll()
        playerNode = nil
        
        // Reset touch state
        touchStartPoint = nil
        touchStartTime = nil
        
        setupScene()
        setupBoard()
        setupGameObjects()
    }
    
    func movePlayer(direction: GameViewModel.Direction) {
        // Enhanced movement blocking checks
        guard viewModel.gameState == .playing,
              !isPlayerMoving,
              playerNode != nil else {
            return
        }
        
        // Set movement flag to prevent rapid fire
        isPlayerMoving = true
        
        viewModel.movePlayer(direction: direction)
        let newPosition = objectPositionFor(gridX: viewModel.playerPosition.x,
                                            gridY: viewModel.playerPosition.y)
        
        switch direction {
        case .left:
            playerNode.xScale = -abs(playerNode.xScale)
        case .right:
            playerNode.xScale = abs(playerNode.xScale)
        default:
            break
        }
        
        // Start walking animation
        startWalkingAnimation()
        
        let moveAction = SKAction.move(to: newPosition, duration: Constants.moveAnimationDuration)
        let updateZAction = SKAction.run { [weak self] in
            guard let self = self else { return }
            self.updateObjectZPosition(self.playerNode, type: .player, row: self.viewModel.playerPosition.y)
        }
        let stopAnimationAction = SKAction.run { [weak self] in
            self?.stopWalkingAnimation()
            self?.isPlayerMoving = false // Reset movement flag
        }
        
        playerNode.run(SKAction.sequence([moveAction, updateZAction, stopAnimationAction]))
    }
    
    // MARK: - Enemy Management
    
    func updateEnemies(_ enemies: [Enemy]) {
        // Ensure updates happen on main thread
        DispatchQueue.main.async { [weak self] in
            self?.performEnemyUpdate(enemies)
        }
    }
    
    private func performEnemyUpdate(_ enemies: [Enemy]) {
        // Update existing enemies and remove dead ones
        var nodesToRemove: [UUID] = []
        
        for (enemyId, enemyNode) in enemyNodes {
            if let updatedEnemy = enemies.first(where: { $0.id == enemyId }) {
                if updatedEnemy.isDead {
                    // Enemy is dead, remove its node with fade animation
                    let fadeAction = SKAction.fadeOut(withDuration: 0.3)
                    let removeAction = SKAction.run {
                        enemyNode.removeFromParent()
                    }
                    enemyNode.run(SKAction.sequence([fadeAction, removeAction]))
                    nodesToRemove.append(enemyId)
                } else {
                    // Update existing enemy data - this will handle health, combat state, etc.
                    enemyNode.updateEnemy(updatedEnemy)
                }
            } else {
                // Enemy no longer exists in the model, remove immediately
                enemyNode.removeFromParent()
                nodesToRemove.append(enemyId)
            }
        }
        
        // Remove references to deleted nodes
        for enemyId in nodesToRemove {
            enemyNodes.removeValue(forKey: enemyId)
        }
        
        // Add nodes for new enemies that don't have visual representation
        for enemy in enemies {
            if !enemy.isDead && enemyNodes[enemy.id] == nil {
                let enemyNode = EnemyNode(enemy: enemy, cellSize: cellSize)
                enemyNode.position = objectPositionFor(gridX: enemy.position.x, gridY: enemy.position.y)
                updateObjectZPosition(enemyNode.spriteNode, type: .enemy, row: enemy.position.y)
                boardNode.addChild(enemyNode)
                enemyNodes[enemy.id] = enemyNode
                enemyNode.startIdleAnimation()
            }
        }
    }
    
    // MARK: - Animation Methods
    
    private func startWalkingAnimation() {
        // Stop any existing animation
        playerNode.removeAction(forKey: "walkAnimation")
        
        // Create textures for animation
        let texture1 = SKTexture(imageNamed: ImageNames.hero1.rawValue)
        let texture2 = SKTexture(imageNamed: ImageNames.hero2.rawValue)
        
        // Create animation action
        let animateAction = SKAction.animate(with: [texture1, texture2], timePerFrame: 0.1)
        let repeatAction = SKAction.repeatForever(animateAction)
        
        // Start animation
        playerNode.run(repeatAction, withKey: "walkAnimation")
    }
    
    private func stopWalkingAnimation() {
        // Stop walking animation
        playerNode.removeAction(forKey: "walkAnimation")
        
        // Reset to default texture
        let defaultTexture = SKTexture(imageNamed: ImageNames.hero1.rawValue)
        playerNode.texture = defaultTexture
    }
    
    // MARK: - Private Methods - Setup
    
    private func setupScene() {
        anchorPoint = CGPoint(x: 0.5, y: 0.5)
        setupBackground()
        setupBoardNode()
    }
    
    private func setupBackground() {
        backgroundController = BackgroundController(scene: self)
        backgroundController?.setupInitialBackground(fieldType: viewModel.getCurrentFieldType(), size: size)
    }
    
    private func setupBoardNode() {
        boardNode = SKNode()
        
        // Center the board within the available game area, accounting for top offset
        let centerX = availableGameArea.midX - size.width/2
        let centerY = availableGameArea.midY - size.height/2 - Constants.topBarOffset/2
        
        let horizontalOffset = centerX - boardWidth/2
        let verticalOffset = centerY - boardHeight/2
        
        boardNode.position = CGPoint(x: horizontalOffset, y: verticalOffset)
        boardNode.zPosition = Constants.ZPosition.boardBase
        addChild(boardNode)
    }
    
    private func setupBoard() {
        // Create semi-transparent grid overlay
        let gridNode = SKNode()
        
        for y in 0..<viewModel.gridHeight {
            for x in 0..<viewModel.gridWidth {
                let position = positionFor(gridX: x, gridY: y)
                
                let isEmptyTile = viewModel.emptyTilePositions.contains { Position(x: x, y: y) == $0 }
                
                if !isEmptyTile {
                    // Create semi-transparent grid cell
                    let gridCell = SKShapeNode(rect: CGRect(
                        x: -cellSize/2,
                        y: -cellSize/2,
                        width: cellSize,
                        height: cellSize
                    ))
                    gridCell.strokeColor = .white
                    gridCell.fillColor = .clear
                    gridCell.alpha = 0.0
                    gridCell.lineWidth = 0.5
                    gridCell.position = position
                    gridCell.zPosition = Constants.ZPosition.boardBase
                    gridNode.addChild(gridCell)
                }
            }
        }
        
        boardNode.addChild(gridNode)
    }
    
    private func updateObjectZPosition(_ node: SKSpriteNode, type: Constants.ZPosition.GameObjectType, row: Int) {
        node.zPosition = Constants.ZPosition.forGameObject(at: row, type: type)
    }
    
    private func setupGameObjects() {
        setupPlayer()
        setupDecorativeElements()
        setupEnemies()
    }
    
    private func setupPlayer() {
        let size = CGSize(width: cellSize * Constants.NodeScale.player,
                          height: cellSize * Constants.NodeScale.player * 1.5)
        
        // Use hero1 as the default texture for the player
        let texture = SKTexture(imageNamed: ImageNames.hero1.rawValue)
        
        playerNode = SKSpriteNode(texture: texture, size: size)
        playerNode.position = objectPositionFor(gridX: viewModel.playerPosition.x,
                                                gridY: viewModel.playerPosition.y)
        updateObjectZPosition(playerNode, type: .player, row: viewModel.playerPosition.y)
        boardNode.addChild(playerNode)
    }
    
    private func setupDecorativeElements() {
        // Clear existing decorative elements
        for node in decorativeElementNodes {
            node.removeFromParent()
        }
        decorativeElementNodes.removeAll()
        
        // Add decorative elements from static map configuration
        for element in viewModel.decorativeElements {
            let texture = SKTexture(imageNamed: element.imageResource.rawValue)
            let elementSize = CGSize(
                width: cellSize * element.sizeScale.width,
                height: cellSize * element.sizeScale.height
            )
            
            let node = SKSpriteNode(texture: texture, size: elementSize)
            node.position = objectPositionFor(gridX: element.position.x, gridY: element.position.y)
            updateObjectZPosition(node, type: .decorative, row: element.position.y)
            boardNode.addChild(node)
            decorativeElementNodes.append(node)
        }
    }
    
    private func setupEnemies() {
        // Clear existing enemy nodes
        for (_, enemyNode) in enemyNodes {
            enemyNode.removeFromParent()
        }
        enemyNodes.removeAll()
        
        // Add enemy nodes
        for enemy in viewModel.enemies {
            if !enemy.isDead {
                let enemyNode = EnemyNode(enemy: enemy, cellSize: cellSize)
                enemyNode.position = objectPositionFor(gridX: enemy.position.x, gridY: enemy.position.y)
                updateObjectZPosition(enemyNode.spriteNode, type: .enemy, row: enemy.position.y)
                boardNode.addChild(enemyNode)
                enemyNodes[enemy.id] = enemyNode
                enemyNode.startIdleAnimation()
            }
        }
    }
    
    // MARK: - Resource Management
    
    func updateResources() {
        // Ensure resource updates happen on main thread
        DispatchQueue.main.async { [weak self] in
            self?.performResourceUpdate()
        }
    }
    
    private func performResourceUpdate() {
        // Remove old resource nodes
        for (_, node) in resourceNodes {
            node.removeFromParent()
        }
        resourceNodes.removeAll()
        
        // Add new resource nodes
        for resource in viewModel.activeResources {
            let texture = SKTexture(imageNamed: resource.type.imageName)
            let resourceNode = SKSpriteNode(texture: texture)
            resourceNode.size = CGSize(width: cellSize * 0.35, height: cellSize * 0.35) // Slightly increased from 0.3
            resourceNode.position = objectPositionFor(gridX: resource.position.x, gridY: resource.position.y)
            resourceNode.zPosition = Constants.ZPosition.forGameObject(at: resource.position.y, type: .decorative)
            
            boardNode.addChild(resourceNode)
            resourceNodes[resource.id] = resourceNode
        }
    }
    
    // MARK: - Wave Transition
    
    func updateBackgroundForWave() {
        backgroundController?.updateBackground(to: viewModel.getCurrentFieldType(), size: size, animated: true)
    }
    
    // MARK: - Private Methods - Position Calculation
    
    private func positionFor(gridX: Int, gridY: Int) -> CGPoint {
        let xPos = CGFloat(gridX) * cellSize + cellSize / 2
        let yPos = CGFloat(gridY) * (cellSize - cellOverlap) + cellSize / 2
        
        return CGPoint(x: xPos, y: yPos)
    }
    
    private func objectPositionFor(gridX: Int, gridY: Int) -> CGPoint {
        let basePosition = positionFor(gridX: gridX, gridY: gridY)
        return CGPoint(x: basePosition.x, y: basePosition.y + cellSize / 2)
    }
    
    // MARK: - Touch Handling & Gesture Detection - IMPROVED
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        touchStartPoint = touch.location(in: self)
        touchStartTime = touch.timestamp
    }
    
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first,
              let startPoint = touchStartPoint,
              let startTime = touchStartTime else {
            resetTouchState()
            return
        }
        
        let endPoint = touch.location(in: self)
        let touchDuration = touch.timestamp - startTime
        
        // Reset touch tracking immediately to prevent stuck state
        resetTouchState()
        
        // Ignore very short touches (likely accidental)
        guard touchDuration > 0.1 else { return }
        
        // Check if it's a swipe (sufficient distance)
        let distance = sqrt(pow(endPoint.x - startPoint.x, 2) + pow(endPoint.y - startPoint.y, 2))
        if distance >= minimumSwipeDistance {
            let direction = calculateSwipeDirection(from: startPoint, to: endPoint)
            if let dir = direction {
                movePlayer(direction: dir)
            }
        }
    }
    
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        resetTouchState()
    }
    
    private func resetTouchState() {
        touchStartPoint = nil
        touchStartTime = nil
    }
    
    private func calculateSwipeDirection(from startPoint: CGPoint, to endPoint: CGPoint) -> GameViewModel.Direction? {
        let deltaX = endPoint.x - startPoint.x
        let deltaY = endPoint.y - startPoint.y
        
        // Determine which axis has the larger movement
        if abs(deltaX) > abs(deltaY) {
            // Horizontal swipe
            return deltaX > 0 ? .right : .left
        } else {
            // Vertical swipe
            // Note: In SpriteKit, positive Y is up, so we need to handle this correctly
            return deltaY > 0 ? .up : .down
        }
    }
}
