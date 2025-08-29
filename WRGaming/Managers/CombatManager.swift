import Foundation
import SpriteKit

protocol CombatManagerDelegate: AnyObject {
    func combatWillStart(enemy: Enemy)
    func combatDidEnd(enemy: Enemy, isEnemyDefeated: Bool, isPlayerDefeated: Bool)
    func playerDidTakeDamage(newHealth: Int)
    func enemyDidTakeDamage(enemy: Enemy, newHealth: Int)
}

class CombatManager: ObservableObject {
    weak var delegate: CombatManagerDelegate?
    
    @Published private(set) var isInCombat: Bool = false
    @Published private(set) var currentCombatEnemy: Enemy?
    
    private var combatTimer: Timer?
    private let combatInterval: TimeInterval = 1.0 // 1 attack per second
    
    // Player stats (will be enhanced with upgrade system later)
    private let playerBaseDamage: Int = 20
    
    // MARK: - Combat Control
    
    func startCombat(player: Player, enemy: Enemy) {
        guard !isInCombat else { return }
        
        isInCombat = true
        currentCombatEnemy = enemy
        
        delegate?.combatWillStart(enemy: enemy)
        
        // Start combat timer for damage exchange
        startCombatTimer(player: player, enemy: enemy)
    }
    
    func endCombat() {
        isInCombat = false
        currentCombatEnemy = nil
        stopCombatTimer()
    }
    
    private func startCombatTimer(player: Player, enemy: Enemy) {
        combatTimer = Timer.scheduledTimer(withTimeInterval: combatInterval, repeats: true) { [weak self] _ in
            self?.processCombatRound(player: player, enemy: enemy)
        }
    }
    
    private func stopCombatTimer() {
        combatTimer?.invalidate()
        combatTimer = nil
    }
    
    // MARK: - Combat Logic
    
    private func processCombatRound(player: Player, enemy: Enemy) {
        guard var mutableEnemy = currentCombatEnemy else {
            endCombat()
            return
        }
        
        // Player attacks enemy first
        let damageToEnemy = calculateDamageToEnemy(playerDamage: playerBaseDamage)
        mutableEnemy.takeDamage(amount: damageToEnemy)
        currentCombatEnemy = mutableEnemy
        
        delegate?.enemyDidTakeDamage(enemy: mutableEnemy, newHealth: mutableEnemy.currentHealth)
        
        // Check if enemy is defeated
        if mutableEnemy.isDead {
            endCombat()
            delegate?.combatDidEnd(enemy: mutableEnemy, isEnemyDefeated: true, isPlayerDefeated: false)
            return
        }
        
        // Enemy attacks player if still alive
        let damageToPlayer = calculateDamageToPlayer(enemyDamage: mutableEnemy.type.damage)
        let newPlayerHealth = max(0, player.currentHealth - damageToPlayer)
        
        // Update player health through delegate
        delegate?.playerDidTakeDamage(newHealth: newPlayerHealth)
        
        // Check if player is defeated
        if newPlayerHealth <= 0 {
            endCombat()
            delegate?.combatDidEnd(enemy: mutableEnemy, isEnemyDefeated: false, isPlayerDefeated: true)
            return
        }
    }
    
    private func calculateDamageToEnemy(playerDamage: Int) -> Int {
        // Apply some randomness to damage (±20%)
        let randomMultiplier = Double.random(in: 0.8...1.2)
        let damage = max(1, Int(Double(playerDamage) * randomMultiplier))
        return damage
    }
    
    private func calculateDamageToPlayer(enemyDamage: Int) -> Int {
        // Apply some randomness to damage (±20%)
        let randomMultiplier = Double.random(in: 0.8...1.2)
        let damage = max(1, Int(Double(enemyDamage) * randomMultiplier))
        return damage
    }
    
    // MARK: - Combat State Queries
    
    func isCombatActive() -> Bool {
        return isInCombat
    }
    
    func getCurrentCombatEnemy() -> Enemy? {
        return currentCombatEnemy
    }
    
    // MARK: - Ultimate Ability (Future Feature)
    
    func executeUltimate(againstEnemies enemies: [Enemy]) {
        // TODO: Implement ultimate ability that defeats all current enemies
        // This will be called from GameViewModel when ultimate button is pressed
        // For now, just end current combat if active
        if isInCombat {
            endCombat()
        }
    }
    
    // MARK: - Cleanup
    
    deinit {
        stopCombatTimer()
    }
}

// MARK: - Player Model

struct Player {
    var currentHealth: Int
    let maxHealth: Int
    
    // Combat stats (will be enhanced with upgrade system)
    var baseDamage: Int = 20
    var attackSpeed: Double = 1.0 // attacks per second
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
    
    // Upgrade system methods (for future implementation)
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
