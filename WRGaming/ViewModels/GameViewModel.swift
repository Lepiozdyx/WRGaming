import Foundation

class GameViewModel: ObservableObject {
    // MARK: - Types
    
    enum Direction {
        case up, down, left, right
    }
    
    // MARK: - Public Properties
    
    let gridWidth: Int
    let gridHeight: Int
    let fieldType: FieldType
    
    @Published private(set) var playerPosition: (x: Int, y: Int)
    @Published private(set) var isGameLost = false
    @Published private(set) var enemies: [Enemy] = []
    
    let obstaclePositions: [(x: Int, y: Int)]
    let emptyTilePositions: [(x: Int, y: Int)]
    let decorativeElements: [GameElement]
    
    // MARK: - Private Properties
    
    private let initialPlayerPosition: (x: Int, y: Int)
    private let enemyManager = EnemyManager()
    
    // MARK: - Initialization
    
    init(configuration: LevelConfiguration) {
        self.gridWidth = configuration.gridWidth
        self.gridHeight = configuration.gridHeight
        self.fieldType = configuration.fieldType
        
        self.playerPosition = (configuration.playerStart.x, configuration.playerStart.y)
        self.obstaclePositions = configuration.obstacles.map { ($0.x, $0.y) }
        self.emptyTilePositions = configuration.emptyTiles.map { ($0.x, $0.y) }
        self.decorativeElements = configuration.decorativeElements
        
        self.initialPlayerPosition = (configuration.playerStart.x, configuration.playerStart.y)
        
        // Initialize enemies
        self.enemies = enemyManager.generateEnemies(for: configuration)
    }
    
    // MARK: - Public Methods
    
    func movePlayer(direction: Direction) {
        var newPosition = playerPosition
        
        switch direction {
        case .up:    newPosition.y += 1
        case .down:  newPosition.y -= 1
        case .left:  newPosition.x -= 1
        case .right: newPosition.x += 1
        }
        
        guard isValidPositionForPlayer(newPosition) else { return }
        playerPosition = newPosition
    }
    
    func resetGame() {
        isGameLost = false
        playerPosition = initialPlayerPosition
        enemyManager.resetEnemyHealth()
        enemies = enemyManager.enemies
    }
    
    // MARK: - Enemy Methods
    
    func initializeEnemies(for configuration: LevelConfiguration) {
        enemies = enemyManager.generateEnemies(for: configuration)
    }
    
    func getEnemyAt(position: (x: Int, y: Int)) -> Enemy? {
        return enemyManager.getEnemyAt(position: Position(x: position.x, y: position.y))
    }
    
    func isAdjacentToEnemy(position: (x: Int, y: Int)) -> Enemy? {
        return enemyManager.getAdjacentEnemy(to: Position(x: position.x, y: position.y))
    }
    
    func startCombatWithEnemy(_ enemy: Enemy) {
        enemyManager.startCombat(with: enemy.id)
        // Update the published enemies array
        enemies = enemyManager.enemies
    }
    
    func endCombatWithEnemy(_ enemy: Enemy) {
        enemyManager.endCombat(with: enemy.id)
        // Update the published enemies array
        enemies = enemyManager.enemies
    }
    
    // MARK: - Private Methods
    
    private func isValidPositionForPlayer(_ pos: (x: Int, y: Int)) -> Bool {
        isValidPosition(pos) &&
        !hasObstacle(at: pos) &&
        !isEmptyTile(position: pos)
    }
    
    private func isValidPosition(_ pos: (x: Int, y: Int)) -> Bool {
        pos.x >= 0 && pos.x < gridWidth && pos.y >= 0 && pos.y < gridHeight
    }
    
    private func hasObstacle(at position: (x: Int, y: Int)) -> Bool {
        obstaclePositions.contains { $0.x == position.x && $0.y == position.y }
    }
    
    private func isEmptyTile(position: (x: Int, y: Int)) -> Bool {
        emptyTilePositions.contains { $0.x == position.x && $0.y == position.y }
    }
}
