import Foundation

class GameViewModel: ObservableObject {
    // MARK: - Types
    
    enum Direction {
        case up, down, left, right
    }
    
    // MARK: - Public Properties
    
    let gridWidth: Int
    let gridHeight: Int
    let decorativeElements: [GameElement]
    let obstaclePositions: [Position]
    let emptyTilePositions: [Position]
    
    @Published private(set) var playerPosition: Position
    @Published private(set) var enemies: [Enemy] = []
    @Published private(set) var gameState: GameState = .playing
    @Published private(set) var player: Player = Player()
    @Published private(set) var currentWave: Int = 1
    @Published private(set) var totalCoins: Int = 0
    @Published private(set) var totalGems: Int = 0
    @Published private(set) var activeResources: [ResourceDrop] = []
    
    // MARK: - Private Properties
    
    private let staticMap = StaticMapConfiguration.shared
    private let waveManager = WaveManager()
    private let combatManager = CombatManager()
    private let resourceManager = ResourceManager()
    private let spawnAlgorithm = EnemySpawnAlgorithm()
    
    // MARK: - Initialization
    
    init() {
        // Use static map configuration
        self.gridWidth = staticMap.gridSize.width
        self.gridHeight = staticMap.gridSize.height
        self.decorativeElements = staticMap.decorativeElements
        self.obstaclePositions = staticMap.obstacles
        self.emptyTilePositions = staticMap.emptyTiles
        
        // Player starts at predefined position (bottom-right)
        self.playerPosition = staticMap.playerStartPosition
        
        setupDelegates()
        startNewGame()
    }
    
    // MARK: - Public Methods
    
    func movePlayer(direction: Direction) {
        guard gameState == .playing else { return }
        
        var newPosition = playerPosition
        
        switch direction {
        case .up:    newPosition = Position(x: newPosition.x, y: newPosition.y + 1)
        case .down:  newPosition = Position(x: newPosition.x, y: newPosition.y - 1)
        case .left:  newPosition = Position(x: newPosition.x - 1, y: newPosition.y)
        case .right: newPosition = Position(x: newPosition.x + 1, y: newPosition.y)
        }
        
        guard isValidPositionForPlayer(newPosition) else { return }
        
        // Check for resource collection
        if let resource = resourceManager.getResourceAt(position: newPosition) {
            collectResource(resource)
        }
        
        playerPosition = newPosition
        
        // Check for adjacent enemies after movement
        if let adjacentEnemy = getAdjacentEnemy(to: playerPosition) {
            startCombatWithEnemy(adjacentEnemy)
        }
    }
    
    func startNewGame() {
        // Reset all systems
        let newPlayer = Player()
        player = newPlayer
        gameState = .playing
        playerPosition = staticMap.playerStartPosition
        
        waveManager.resetWaves()
        resourceManager.resetResources()
        combatManager.endCombat()
        
        // Reset totals
        totalCoins = 0
        totalGems = 0
        enemies.removeAll()
        
        // Start first wave
        startWave(1)
    }
    
    func getCurrentFieldType() -> FieldType {
        return staticMap.getFieldType(for: currentWave)
    }
    
    // MARK: - Wave Management
    
    private func startWave(_ wave: Int) {
        waveManager.startWave(wave)
        currentWave = wave
        
        // Generate enemies for this wave using static map configuration
        let waveConfig = waveManager.currentWaveConfig
        let spawns = spawnAlgorithm.generateEnemySpawns(
            gridSize: (width: gridWidth, height: gridHeight),
            playerStart: playerPosition,
            obstacles: obstaclePositions,
            decorativeElements: decorativeElements,
            emptyTiles: emptyTilePositions,
            waveConfig: waveConfig
        )
        
        let newEnemies = spawns.map { Enemy(type: $0.type, at: $0.position) }
        enemies = newEnemies
        
        // Always ensure game state is playing when wave starts
        gameState = .playing
    }
    
