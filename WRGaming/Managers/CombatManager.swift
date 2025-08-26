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
    
    // Player stats
    private let playerDamage: Int = 20
    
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
        
        // Player attacks enemy
        let damageToEnemy = calculateDamage(attacker: playerDamage, defender: mutableEnemy.type.health)
        mutableEnemy.takeDamage(amount: damageToEnemy)
        currentCombatEnemy = mutableEnemy
        
        delegate?.enemyDidTakeDamage(enemy: mutableEnemy, newHealth: mutableEnemy.currentHealth)
        
        // Check if enemy is defeated
        if mutableEnemy.isDead {
            endCombat()
            delegate?.combatDidEnd(enemy: mutableEnemy, isEnemyDefeated: true, isPlayerDefeated: false)
            return
        }
        
        // Enemy attacks player
        let damageToPlayer = calculateDamage(attacker: mutableEnemy.type.damage, defender: player.maxHealth)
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
    
    private func calculateDamage(attacker damage: Int, defender maxHealth: Int) -> Int {
        // Simple damage calculation with some randomness
        let baseDamage = damage
        let randomMultiplier = Double.random(in: 0.8...1.2) // ±20% variance
        return max(1, Int(Double(baseDamage) * randomMultiplier))
    }
    
    // MARK: - Combat State
    
    func isCombatActive() -> Bool {
        return isInCombat
    }
    
    func getCurrentCombatEnemy() -> Enemy? {
        return currentCombatEnemy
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
    
    init(maxHealth: Int = 100) {
        self.maxHealth = maxHealth
        self.currentHealth = maxHealth
    }
    
    mutating func takeDamage(amount: Int) {
        currentHealth = max(0, currentHealth - amount)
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
}