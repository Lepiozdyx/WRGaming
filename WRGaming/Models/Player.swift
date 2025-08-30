import Foundation

struct Player {
    var currentHealth: Int
    let maxHealth: Int
    
    // Combat stats - base values from Terms.txt: hp 100, dmg 10, attack speed 0.5 атака/сек
    var baseDamage: Int = 10
    var attackSpeed: Double = 0.5 // attacks per second
    var armor: Int = 0 // damage reduction
    
    init(maxHealth: Int = 100) {
        self.maxHealth = maxHealth
        self.currentHealth = maxHealth
    }
    
    mutating func takeDamage(amount: Int) {
        let actualDamage = max(1, amount - armor) // Armor reduces damage but minimum 1
        currentHealth = max(0, currentHealth - actualDamage)
    }
    
    mutating func heal(amount: Int) {
        currentHealth = min(maxHealth, currentHealth + amount)
    }
    
    mutating func resetHealth() {
        currentHealth = maxHealth
    }
    
    var isDead: Bool {
        return currentHealth <= 0
    }
    
    var healthPercentage: Float {
        return Float(currentHealth) / Float(maxHealth)
    }
    
    // Upgrade system methods (for future shop implementation)
    mutating func upgradeDamage(by amount: Int) {
        baseDamage += amount
    }
    
    mutating func upgradeArmor(by amount: Int) {
        armor += amount
    }
    
    mutating func upgradeMaxHealth(by amount: Int) {
        let oldMax = maxHealth
        let newMax = maxHealth + amount
        // Increase current health proportionally
        currentHealth = Int((Float(currentHealth) / Float(oldMax)) * Float(newMax))
    }
}