    private func onWaveComplete() {
        if waveManager.isFinalWave() && player.currentHealth > 0 {
            gameState = .victory
        } else if currentWave < 20 {
            // Immediately start next wave without changing gameState to .waveComplete
            // This keeps the game responsive
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                guard let self = self else { return }
                self.startWave(self.currentWave + 1)
            }
        } else {
            gameState = .victory
        }
    }
    
    // MARK: - Enemy Management (Consolidated)
    
    private func getAdjacentEnemy(to position: Position) -> Enemy? {
        let adjacentPositions = position.adjacentPositions()
        
        for adjPos in adjacentPositions {
            if let enemy = enemies.first(where: { $0.position == adjPos && !$0.isDead }) {
                return enemy
            }
        }
        
        return nil
    }
    
    private func updateEnemyById(_ enemyId: UUID, updateBlock: (inout Enemy) -> Void) {
        if let index = enemies.firstIndex(where: { $0.id == enemyId }) {
            updateBlock(&enemies[index])
        }
    }
    
    // MARK: - Combat Methods
    
    private func startCombatWithEnemy(_ enemy: Enemy) {
        guard gameState == .playing else { return }
        
        // Set combat state immediately to block player movement
        gameState = .inCombat
        
        // Update enemy combat state
        updateEnemyById(enemy.id) { $0.startCombat() }
        
        // Start combat through combat manager
        combatManager.startCombat(player: player, enemy: enemy)
    }
    
    private func setupDelegates() {
        combatManager.delegate = self
        resourceManager.delegate = self
    }
    
    // MARK: - Resource Management
    
    private func collectResource(_ resource: ResourceDrop) {
        if let _ = resourceManager.collectResource(at: resource.position) {
            totalCoins = resourceManager.totalCoins
            totalGems = resourceManager.totalGems
            updateActiveResources()
        }
    }
    
    private func updateActiveResources() {
        activeResources = resourceManager.activeDrops
    }
    
    // MARK: - Position Validation
    
    private func isValidPositionForPlayer(_ position: Position) -> Bool {
        return isValidPosition(position) &&
               !hasObstacle(at: position) &&
               !isEmptyTile(position: position)
    }
    
    private func isValidPosition(_ position: Position) -> Bool {
        return position.x >= 0 && position.x < gridWidth &&
               position.y >= 0 && position.y < gridHeight
    }
    
    private func hasObstacle(at position: Position) -> Bool {
        return obstaclePositions.contains(position)
    }
    
    private func isEmptyTile(position: Position) -> Bool {
        return emptyTilePositions.contains(position)
    }
    
    // MARK: - Helper Methods
    
    func hasDecorativeElement(at position: Position) -> Bool {
        return staticMap.hasDecorativeElement(at: position)
    }
    
    func getDecorativeElement(at position: Position) -> GameElement? {
        return staticMap.getDecorativeElement(at: position)
    }
}

// MARK: - CombatManagerDelegate

extension GameViewModel: CombatManagerDelegate {
    func combatWillStart(enemy: Enemy) {
        // Enemy combat state is already updated in startCombatWithEnemy
    }
    
    func combatDidEnd(enemy: Enemy, isEnemyDefeated: Bool, isPlayerDefeated: Bool) {
        // Handle combat results
        if isEnemyDefeated {
            // Remove defeated enemy
            enemies.removeAll { $0.id == enemy.id }
            
            // Generate resource drops
            let occupiedPositions = Set(enemies.map { $0.position })
            let _ = resourceManager.generateDrops(
                for: enemy,
                gridSize: (width: gridWidth, height: gridHeight),
                occupiedPositions: occupiedPositions
            )
            updateActiveResources()
            
            // Check wave completion
            waveManager.enemyDefeated()
            if waveManager.checkWaveCompletion() {
                onWaveComplete()
            } else {
                // Return to playing state after successful combat
                gameState = .playing
            }
            
        } else if isPlayerDefeated {
            // Game over
            gameState = .gameOver
        } else {
            // Combat ended for other reason - return to playing
            gameState = .playing
        }
        
        // Update enemy combat state (if still exists)
        updateEnemyById(enemy.id) { $0.endCombat() }
    }
    
    func playerDidTakeDamage(newHealth: Int) {
        // CRITICAL FIX: Properly update player struct to trigger @Published
        var updatedPlayer = player
        updatedPlayer.currentHealth = newHealth
        player = updatedPlayer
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
