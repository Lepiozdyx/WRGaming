# Enemy Spawning System Design

## Overview

This design document outlines the implementation of an enemy spawning system for the WRGaming mobile game. The system introduces four enemy types with distinct characteristics, dual-texture animations, and health bar displays that integrate seamlessly with the existing grid-based game architecture.

## Technology Stack & Dependencies

- **Core Framework**: SpriteKit for 2D game rendering and animation
- **Architecture Pattern**: MVVM with existing GameScene/GameViewModel structure
- **Asset Management**: Utilizes existing ImageResource and CharacterType enums
- **Animation System**: Extends existing dual-texture animation pattern used for player character

## Architecture

### Component Architecture

```mermaid
classDiagram
    class Enemy {
        +id: UUID
        +type: EnemyType
        +position: Position
        +currentHealth: Int
        +maxHealth: Int
        +isDead: Bool
        +isInCombat: Bool
        +animationTextures: [ImageResource]
        +takeDamage(amount: Int)
        +resetHealth()
    }
    
    class EnemyType {
        <<enumeration>>
        SPITTER
        RUNNER
        FATSO
        BERSERKER
        +health: Int
        +damage: Int
        +attackSpeed: TimeInterval
        +textures: [ImageResource]
    }
    
    class EnemyManager {
        +enemies: [Enemy]
        +spawnAlgorithm: EnemySpawnAlgorithm
        +generateEnemies(for: LevelConfiguration) [Enemy]
        +getEnemyAt(position: Position) Enemy?
        +startCombat(with: Enemy)
        +endCombat(with: Enemy)
    }
    
    class EnemySpawnAlgorithm {
        +spawnPositions(gridSize: (Int, Int), obstacles: [Position], decorativeElements: [GameElement]) [Position]
        +selectEnemyType(for: Position, level: LevelType) EnemyType
    }
    
    class EnemyNode {
        +enemy: Enemy
        +spriteNode: SKSpriteNode
        +healthBarNode: EnemyHealthBar
        +startIdleAnimation()
        +stopIdleAnimation()
        +showHealthBar()
        +hideHealthBar()
        +updateHealthBar()
    }
    
    class EnemyHealthBar {
        +backgroundFrame: SKSpriteNode
        +healthFill: SKSpriteNode
        +updateHealth(current: Int, max: Int)
        +show()
        +hide()
    }
    
    Enemy --> EnemyType
    EnemyManager --> Enemy
    EnemyManager --> EnemySpawnAlgorithm
    EnemyNode --> Enemy
    EnemyNode --> EnemyHealthBar
    GameViewModel --> EnemyManager
    GameScene --> EnemyNode
```

### Data Models

#### Enemy Core Model
```swift
struct Enemy: Identifiable {
    let id = UUID()
    let type: EnemyType
    let position: Position
    var currentHealth: Int
    let maxHealth: Int
    var isDead: Bool { currentHealth <= 0 }
    var isInCombat: Bool = false
    
    init(type: EnemyType, at position: Position) {
        self.type = type
        self.position = position
        self.currentHealth = type.health
        self.maxHealth = type.health
    }
}
```

#### Enemy Type Configuration
```swift
enum EnemyType: String, CaseIterable {
    case spitter, runner, fatso, berserker
    
    var health: Int {
        switch self {
        case .spitter: return 20
        case .runner: return 30
        case .fatso: return 40
        case .berserker: return 50
        }
    }
    
    var damage: Int {
        switch self {
        case .spitter, .runner: return 10
        case .fatso: return 20
        case .berserker: return 25
        }
    }
    
    var attackSpeed: TimeInterval {
        return 1.0 // 1 attack per second for all types
    }
    
    var textures: [ImageResource] {
        switch self {
        case .spitter: return [.spitter1, .spitter2]
        case .runner: return [.runner1, .runner2]
        case .fatso: return [.bloater1, .bloater2]
        case .berserker: return [.berserker1, .berserker2]
        }
    }
}
```

### Integration with Existing Architecture

