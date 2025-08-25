# Game Refactoring Plan: From Horseshoe to Grid-Based Adventure

## Overview

This document outlines a comprehensive step-by-step plan for refactoring the existing WRGaming horseshoe throwing game into a new grid-based adventure game with enhanced mechanics, decorative elements, and combat systems.

**Current State**: The game is a 2D horseshoe throwing game with grid-based player movement, obstacles, and pillars.

**Target State**: A grid-based adventure game with background fields, decorative elements, player stats, and improved visual systems.

## Technology Stack & Dependencies

- **Framework**: SwiftUI + SpriteKit
- **Architecture**: MVVM with GameCoordinator pattern
- **Asset Management**: Xcode Asset Catalog with ImageResource system
- **State Management**: ObservableObject with @Published properties
- **Grid System**: 15x10 tile-based layout with pseudo-3D positioning

## Architecture Overview

The refactoring will maintain the existing MVVM architecture while extending components to support new game mechanics:

```mermaid
graph TD
    A[GameView] --> B[GameCoordinator]
    B --> C[GameViewModel]
    B --> D[GameScene]
    C --> E[PlayerManager]
    C --> F[GameFieldManager]
    C --> G[ElementManager]
    D --> H[BackgroundRenderer]
    D --> I[GridRenderer]
    D --> J[ObjectRenderer]
    E --> K[PlayerStats]
    F --> L[FieldType]
    G --> M[DecorativeElements]
```

## Core Refactoring Phases

### Phase 1: Asset System Expansion
**Duration**: 2-3 days
**Risk Level**: Low

#### 1.1 Extend ImageNames Enum
**Files to Modify**:
- `Helpers/StringConstants.swift`

**Exact Code Changes**:
Replace the current ImageNames enum with:

```swift
enum ImageNames: String {
    // Existing assets
    case gameCube
    case cowboy
    case hShoe
    case pillar
    case cactus
    case fence
    case level
    case pause
    case bg2
    
    // New character assets
    case hero1, hero2
    case berserker1, berserker2
    case bloater1, bloater2
    case runner1, runner2
    case spitter1, spitter2
    
    // New decorative elements
    case tree1, tree2
    case rock1, rock2, stump
    case grass1, grass2
}
```

**Verification**: After making this change, build the project to ensure there are no compilation errors.

#### 1.2 Create Field Color System
**New Files to Create**:
- `Helpers/FieldColors.swift`

**Implementation**:
```swift
enum FieldType: String, CaseIterable {
    case grass = "grassField"
    case snow = "snowField"
    case sand = "sandField"
    case volcanic = "volcanicField"
    
    var color: Color {
        Color(self.rawValue)
    }
}
```

#### 1.3 Extend CharacterType System
**Files to Modify**:
- `Helpers/CharacterType.swift`

**Changes Required**:
- Add new character types for hero, enemies
- Update image arrays to support dual-texture animation
- Add character stats integration

### Phase 2: Game Field Transformation
**Duration**: 3-4 days
**Risk Level**: Medium

#### 2.1 Remove Horseshoe Game Logic
**Files to Modify**:
- `ViewModels/GameViewModel.swift`
- `Scene/GameScene.swift`

**Removal Tasks**:
- Remove horseshoe-related properties and methods
- Remove pillar-related mechanics
- Remove throw-based game logic
- Simplify touch handling to movement only

#### 2.2 Implement Background Field System
**Files to Modify**:
- `Scene/GameScene.swift`

**Implementation Details**:
```swift
private func setupBackground() {
    backgroundNode?.removeFromParent()
    
    // Create solid color background instead of texture
    let bgNode = SKSpriteNode(color: UIColor(currentFieldType.color), 
                             size: size)
    bgNode.position = .zero
    bgNode.zPosition = Constants.ZPosition.background
    addChild(bgNode)
    backgroundNode = bgNode
}
```

#### 2.3 Implement Semi-Transparent Grid System
**Files to Modify**:
- `Scene/GameScene.swift`

**New Implementation**:
```swift
private func setupGrid() {
    // Remove existing gameCube tiles
    // Add semi-transparent grid overlay
    let gridNode = SKNode()
    
    for y in 0..<viewModel.gridHeight {
        for x in 0..<viewModel.gridWidth {
            let gridCell = SKShapeNode(rect: CGRect(x: 0, y: 0, 
                                                   width: cellSize, 
                                                   height: cellSize))
            gridCell.strokeColor = .white
            gridCell.fillColor = .clear
            gridCell.alpha = 0.3
            gridCell.lineWidth = 1.0
            gridCell.position = positionFor(gridX: x, gridY: y)
            gridNode.addChild(gridCell)
        }
    }
    
    boardNode.addChild(gridNode)
}
```

