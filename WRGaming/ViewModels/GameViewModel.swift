import Foundation

enum GameState {
    case playing
    case inCombat
    case waveComplete
    case gameOver
    case victory
}

class GameViewModel: ObservableObject {
    // MARK: - Types
    
    enum Direction {
        case up, down, left, right
    }
    
    // MARK: - Public Properties
    
    let gridWidth: Int
    let gridHeight: Int
    
    @Published private(set) var playerPosition: (x: Int, y: Int)
    @Published private(set) var enemies: [Enemy] = []
    @Published private(set) var gameState: GameState = .playing
    @Published private(set) var player: Player = Player()
    @Published private(set) var currentWave: Int = 1
    @Published private(set) var totalCoins: Int = 0
    @Published private(set) var totalGems: Int = 0
    @Published private(set) var activeResources: [ResourceDrop] = []
    
    let obstaclePositions: [(x: Int, y: Int)]
    let emptyTilePositions: [(x: Int, y: Int)]
    let decorativeElements: [GameElement]
    
    // MARK: - Private Properties
    
    private let waveManager = WaveManager()
    private let combatManager = CombatManager()
    private let resourceManager = ResourceManager()
    private let enemyManager = EnemyManager()
    
    // MARK: - Initialization
    
    init(gridWidth: Int = 15, gridHeight: Int = 10) {
        self.gridWidth = gridWidth
        self.gridHeight = gridHeight
        
        // Hero always starts in bottom-right corner
        self.playerPosition = (gridWidth - 1, 0)
        
        // Basic configuration for wave-based gameplay
        self.obstaclePositions = []
        self.emptyTilePositions = []
        self.decorativeElements = []
        
        setupDelegates()
        startNewGame()
    }
    
    // MARK: - Public Methods
    
    func movePlayer(direction: Direction) {
        guard gameState == .playing else { return }
        
        var newPosition = playerPosition
        
        switch direction {
        case .up:    newPosition.y += 1
        case .down:  newPosition.y -= 1
        case .left:  newPosition.x -= 1
        case .right: newPosition.x += 1
        }
        
        guard isValidPositionForPlayer(newPosition) else { return }
        
        // Check for resource collection
        if let resource = resourceManager.getResourceAt(position: Position(x: newPosition.x, y: newPosition.y)) {
            collectResource(resource)
        }
        
        playerPosition = newPosition
        
        // Check for adjacent enemies after movement
        if let adjacentEnemy = isAdjacentToEnemy(position: playerPosition) {
            startCombatWithEnemy(adjacentEnemy)
        }
    }
    
    func startNewGame() {
        // Reset all systems
        player = Player()
        gameState = .playing
        playerPosition = (gridWidth - 1, 0)
        
        waveManager.resetWaves()
        resourceManager.resetResources()
        
        // Start first wave
        startWave(1)
    }
    
    func getCurrentFieldType() -> FieldType {
        return waveManager.currentWaveConfig.backgroundType
    }
    
    
    // MARK: - Wave Management
    
    private func startWave(_ wave: Int) {
        waveManager.startWave(wave)
        currentWave = wave
        
        // Generate enemies for this wave
        let waveConfig = waveManager.currentWaveConfig
        let spawns = enemyManager.spawnAlgorithm.generateEnemySpawns(
            gridSize: (width: gridWidth, height: gridHeight),
            playerStart: Position(x: playerPosition.x, y: playerPosition.y),
            obstacles: [],
            decorativeElements: [],
            emptyTiles: [],
            waveConfig: waveConfig
        )
        
        let newEnemies = spawns.map { Enemy(type: $0.type, at: $0.position) }
        enemies = newEnemies
        enemyManager.enemies = newEnemies
    }
    
    private func onWaveComplete() {
        gameState = .waveComplete
        
        if waveManager.isFinalWave() && player.currentHealth > 0 {
            gameState = .victory
        } else {
            // Transition to next wave after delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
                self?.startWave(self?.currentWave ?? 1 + 1)
                self?.gameState = .playing
            }
        }
    }
    
    // MARK: - Combat Methods
    
    private func startCombatWithEnemy(_ enemy: Enemy) {
        guard gameState == .playing else { return }
        gameState = .inCombat
        combatManager.startCombat(player: player, enemy: enemy)
    }
    
    private func setupDelegates() {
        combatManager.delegate = self
        resourceManager.delegate = self
    }
    
    // MARK: - Resource Management
    
    private func collectResource(_ resource: ResourceDrop) {
        if let collected = resourceManager.collectResource(at: resource.position) {
            totalCoins = resourceManager.totalCoins
            totalGems = resourceManager.totalGems
            updateActiveResources()
        }
    }
    
    private func updateActiveResources() {
        activeResources = resourceManager.activeDrops
    }
    
    
    func isAdjacentToEnemy(position: (x: Int, y: Int)) -> Enemy? {
        return enemyManager.getAdjacentEnemy(to: Position(x: position.x, y: position.y))
    }
    
    // MARK: - Private Methods
    
    private func isValidPositionForPlayer(_ pos: (x: Int, y: Int)) -> Bool {
        return isValidPosition(pos) && !hasObstacle(at: pos) && !isEmptyTile(position: pos)
    }
    
    private func isValidPosition(_ pos: (x: Int, y: Int)) -> Bool {
        return pos.x >= 0 && pos.x < gridWidth && pos.y >= 0 && pos.y < gridHeight
    }
    
    private func hasObstacle(at position: (x: Int, y: Int)) -> Bool {
        return obstaclePositions.contains { $0.x == position.x && $0.y == position.y }
    }
    
    private func isEmptyTile(position: (x: Int, y: Int)) -> Bool {
        return emptyTilePositions.contains { $0.x == position.x && $0.y == position.y }
    }
}

// MARK: - CombatManagerDelegate

extension GameViewModel: CombatManagerDelegate {
    func combatWillStart(enemy: Enemy) {
        // Combat UI will be handled by GameScene
    }
    
    func combatDidEnd(enemy: Enemy, isEnemyDefeated: Bool, isPlayerDefeated: Bool) {
        if isEnemyDefeated {
            // Remove enemy and spawn resources
            if let index = enemies.firstIndex(where: { $0.id == enemy.id }) {
                let defeatedEnemy = enemies[index]
                enemies.remove(at: index)
                
                // Generate resource drops
                let occupiedPositions = Set(enemies.map { $0.position })
                let drops = resourceManager.generateDrops(
                    for: defeatedEnemy,
                    gridSize: (width: gridWidth, height: gridHeight),
                    occupiedPositions: occupiedPositions
                )
                updateActiveResources()
                
                // Check wave completion
                waveManager.enemyDefeated()
                if waveManager.checkWaveCompletion() {
                    onWaveComplete()
                }
            }
        } else if isPlayerDefeated {
            gameState = .gameOver
        }
        
        if gameState != .inCombat {
            gameState = .playing
        }
    }
    
    func playerDidTakeDamage(newHealth: Int) {
        player.currentHealth = newHealth
    }
    
    func enemyDidTakeDamage(enemy: Enemy, newHealth: Int) {
        if let index = enemies.firstIndex(where: { $0.id == enemy.id }) {
            enemies[index].currentHealth = newHealth
        }
    }
}

// MARK: - ResourceManagerDelegate

extension GameViewModel: ResourceManagerDelegate {
    func resourceDropsSpawned(_ drops: [ResourceDrop]) {
        updateActiveResources()
    }
    
    func resourceCollected(_ resource: ResourceDrop) {
        updateActiveResources()
    }
}
