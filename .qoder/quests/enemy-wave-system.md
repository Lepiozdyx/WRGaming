# Enemy Wave System Design

## Overview

This document outlines the design for implementing a comprehensive enemy wave system that transforms the current grid-based game into a progressive battle experience. The system introduces 20 waves of increasingly difficult enemy encounters, dynamic background changes based on wave progression, and a continuous gameplay loop where players battle enemies, collect resources, and advance through challenging waves until death or victory.

The wave system builds upon the existing MVVM architecture, leveraging the current GameViewModel, EnemyManager, and SpriteKit rendering pipeline while introducing new components for wave management, combat mechanics, and resource collection.

## Architecture

### Core Components Overview

```mermaid
graph TD
    A[GameViewModel] --> B[WaveManager]
    A --> C[EnemyManager]
    A --> D[CombatManager]
    A --> E[ResourceManager]
    
    B --> F[WaveConfiguration]
    B --> G[BackgroundController]
    
    C --> H[EnemySpawnAlgorithm]
    C --> I[EnemyNode]
    
    D --> J[BattleAnimationController]
    D --> K[HealthSystem]
    
    E --> L[DropSystem]
    E --> M[ResourceCollection]
    
    subgraph "View Layer"
        N[GameScene] --> O[VictoryView]
        N --> P[GameOverView]
    end
    
    A --> N
    
    style A fill:#bbf,stroke:#333
    style B fill:#f96,stroke:#333
    style D fill:#f96,stroke:#333
    style E fill:#f96,stroke:#333
    style N fill:#6f9,stroke:#333
```

### Wave Management Architecture

```mermaid
classDiagram
    class WaveManager {
        +currentWave: Int
        +isWaveComplete: Bool
        +waveConfiguration: WaveConfiguration
        +startWave(wave: Int)
        +checkWaveCompletion()
        +getNextWaveConfig()
        +resetWaves()
    }
    
    class WaveConfiguration {
        +waveNumber: Int
        +enemyComposition: [EnemyTypeCount]
        +backgroundType: FieldType
        +spawnDelay: TimeInterval
        +isValidWave(Int): Bool
    }
    
    class EnemyTypeCount {
        +type: EnemyType
        +count: Int
    }
    
    class BackgroundController {
        +updateBackground(FieldType)
        +transitionBackground(from: FieldType, to: FieldType)
    }
    
    WaveManager --> WaveConfiguration
    WaveConfiguration --> EnemyTypeCount
    WaveManager --> BackgroundController
```

## Wave System Mechanics

### Wave Progression Rules

The game implements a 20-wave progression system with specific enemy compositions and background themes:

| Waves | Enemy Composition | Background | Description |
|-------|------------------|------------|-------------|
| 1-3 | 3× Spitter, 2× Runner | .grassField | Tutorial waves with ranged and fast enemies |
| 4-7 | 2× Spitter, 2× Runner, 1× Bloater | .snowField | Introduction of tank enemy |
| 8-12 | 2× Runner, 2× Bloater, 1× Berserker | .sandField | High-damage melee threat |
| 13-17 | 3× Bloater, 2× Berserker | .grassField | Heavy resistance phase |
| 18-20 | 2× Bloater, 3× Berserker | .volcanicField | Final boss-level encounters |

### Enemy Type Definitions

```mermaid
classDiagram
    class EnemyType {
        <<enumeration>>
        +spitter
        +runner  
        +bloater
        +berserker
        +health: Int
        +damage: Int
        +textures: [ImageResource]
        +characterType: CharacterType
    }
    
    class EnemyStats {
        +spitter: (health: 30, damage: 8)
        +runner: (health: 20, damage: 12)
        +bloater: (health: 80, damage: 15)
        +berserker: (health: 60, damage: 25)
    }
    
    EnemyType --> EnemyStats
```

### Player Starting Position

The hero always spawns in the **bottom-right corner** of the grid at position `(gridWidth-1, 0)`, ensuring consistent starting conditions across all waves while maintaining safe distance from enemy spawn locations.

## Combat System

### Auto-Battle Mechanics

When the player moves adjacent to an enemy, automatic combat initiates with the following sequence:

```mermaid
sequenceDiagram
    participant Player
    participant GameViewModel
    participant CombatManager
    participant EnemyNode
    participant PlayerNode
    
    Player->>GameViewModel: Move to adjacent cell
    GameViewModel->>GameViewModel: Check isAdjacentToEnemy()
    GameViewModel->>CombatManager: startCombat(enemy, player)
    CombatManager->>PlayerNode: Block input controls
    CombatManager->>EnemyNode: Start battle animation
    CombatManager->>PlayerNode: Start battle animation
    
    loop Combat Loop
        CombatManager->>EnemyNode: Apply damage
        CombatManager->>EnemyNode: Update health bar
        alt Enemy Defeated
            CombatManager->>GameViewModel: Enemy defeated
            CombatManager->>ResourceManager: Spawn drops
        else Player Defeated
            CombatManager->>GameViewModel: Player defeated
            CombatManager->>GameScene: Show GameOver
        end
    end
    
    CombatManager->>PlayerNode: Restore input controls
```

### Battle Animation System

```mermaid
flowchart TD
    A[Combat Initiated] --> B[Block Player Input]
    B --> C[Scale Up Both Characters]
    C --> D[Start Health Bar Updates]
    D --> E[Calculate Damage Exchange]
    E --> F{Combat Resolved?}
    F -->|No| G[Apply Damage]
    G --> H[Update Health Displays]
    H --> E
    F -->|Yes| I[Scale Down Characters]
    I --> J[Hide Health Bars]
    J --> K{Enemy Defeated?}
    K -->|Yes| L[Spawn Resource Drops]
    K -->|No| M[Return to Idle]
    L --> N[Enable Cell Movement]
    M --> O[Restore Player Input]
    N --> O
```

## Resource System

### Drop Mechanics

Upon enemy defeat, resources appear in strategic locations:

```mermaid
graph TD
    A[Enemy Defeated] --> B[Calculate Drop Positions]
    B --> C[Enemy Cell + Adjacent Cells]
    C --> D[Generate Resources]
    D --> E[Coins: 5-15 per enemy]
    D --> F[Gems: 1-3 per enemy]
    E --> G[Place in Available Cells]
    F --> G
    G --> H[Player Collection Required]
    H --> I[Move to Resource Cell]
    I --> J[Auto-Collect on Entry]
    J --> K[Update Score Display]
```

### Collection Rules

- Resources spawn in the defeated enemy's cell and up to 4 adjacent cells
- Only empty, accessible cells receive drops (no obstacles/decoratives)
- Player must physically move to resource cells to collect
- Auto-collection occurs upon cell entry
- Resources persist until collected (no time limit)

## Wave Transition System

### Wave Completion Detection

```mermaid
flowchart TD
    A[All Enemies Defeated] --> B[Wave Complete Check]
    B --> C[Delay: 2.0 seconds]
    C --> D[Clear Remaining Resources]
    D --> E[Increment Wave Counter]
    E --> F{Wave <= 20?}
    F -->|Yes| G[Load Next Wave Config]
    F -->|No| H[Check Victory Condition]
    G --> I[Update Background]
    I --> J[Spawn New Enemies]
    J --> K[Ensure Player Safe Zone]
    K --> L[Resume Gameplay]
    H --> M{Player HP > 0?}
    M -->|Yes| N[Show Victory Screen]
    M -->|No| O[Show Game Over]
```

### Enemy Spawn Safety

New wave enemies spawn with safety constraints:
- Minimum 2-cell distance from player position
- No spawning in occupied cells (obstacles, decoratives, resources)
- Even distribution across available spawn points
- Maximum 5 enemies per wave regardless of grid size

## Background Transition System

### Dynamic Field Changes

```mermaid
stateDiagram-v2
    [*] --> GrassField: Waves 1-3
    GrassField --> SnowField: Wave 4
    SnowField --> SandField: Wave 8
    SandField --> GrassField: Wave 13
    GrassField --> VolcanicField: Wave 18
    VolcanicField --> [*]: Victory/Defeat
    
    note right of GrassField: .grassField color
    note right of SnowField: .snowField color
    note right of SandField: .sandField color
    note right of VolcanicField: .volcanicField color
```

### Background Controller Implementation

The BackgroundController manages seamless transitions between field types:

```mermaid
classDiagram
    class BackgroundController {
        +currentFieldType: FieldType
        +transitionDuration: TimeInterval
        +updateBackground(newType: FieldType)
        +animateTransition(from: FieldType, to: FieldType)
        -createBackgroundNode(FieldType): SKSpriteNode
        -fadeTransition(old: SKNode, new: SKNode)
    }
    
    class FieldType {
        <<enumeration>>
        +grassField
        +snowField
        +sandField
        +volcanicField
        +color: Color
    }
    
    BackgroundController --> FieldType
```

## Game State Management

### Enhanced GameViewModel

The existing GameViewModel expands to manage wave progression:

```mermaid
classDiagram
    class GameViewModel {
        +currentWave: Int
        +playerHealth: Int
        +playerMaxHealth: Int
        +collectedCoins: Int
        +collectedGems: Int
        +isInCombat: Bool
        +gameState: GameState
        
        +startNewWave()
        +processWaveCompletion()
        +handlePlayerDeath()
        +handleVictory()
        +resetToWave1()
    }
    
    class GameState {
        <<enumeration>>
        +playing
        +inCombat
        +waveComplete
        +gameOver
        +victory
    }
    
    class WaveManager {
        +currentWaveConfig: WaveConfiguration
        +remainingEnemies: Int
        +waveStartTime: Date
        
        +loadWave(Int): WaveConfiguration
        +checkCompletion(): Bool
        +getNextWave(): Int?
    }
    
    GameViewModel --> GameState
    GameViewModel --> WaveManager
```

### Victory and Defeat Conditions

#### Victory Scenario
- Player completes Wave 20 (defeats all 5 final enemies)
- Player health > 0 after final battle
- VictoryView displays final coin/gem totals
- Options: "New Game" or "Return to Menu"

#### Game Over Scenario  
- Player health reaches 0 during any battle
- GameOverView shows accumulated resources
- Options: "Restart" (begins at Wave 1) or "Return to Menu"

## Integration with Existing Systems

### MVVM Architecture Compatibility

The wave system integrates seamlessly with the existing MVVM pattern:

```mermaid
graph LR
    subgraph "View Layer"
        A[GameView] --> B[GameScene]
        B --> C[EnemyNode]
        B --> D[VictoryView]
        B --> E[GameOverView]
    end
    
    subgraph "ViewModel Layer"  
        F[GameViewModel] --> G[WaveManager]
        F --> H[CombatManager]
        F --> I[ResourceManager]
    end
    
    subgraph "Model Layer"
        J[Enemy] --> K[EnemyType]
        L[WaveConfiguration] --> M[EnemyTypeCount]
        N[ResourceDrop] --> O[DropType]
    end
    
    A --> F
    G --> L
    H --> J
    I --> N
    
    style F fill:#bbf,stroke:#333
    style B fill:#6f9,stroke:#333
```

### Asset Integration

The system leverages existing character assets from CharacterType:
- **Hero**: hero1, hero2 (player character)
- **Spitter**: spitter1, spitter2 (ranged enemy)
- **Runner**: runner1, runner2 (fast enemy)  
- **Bloater**: bloater1, bloater2 (tank enemy)
- **Berserker**: berserker1, berserker2 (high-damage enemy)

### Animation System Integration

Builds upon the existing dual-texture animation system:
- Player walking animation during movement
- Enemy idle animations during spawn
- Battle animations during combat (scale effects)
- Death animations for defeated enemies

## Testing Strategy

### Unit Testing Approach

```mermaid
graph TD
    A[WaveManager Tests] --> B[Wave Progression Logic]
    A --> C[Enemy Composition Validation]
    A --> D[Background Transition Logic]
    
    E[CombatManager Tests] --> F[Damage Calculation]
    E --> G[Health Management]
    E --> H[Battle State Transitions]
    
    I[ResourceManager Tests] --> J[Drop Generation]
    I --> K[Collection Mechanics]
    I --> L[Score Updates]
    
    M[Integration Tests] --> N[Full Wave Cycle]
    M --> O[Victory/Defeat Scenarios]
    M --> P[Multi-Wave Progression]
```

### Performance Considerations

- **Memory Management**: Reuse enemy nodes between waves
- **Texture Caching**: Pre-load all enemy textures at initialization
- **Animation Optimization**: Pool animation actions for repeated use
- **State Updates**: Batch @Published property updates to minimize UI refreshes

This design ensures the enemy wave system integrates smoothly with the existing codebase while providing an engaging progression-based gameplay experience that scales from tutorial-level encounters to challenging endgame battles.