#### GameViewModel Extensions
```swift
extension GameViewModel {
    // MARK: - Enemy Properties
    @Published private(set) var enemies: [Enemy] = []
    private let enemyManager = EnemyManager()
    
    // MARK: - Enemy Methods
    func initializeEnemies() {
        enemies = enemyManager.generateEnemies(for: currentLevelConfiguration)
    }
    
    func getEnemyAt(position: (x: Int, y: Int)) -> Enemy? {
        return enemyManager.getEnemyAt(position: Position(x: position.x, y: position.y))
    }
    
    func isAdjacentToEnemy(position: (x: Int, y: Int)) -> Enemy? {
        let adjacentPositions = [
            (x: position.x + 1, y: position.y),
            (x: position.x - 1, y: position.y),
            (x: position.x, y: position.y + 1),
            (x: position.x, y: position.y - 1)
        ]
        
        for adjPos in adjacentPositions {
            if let enemy = getEnemyAt(position: adjPos), !enemy.isDead {
                return enemy
            }
        }
        return nil
    }
}
```

#### GameScene Integration
```swift
extension GameScene {
    // MARK: - Enemy Rendering
    private var enemyNodes: [UUID: EnemyNode] = [:]
    
    private func setupEnemies() {
        for enemy in viewModel.enemies {
            let enemyNode = EnemyNode(enemy: enemy, cellSize: cellSize)
            enemyNode.position = objectPositionFor(gridX: enemy.position.x, gridY: enemy.position.y)
            updateObjectZPosition(enemyNode.spriteNode, type: .enemy, row: enemy.position.y)
            boardNode.addChild(enemyNode.spriteNode)
            enemyNodes[enemy.id] = enemyNode
            enemyNode.startIdleAnimation()
        }
    }
    
    override func movePlayer(direction: GameViewModel.Direction) {
        // Existing movement logic...
        
        // Check for adjacent enemies after movement
        if let adjacentEnemy = viewModel.isAdjacentToEnemy(position: viewModel.playerPosition) {
            startCombatWithEnemy(adjacentEnemy)
        }
    }
    
    private func startCombatWithEnemy(_ enemy: Enemy) {
        guard let enemyNode = enemyNodes[enemy.id] else { return }
        enemy.isInCombat = true
        enemyNode.showHealthBar()
    }
}
```

### Enemy Spawning Algorithm

#### Spawn Position Generation
```mermaid
flowchart TD
    A["Start: Generate Enemy Spawn Positions"] --> B["Get available grid cells"]
    B --> C["Filter out obstacles and empty tiles"]
    C --> D["Filter out decorative element positions"]
    D --> E["Filter out player start position"]
    E --> F["Apply minimum distance from player start"]
    F --> G["Ensure minimum 3 valid positions available"]
    G --> H["Randomly select exactly 3 positions from valid cells"]
    H --> I["Assign enemy types to positions"]
    I --> J["Return enemy spawn data"]
```

#### Implementation Strategy
```swift
class EnemySpawnAlgorithm {
    private let minimumDistanceFromPlayer: Int = 3
    private let enemiesPerLevel: Int = 3 // Always spawn exactly 3 enemies
    
    func spawnPositions(
        gridSize: (width: Int, height: Int),
        playerStart: Position,
        obstacles: [Position],
        decorativeElements: [GameElement],
        emptyTiles: [Position],
        level: LevelType
    ) -> [Position] {
        // Get all valid spawn positions
        let validPositions = getValidSpawnPositions(
            gridSize: gridSize,
            playerStart: playerStart,
            obstacles: obstacles,
            decorativeElements: decorativeElements,
            emptyTiles: emptyTiles
        )
        
        // Randomly select exactly 3 positions
        return Array(validPositions.shuffled().prefix(enemiesPerLevel))
    }
    
    func selectEnemyType(for position: Position, level: LevelType) -> EnemyType {
        // Type selection based on position and level progression
    }
}
```

### Animation System

#### Dual-Texture Animation
Following the existing player character animation pattern, enemies use a two-texture animation cycle:

```swift
class EnemyNode: SKNode {
    private let enemy: Enemy
    private let spriteNode: SKSpriteNode
    private let healthBarNode: EnemyHealthBar
    
    func startIdleAnimation() {
        let textures = enemy.type.textures.map { SKTexture(imageNamed: $0.rawValue) }
        let animateAction = SKAction.animate(with: textures, timePerFrame: 0.15)
        let repeatAction = SKAction.repeatForever(animateAction)
        spriteNode.run(repeatAction, withKey: "idleAnimation")
    }
    
    func stopIdleAnimation() {
        spriteNode.removeAction(forKey: "idleAnimation")
        let defaultTexture = SKTexture(imageNamed: enemy.type.textures[0].rawValue)
        spriteNode.texture = defaultTexture
    }
}
```

### Health Bar System

