import Foundation
import SpriteKit

protocol CombatManagerDelegate: AnyObject {
    func combatWillStart(enemy: Enemy)
    func combatDidEnd(enemy: Enemy, isEnemyDefeated: Bool, isPlayerDefeated: Bool)
    func playerDidTakeDamage(newHealth: Int)
}

class CombatManager: ObservableObject {
    weak var delegate: CombatManagerDelegate?
    
    @Published private(set) var isInCombat: Bool = false
    @Published private(set) var currentCombatEnemy: Enemy?
    
    private var combatTimer: Timer?
    
    // Player stats - simplified: hp 100, dmg 10, attack speed 1 атака/сек
    private let playerBaseDamage: Int = 10
    
    // MARK: - Combat Control
    
    func startCombat(player: Player, enemy: Enemy) {
        guard !isInCombat else { return }
        
        isInCombat = true
        currentCombatEnemy = enemy
        
        delegate?.combatWillStart(enemy: enemy)
        
        // Calculate combat duration based on enemy health and player damage
        let combatDuration = calculateCombatDuration(enemyHealth: enemy.maxHealth, playerDamage: playerBaseDamage)
        
        // Calculate if player survives the combat
        let playerSurvives = willPlayerSurvive(playerHealth: player.currentHealth,
                                             enemyDamage: enemy.type.damage,
                                             combatDuration: combatDuration)
        
        // Start combat timer
        startCombatTimer(player: player, enemy: enemy, duration: combatDuration, playerSurvives: playerSurvives)
    }
    
    func endCombat() {
        isInCombat = false
        currentCombatEnemy = nil
        stopCombatTimer()
    }
    
    private func startCombatTimer(player: Player, enemy: Enemy, duration: TimeInterval, playerSurvives: Bool) {
        combatTimer = Timer.scheduledTimer(withTimeInterval: duration, repeats: false) { [weak self] _ in
            self?.completeCombat(player: player, enemy: enemy, playerSurvives: playerSurvives)
        }
    }
    
    private func stopCombatTimer() {
        combatTimer?.invalidate()
        combatTimer = nil
    }
    
    // MARK: - Combat Logic
    
    private func calculateCombatDuration(enemyHealth: Int, playerDamage: Int) -> TimeInterval {
        // Combat duration = enemy health / player damage (in seconds)
        // Each attack deals damage every second
        let attacksNeeded = Double(enemyHealth) / Double(playerDamage)
        return ceil(attacksNeeded) // Round up to ensure enemy dies
    }
    
    private func willPlayerSurvive(playerHealth: Int, enemyDamage: Int, combatDuration: TimeInterval) -> Bool {
        // Calculate total damage player will receive during combat
        let attacksFromEnemy = Int(ceil(combatDuration)) // Enemy attacks each second
        let totalDamageToPlayer = attacksFromEnemy * enemyDamage
        
        return playerHealth > totalDamageToPlayer
    }
    
    private func completeCombat(player: Player, enemy: Enemy, playerSurvives: Bool) {
        guard let mutableEnemy = currentCombatEnemy else {
            endCombat()
            return
        }
        
        endCombat()
        
        if playerSurvives {
            // Player wins - enemy is defeated
            delegate?.combatDidEnd(enemy: mutableEnemy, isEnemyDefeated: true, isPlayerDefeated: false)
        } else {
            // Player loses - calculate final player health and update
            let finalPlayerHealth = calculateFinalPlayerHealth(
                initialHealth: player.currentHealth,
                enemyDamage: enemy.type.damage,
                combatDuration: calculateCombatDuration(enemyHealth: enemy.maxHealth, playerDamage: playerBaseDamage)
            )
            
            // Update player health immediately
            delegate?.playerDidTakeDamage(newHealth: finalPlayerHealth)
            
            if finalPlayerHealth <= 0 {
                delegate?.combatDidEnd(enemy: mutableEnemy, isEnemyDefeated: false, isPlayerDefeated: true)
            } else {
                // Player survived but took damage, enemy still defeated
                delegate?.combatDidEnd(enemy: mutableEnemy, isEnemyDefeated: true, isPlayerDefeated: false)
            }
        }
    }
    
    private func calculateFinalPlayerHealth(initialHealth: Int, enemyDamage: Int, combatDuration: TimeInterval) -> Int {
        let attacksFromEnemy = Int(ceil(combatDuration))
        let totalDamageToPlayer = attacksFromEnemy * enemyDamage
        return max(0, initialHealth - totalDamageToPlayer)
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
    
    // Combat stats - simplified: hp 100, dmg 10, attack speed 1 атака/сек
    var baseDamage: Int = 10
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
