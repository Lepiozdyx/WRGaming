import Foundation
import SpriteKit

class EnemyManager: ObservableObject {
    @Published var enemies: [Enemy] = []
    let spawnAlgorithm = EnemySpawnAlgorithm()
    private var textureCache: [EnemyType: [SKTexture]] = [:]
    
    init() {
        cacheTextures()
    }
    
    // MARK: - Enemy Queries
    
    func getEnemyAt(position: Position) -> Enemy? {
        return enemies.first { $0.position == position && !$0.isDead }
    }
    
    func getEnemyById(_ id: UUID) -> Enemy? {
        return enemies.first { $0.id == id }
    }
    
    func getEnemyIndex(by id: UUID) -> Int? {
        return enemies.firstIndex { $0.id == id }
    }
    
    // MARK: - Combat Management
    
    func startCombat(with enemyId: UUID) {
        guard let index = getEnemyIndex(by: enemyId) else { return }
        enemies[index].startCombat()
    }
    
    func endCombat(with enemyId: UUID) {
        guard let index = getEnemyIndex(by: enemyId) else { return }
        enemies[index].endCombat()
    }
    
    func dealDamage(to enemyId: UUID, amount: Int) {
        guard let index = getEnemyIndex(by: enemyId) else { return }
        enemies[index].takeDamage(amount: amount)
    }
    
    // MARK: - Adjacency Detection
    
    func getAdjacentEnemy(to position: Position) -> Enemy? {
        let adjacentPositions = position.adjacentPositions()
        
        for adjPos in adjacentPositions {
            if let enemy = getEnemyAt(position: adjPos), !enemy.isDead {
                return enemy
            }
        }
        
        return nil
    }
    
    // MARK: - Texture Management
    
    private func cacheTextures() {
        for enemyType in EnemyType.allCases {
            textureCache[enemyType] = enemyType.textures.map {
                SKTexture(imageNamed: $0.rawValue)
            }
        }
    }
    
    func getTextures(for type: EnemyType) -> [SKTexture] {
        return textureCache[type] ?? []
    }
    
    // MARK: - Enemy Management
    
    func addEnemy(_ enemy: Enemy) {
        enemies.append(enemy)
    }
    
    func removeEnemy(with id: UUID) {
        enemies.removeAll { $0.id == id }
    }
    
    func removeDefeatedEnemies() {
        enemies.removeAll { $0.isDead }
    }
    
    func getAliveEnemies() -> [Enemy] {
        return enemies.filter { !$0.isDead }
    }
    
    func getEnemyCount() -> Int {
        return enemies.count
    }
    
    func getAliveEnemyCount() -> Int {
        return getAliveEnemies().count
    }
    
    // MARK: - Reset
    
    func resetEnemies() {
        enemies.removeAll()
    }
    
    func resetEnemyHealth() {
        for i in 0..<enemies.count {
            enemies[i].resetHealth()
        }
    }
}
