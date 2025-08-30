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
    
    // MARK: - Combat Control
    
    func startCombat(player: Player, enemy: Enemy) {
        guard !isInCombat else { return }
        
        isInCombat = true
        currentCombatEnemy = enemy
        
        delegate?.combatWillStart(enemy: enemy)
        
        // Calculate combat result based on player and enemy stats
        let combatResult = calculateCombatResult(player: player, enemy: enemy)
        
        // Start combat timer with calculated duration
        startCombatTimer(
            player: player,
            enemy: enemy,
            duration: combatResult.duration,
            playerSurvives: combatResult.playerSurvives,
            finalPlayerHealth: combatResult.finalPlayerHealth
        )
    }
    
    func endCombat() {
        isInCombat = false
        currentCombatEnemy = nil
        stopCombatTimer()
    }
    
    private func startCombatTimer(
        player: Player,
        enemy: Enemy,
        duration: TimeInterval,
        playerSurvives: Bool,
        finalPlayerHealth: Int
    ) {
        combatTimer = Timer.scheduledTimer(withTimeInterval: duration, repeats: false) { [weak self] _ in
            self?.completeCombat(
                player: player,
                enemy: enemy,
                playerSurvives: playerSurvives,
                finalPlayerHealth: finalPlayerHealth
            )
        }
    }
    
    private func stopCombatTimer() {
        combatTimer?.invalidate()
        combatTimer = nil
    }
    
    // MARK: - Combat Logic (Simplified: all units have 1 attack/sec)
    
    private struct CombatResult {
        let duration: TimeInterval
        let playerSurvives: Bool
        let finalPlayerHealth: Int
    }
    
    private func calculateCombatResult(player: Player, enemy: Enemy) -> CombatResult {
        // Simplified combat: both player and enemies have 1 attack/sec, so DPS = damage
        let playerDamage = player.baseDamage
        let enemyDamage = enemy.type.damage
        
        // Calculate time to kill each other (in seconds, since attack speed = 1)
        let timeToKillEnemy = Double(enemy.maxHealth) / Double(playerDamage)
        let timeToKillPlayer = Double(player.currentHealth) / Double(enemyDamage)
        
        // Combat ends when first participant dies
        let combatDuration = min(timeToKillEnemy, timeToKillPlayer)
        
        // Determine winner
        let playerSurvives = timeToKillEnemy <= timeToKillPlayer
        
        // Calculate final player health
        let damageToPlayer = Int(Double(enemyDamage) * combatDuration)
        let finalPlayerHealth = max(0, player.currentHealth - damageToPlayer)
        
        return CombatResult(
            duration: max(0.5, combatDuration), // Minimum combat duration for visual feedback
            playerSurvives: playerSurvives,
            finalPlayerHealth: finalPlayerHealth
        )
    }
    
    private func completeCombat(
        player: Player,
        enemy: Enemy,
        playerSurvives: Bool,
        finalPlayerHealth: Int
    ) {
        guard let currentEnemy = currentCombatEnemy else {
            endCombat()
            return
        }
        
        endCombat()
        
        // Update player health if took damage
        if finalPlayerHealth != player.currentHealth {
            delegate?.playerDidTakeDamage(newHealth: finalPlayerHealth)
        }
        
        if playerSurvives && finalPlayerHealth > 0 {
            // Player wins - enemy is defeated
            delegate?.combatDidEnd(enemy: currentEnemy, isEnemyDefeated: true, isPlayerDefeated: false)
        } else {
            // Player loses or dies
            delegate?.combatDidEnd(enemy: currentEnemy, isEnemyDefeated: false, isPlayerDefeated: finalPlayerHealth <= 0)
        }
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
        if isInCombat {
            endCombat()
        }
    }
    
    // MARK: - Cleanup
    
    deinit {
        stopCombatTimer()
    }
}