#### Visual Design
```mermaid
graph TD
    A["Enemy Sprite"] --> B["Health Bar Container"]
    B --> C["Background Frame (hpFrame asset)"]
    B --> D["Health Fill (dynamic width)"]
    B --> E["Positioning: Above enemy sprite"]
    
    style A fill:#ffcc99
    style B fill:#ccccff
    style C fill:#ff9999
    style D fill:#99ff99
    style E fill:#ffff99
```

#### Implementation
```swift
class EnemyHealthBar: SKNode {
    private let backgroundFrame: SKSpriteNode
    private let healthFill: SKSpriteNode
    private let maxWidth: CGFloat
    
    init(width: CGFloat) {
        self.maxWidth = width
        
        // Use existing hpFrame asset
        let frameTexture = SKTexture(imageNamed: ImageNames.hpFrame.rawValue)
        self.backgroundFrame = SKSpriteNode(texture: frameTexture, size: CGSize(width: width, height: width * 0.2))
        
        // Green health fill
        self.healthFill = SKSpriteNode(color: .systemGreen, size: CGSize(width: width * 0.8, height: width * 0.1))
        
        super.init()
        
        setupHealthBar()
    }
    
    func updateHealth(current: Int, max: Int) {
        let healthPercentage = CGFloat(current) / CGFloat(max)
        let newWidth = maxWidth * 0.8 * max(0, healthPercentage)
        
        let scaleAction = SKAction.scaleX(to: healthPercentage, duration: 0.2)
        healthFill.run(scaleAction)
        
        // Change color based on health percentage
        if healthPercentage > 0.6 {
            healthFill.color = .systemGreen
        } else if healthPercentage > 0.3 {
            healthFill.color = .systemYellow
        } else {
            healthFill.color = .systemRed
        }
    }
}
```

### Z-Position Management

#### Layer Organization
Extending the existing z-position system to accommodate enemies:

```swift
extension Constants.ZPosition.GameObjectType {
    case enemy
    
    var zOffset: CGFloat {
        switch self {
        case .player: return 5
        case .enemy: return 4
        case .obstacle: return 3
        case .decorative: return 1
        }
    }
}
```

### Level Configuration Integration

#### Extended LevelConfiguration
```swift
extension LevelConfiguration {
    var enemySpawnData: [EnemySpawnData] {
        // Generated by EnemySpawnAlgorithm
        let algorithm = EnemySpawnAlgorithm()
        let positions = algorithm.spawnPositions(
            gridSize: (gridWidth, gridHeight),
            playerStart: playerStart,
            obstacles: obstacles,
            decorativeElements: decorativeElements,
            emptyTiles: emptyTiles,
            level: level
        )
        
        return positions.map { position in
            let type = algorithm.selectEnemyType(for: position, level: level)
            return EnemySpawnData(type: type, position: position)
        }
    }
}

struct EnemySpawnData {
    let type: EnemyType
    let position: Position
}
```

### Memory Management

#### Resource Optimization
```swift
class EnemyManager {
    private var textureCache: [EnemyType: [SKTexture]] = [:]
    
    private func cacheTextures() {
        for enemyType in EnemyType.allCases {
            textureCache[enemyType] = enemyType.textures.map { 
                SKTexture(imageNamed: $0.rawValue) 
            }
        }
    }
    
    func getTextures(for type: EnemyType) -> [SKTexture] {
        return textureCache[type] ?? []
    }
}
```

### Performance Considerations

#### Optimization Strategies

1. **Texture Caching**: Pre-load all enemy textures at scene initialization
2. **Animation Pooling**: Reuse animation actions across similar enemy types
3. **Health Bar Culling**: Only show health bars for enemies in combat
4. **LOD System**: Reduce animation frame rate for enemies far from player

#### Memory Usage
- **Enemy Objects**: ~50-100 bytes per enemy instance
- **Texture Memory**: ~2MB total for all enemy textures (assuming 512x512 @2x)
- **Animation Actions**: Shared across instances to minimize memory footprint

## Testing Strategy

### Unit Testing
- Enemy spawning algorithm validation
- Health calculation accuracy
- Position collision detection
- Animation state management

### Visual Testing
- Health bar positioning and scaling
- Texture animation smoothness
- Z-layer ordering verification
- Combat state visual feedback

### Integration Testing
- Player-enemy adjacency detection
- Scene transition with enemies
- Memory leak prevention during enemy creation/destruction
