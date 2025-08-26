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