### Phase 3: Player System Enhancement
**Duration**: 2-3 days
**Risk Level**: Low

#### 3.1 Create Player Stats System
**New Files to Create**:
- `Models/PlayerStats.swift`

**Implementation**:
```swift
class PlayerStats: ObservableObject {
    @Published var hp: Int = 100
    @Published var maxHp: Int = 100
    @Published var damage: Int = 10
    @Published var attackSpeed: Double = 0.5 // attacks per second
    
    func takeDamage(_ amount: Int) {
        hp = max(0, hp - amount)
    }
    
    func heal(_ amount: Int) {
        hp = min(maxHp, hp + amount)
    }
}
```

#### 3.2 Implement Character Animation System
**Files to Modify**:
- `Scene/GameScene.swift`
- `ViewModels/GameViewModel.swift`

**Animation Implementation**:
```swift
private func animatePlayerMovement(direction: GameViewModel.Direction) {
    // Alternate between texture1 and texture2 during movement
    let texture1 = SKTexture(imageNamed: ImageNames.hero1.rawValue)
    let texture2 = SKTexture(imageNamed: ImageNames.hero2.rawValue)
    
    let animateAction = SKAction.animate(with: [texture1, texture2], 
                                        timePerFrame: 0.1)
    let repeatAction = SKAction.repeatForever(animateAction)
    
    playerNode.run(repeatAction, withKey: "walkAnimation")
}
```

#### 3.3 Update Player Direction System
**Files to Modify**:
- `Scene/GameScene.swift`

**Enhancement**:
- Ensure texture rotation locks to prevent backward movement
- Implement smooth direction transitions

### Phase 4: Decorative Elements System
**Duration**: 3-4 days
**Risk Level**: Medium

#### 4.1 Create Element Type System
**New Files to Create**:
- `Models/GameElement.swift`

**Implementation**:
```swift
enum ElementType {
    case tree(variant: Int) // 1 or 2
    case rock(variant: Int) // 1, 2, or stump
    case grass(variant: Int) // 1 or 2
    
    var imageName: String {
        switch self {
        case .tree(let variant): return "tree\(variant)"
        case .rock(let variant): 
            return variant == 3 ? "stump" : "rock\(variant)"
        case .grass(let variant): return "grass\(variant)"
        }
    }
    
    var isPassable: Bool {
        switch self {
        case .grass: return true
        case .tree, .rock: return true // Decorative only
        }
    }
}

struct GameElement {
    let type: ElementType
    let position: (x: Int, y: Int)
}
```

#### 4.2 Implement Element Placement System
**Files to Modify**:
- `ViewModels/GameViewModel.swift`
- `Scene/GameScene.swift`

**Integration**:
```swift
// In GameViewModel
@Published private(set) var decorativeElements: [GameElement] = []

// In GameScene
private func setupDecorativeElements() {
    for element in viewModel.decorativeElements {
        let texture = SKTexture(imageNamed: element.type.imageName)
        let node = SKSpriteNode(texture: texture)
        
        // Size based on element type
        let size = sizeForElement(element.type)
        node.size = size
        
        node.position = objectPositionFor(gridX: element.position.x, 
                                        gridY: element.position.y)
        updateObjectZPosition(node, type: .decorative, row: element.position.y)
        boardNode.addChild(node)
    }
}
```

#### 4.3 Update Z-Position System
**Files to Modify**:
- `Scene/GameScene.swift`

**Enhancement**:
```swift
enum GameObjectType {
    case player
    case decorative
    case obstacle
    
    var zOffset: CGFloat {
        switch self {
        case .player: return 5
        case .decorative: return 1
        case .obstacle: return 4
        }
    }
}
```

### Phase 5: UI System Enhancement
**Duration**: 2-3 days
**Risk Level**: Low

#### 5.1 Create Top Bar UI System
**New Files to Create**:
- `Views/GameTopBarView.swift`

**Implementation**:
```swift
struct GameTopBarView: View {
    @ObservedObject var playerStats: PlayerStats
    @ObservedObject var scoreManager = ScoreManager.shared
    
    var body: some View {
        HStack {
            // Coin Counter
            HStack {
                Image(ImageNames.coin.rawValue)
                Text("\(scoreManager.score)")
            }
            
            Spacer()
            
            // Health Bar
            HealthBarView(current: playerStats.hp, 
                         maximum: playerStats.maxHp)
            
            Spacer()
            
            // Pause Button
            Button(action: { /* pause action */ }) {
                Image(ImageNames.pause.rawValue)
            }
        }
        .padding()
        .background(Color.black.opacity(0.5))
    }
}
```

