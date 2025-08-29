import Foundation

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
    
    mutating func takeDamage(amount: Int) {
        currentHealth = max(0, currentHealth - amount)
    }
    
    mutating func resetHealth() {
        currentHealth = maxHealth
        isInCombat = false
    }
    
    mutating func startCombat() {
        isInCombat = true
    }
    
    mutating func endCombat() {
        isInCombat = false
    }
}

enum EnemyType: String, CaseIterable {
    case spitter
    case runner
    case bloater
    case berserker
    
    var health: Int {
        switch self {
        case .spitter: return 20
        case .runner: return 30
        case .bloater: return 40
        case .berserker: return 50
        }
    }
    
    var damage: Int {
        switch self {
        case .spitter: return 10
        case .runner: return 10
        case .bloater: return 20
        case .berserker: return 25
        }
    }
    
    var attackSpeed: TimeInterval {
        return 1.0
    }
    
    var textures: [ImageNames] {
        switch self {
        case .spitter: return [.spitter1, .spitter2]
        case .runner: return [.runner1, .runner2]
        case .bloater: return [.bloater1, .bloater2]
        case .berserker: return [.berserker1, .berserker2]
        }
    }
    
    var sizeScale: (width: CGFloat, height: CGFloat) {
        switch self {
        case .spitter:
            return (width: 0.7, height: 0.6)
        case .runner:
            return (width: 0.6, height: 0.7)
        case .bloater:
            return (width: 0.8, height: 0.8)
        case .berserker:
            return (width: 0.7, height: 0.7)
        }
    }
    
    var displayName: String {
        switch self {
        case .spitter: return "Spitter"
        case .runner: return "Runner"
        case .bloater: return "Bloater"
        case .berserker: return "Berserker"
        }
    }
    
    var coinDrop: Int {
        switch self {
        case .spitter: return 1
        case .runner: return 2
        case .bloater: return 3
        case .berserker: return 4
        }
    }
    
    var gemDrop: Int {
        switch self {
        case .spitter: return 1
        case .runner: return 2
        case .bloater: return 3
        case .berserker: return 4  
        }
    }
}
