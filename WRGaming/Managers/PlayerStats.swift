import Foundation

class PlayerStats: ObservableObject {
    // MARK: - Published Properties
    
    @Published var hp: Int = 100
    @Published var maxHp: Int = 100
    @Published var damage: Int = 10
    @Published var attackSpeed: Double = 0.5 // attacks per second
    
    // MARK: - Computed Properties
    
    var healthPercentage: Double {
        guard maxHp > 0 else { return 0 }
        return Double(hp) / Double(maxHp)
    }
    
    var isAlive: Bool {
        hp > 0
    }
    
    // MARK: - Public Methods
    
    func takeDamage(_ amount: Int) {
        hp = max(0, hp - amount)
    }
    
    func heal(_ amount: Int) {
        hp = min(maxHp, hp + amount)
    }
    
    func resetToDefault() {
        hp = 100
        maxHp = 100
        damage = 10
        attackSpeed = 0.5
    }
    
    func increaseMaxHp(_ amount: Int) {
        maxHp += amount
        hp += amount // Also heal when increasing max HP
    }
    
    func increaseDamage(_ amount: Int) {
        damage += amount
    }
    
    func increaseAttackSpeed(_ amount: Double) {
        attackSpeed += amount
    }
}