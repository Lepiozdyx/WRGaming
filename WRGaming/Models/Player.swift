import Foundation

struct Player {
    var currentHealth: Int
    var maxHealth: Int // Changed from let to var to allow upgrades
    
    // Combat stats - base values from Terms.txt: hp 100, dmg 10, attack speed 1 атака/сек
    var baseDamage: Int = 10
    var attackSpeed: Double = 1.0 // attacks per second (corrected from 0.5 to 1.0)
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
    
    // MARK: - Upgrade system methods
    
    mutating func upgradeDamage(by amount: Int) {
        baseDamage += amount
    }
    
    mutating func upgradeArmor(by amount: Int) {
        armor += amount
    }
    
    mutating func upgradeMaxHealth(by amount: Int) {
        let healthPercentage = Float(currentHealth) / Float(maxHealth)
        maxHealth += amount
        // Maintain health percentage after upgrade
        currentHealth = Int(Float(maxHealth) * healthPercentage)
    }
    
    // MARK: - Upgrade application methods (for shop integration)
    
    mutating func applyDamageUpgrade(_ totalUpgradeValue: Int) {
        baseDamage = 10 + totalUpgradeValue // Base damage 10 + upgrades
    }
    
    mutating func applyArmorUpgrade(_ totalUpgradeValue: Int) {
        armor = totalUpgradeValue // Armor starts at 0 + upgrades
    }
    
    mutating func applyHealthUpgrade(_ totalUpgradeValue: Int) {
        let newMaxHealth = 100 + totalUpgradeValue // Base health 100 + upgrades
        if newMaxHealth != maxHealth {
            let oldMaxHealth = maxHealth
            maxHealth = newMaxHealth
            
            // Proportionally adjust current health if max health increased
            if newMaxHealth > oldMaxHealth {
                let healthRatio = Float(currentHealth) / Float(oldMaxHealth)
                currentHealth = Int(Float(newMaxHealth) * healthRatio)
            }
        }
    }
    
    // MARK: - Debug/Info methods
    
    func getStatsSummary() -> String {
        return """
        Health: \(currentHealth)/\(maxHealth)
        Damage: \(baseDamage)
        Armor: \(armor)
        Attack Speed: \(attackSpeed)/sec
        """
    }
    
    func getTotalUpgradePoints() -> Int {
        let damageUpgrade = max(0, baseDamage - 10) // Damage above base 10
        let healthUpgrade = max(0, maxHealth - 100) // Health above base 100
        let armorUpgrade = armor // All armor is from upgrades
        
        return damageUpgrade + healthUpgrade + armorUpgrade
    }
}