#### 5.2 Create Health Bar Component
**New Files to Create**:
- `Views/HealthBarView.swift`

**Implementation**:
```swift
struct HealthBarView: View {
    let current: Int
    let maximum: Int
    
    private var healthPercentage: Double {
        Double(current) / Double(maximum)
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(Color.red.opacity(0.3))
                
                Rectangle()
                    .fill(Color.red)
                    .frame(width: geometry.size.width * healthPercentage)
            }
        }
        .frame(width: 100, height: 8)
        .cornerRadius(4)
    }
}
```

#### 5.3 Update GameView Integration
**Files to Modify**:
- `Views/GameView.swift`

**Integration**:
```swift
var body: some View {
    ZStack {
        if let currentScene = scene {
            SpriteView(scene: currentScene)
                .ignoresSafeArea()
            
            VStack {
                GameTopBarView(playerStats: coordinator.playerStats)
                Spacer()
            }
        }
    }
    // ... rest of implementation
}
```

### Phase 6: Level Configuration Update
**Duration**: 1-2 days
**Risk Level**: Low

#### 6.1 Update LevelConfiguration
**Files to Modify**:
- `Managers/LevelManager.swift`

**Enhancement**:
```swift
struct LevelConfiguration {
    let gridWidth: Int = 15
    let gridHeight: Int = 10
    let fieldType: FieldType
    let playerStart: (x: Int, y: Int)
    let decorativeElements: [GameElement]
    let obstacles: [(x: Int, y: Int)] // Maintain for future use
    let emptyTiles: [(x: Int, y: Int)]
}
```

#### 6.2 Create Level Templates
**Implementation**:
```swift
extension LevelManager {
    private func createGrassFieldLevel() -> LevelConfiguration {
        LevelConfiguration(
            fieldType: .grass,
            playerStart: (x: 7, y: 1),
            decorativeElements: [
                GameElement(type: .tree(variant: 1), position: (x: 3, y: 5)),
                GameElement(type: .rock(variant: 1), position: (x: 8, y: 7)),
                GameElement(type: .grass(variant: 1), position: (x: 5, y: 3))
            ],
            obstacles: [],
            emptyTiles: []
        )
    }
}
```

### Phase 7: Visual Polish & Optimization
**Duration**: 1-2 days
**Risk Level**: Low

#### 7.1 Performance Optimization
**Tasks**:
- Optimize texture loading for decorative elements
- Implement object pooling for grid cells
- Optimize z-position calculations

#### 7.2 Visual Polish
**Tasks**:
- Fine-tune grid transparency
- Adjust element scaling
- Optimize color schemes for different field types

## Implementation Timeline

| Phase | Duration | Dependencies | Risk |
|-------|----------|--------------|------|
| Phase 1: Asset System | 2-3 days | None | Low |
| Phase 2: Field Transform | 3-4 days | Phase 1 | Medium |
| Phase 3: Player Enhancement | 2-3 days | Phase 1, 2 | Low |
| Phase 4: Decorative Elements | 3-4 days | Phase 1, 2, 3 | Medium |
| Phase 5: UI Enhancement | 2-3 days | Phase 3 | Low |
| Phase 6: Level Config | 1-2 days | Phase 4 | Low |
| Phase 7: Visual Polish | 1-2 days | All phases | Low |

**Total Estimated Duration**: 13-19 days

## Risk Mitigation

### Medium Risk Items
1. **Field Transformation**: Backup existing GameScene before major changes
2. **Decorative Elements**: Implement in isolated branch to test performance impact

### Rollback Strategy
- Maintain feature flags for old vs new systems during transition
- Implement progressive enhancement rather than full replacement
- Keep backup branches for each phase



## Backwards Compatibility

The refactoring maintains the following existing systems:
- MVVM architecture pattern
- Grid-based movement system
- Asset catalog structure
- SwiftUI + SpriteKit integration
- GameCoordinator pattern

## Future Enhancements

Post-refactoring opportunities:
- Enemy AI system integration
- Combat mechanics implementation
- Upgrade shop for player stats
- Multiple field types per level
- Dynamic weather effects
- Particle systems for enhanced visuals
