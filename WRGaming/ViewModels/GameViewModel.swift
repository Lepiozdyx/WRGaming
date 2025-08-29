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
    private let enemyManager = EnemyManager()
    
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
        if let adjacentEnemy = isAdjacentToEnemy(position: playerPosition) {
            startCombatWithEnemy(adjacentEnemy)
        }
    }
    
    func startNewGame() {
        // Reset all systems
        player = Player()
        gameState = .playing
        playerPosition = staticMap.playerStartPosition
        
        waveManager.resetWaves()
        resourceManager.resetResources()
        combatManager.endCombat() // Ensure combat is ended
        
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
        let spawns = enemyManager.spawnAlgorithm.generateEnemySpawns(
            gridSize: (width: gridWidth, height: gridHeight),
            playerStart: playerPosition,
            obstacles: obstaclePositions,
            decorativeElements: decorativeElements,
            emptyTiles: emptyTilePositions,
            waveConfig: waveConfig
        )
        
        let newEnemies = spawns.map { Enemy(type: $0.type, at: $0.position) }
        enemies = newEnemies
        enemyManager.enemies = newEnemies
        
        // Ensure game state is playing when wave starts
        if gameState != .gameOver && gameState != .victory {
            gameState = .playing
        }
    }
    
    private func onWaveComplete() {
        gameState = .waveComplete
        
        if waveManager.isFinalWave() && player.currentHealth > 0 {
            gameState = .victory
        } else {
            // Transition to next wave after delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
                guard let self = self else { return }
                self.startWave(self.currentWave + 1)
            }
        }
    }
    
    // MARK: - Combat Methods
    
    private func startCombatWithEnemy(_ enemy: Enemy) {
        guard gameState == .playing else { return }
        
        // Set combat state immediately to block player movement
        gameState = .inCombat
        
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
    
    func isAdjacentToEnemy(position: Position) -> Enemy? {
        return enemyManager.getAdjacentEnemy(to: position)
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
        // Update enemy state in our array
        if let index = enemies.firstIndex(where: { $0.id == enemy.id }) {
            enemies[index].startCombat()
        }
    }
    
    func combatDidEnd(enemy: Enemy, isEnemyDefeated: Bool, isPlayerDefeated: Bool) {
        // Handle combat results
        if isEnemyDefeated {
            // Remove defeated enemy and spawn resources
            if let index = enemies.firstIndex(where: { $0.id == enemy.id }) {
                let defeatedEnemy = enemies[index]
                enemies.remove(at: index)
                
                // Generate resource drops
                let occupiedPositions = Set(enemies.map { $0.position })
                let _ = resourceManager.generateDrops(
                    for: defeatedEnemy,
                    gridSize: (width: gridWidth, height: gridHeight),
                    occupiedPositions: occupiedPositions
                )
                updateActiveResources()
                
                // Check wave completion
                waveManager.enemyDefeated()
                if waveManager.checkWaveCompletion() {
                    onWaveComplete()
                    return // Exit early as onWaveComplete handles state transition
                }
            }
            
            // Return to playing state after successful combat
            gameState = .playing
            
        } else if isPlayerDefeated {
            // Game over
            gameState = .gameOver
        } else {
            // Combat ended for other reason (shouldn't happen normally)
            gameState = .playing
        }
        
        // Update enemy combat state
        if let index = enemies.firstIndex(where: { $0.id == enemy.id }) {
            enemies[index].endCombat()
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
