import Foundation
import SpriteKit

class EnemyManager: ObservableObject {
    @Published var enemies: [Enemy] = []
    let spawnAlgorithm = EnemySpawnAlgorithm()
    private var textureCache: [EnemyType: [SKTexture]] = [:]
    
    init() {
        cacheTextures()
    }
    
    // MARK: - Enemy Generation
    
    func generateEnemies(for configuration: LevelConfiguration) -> [Enemy] {
        // Convert level to wave configuration
        let waveNumber = configuration.waveNumber
        let waveConfig = WaveConfiguration.configuration(for: waveNumber)
        
        let enemySpawns = spawnAlgorithm.generateEnemySpawns(
            gridSize: (width: configuration.gridWidth, height: configuration.gridHeight),
            playerStart: configuration.playerStart,
            obstacles: configuration.obstacles,
            decorativeElements: configuration.decorativeElements,
            emptyTiles: configuration.emptyTiles,
            waveConfig: waveConfig
        )
        
        let newEnemies = enemySpawns.map { spawnData in
            Enemy(type: spawnData.type, at: spawnData.position)
        }
        
        enemies = newEnemies
        return newEnemies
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
        let adjacentPositions = [
            Position(x: position.x + 1, y: position.y),
            Position(x: position.x - 1, y: position.y),
            Position(x: position.x, y: position.y + 1),
            Position(x: position.x, y: position.y - 1)
        ]
        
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
