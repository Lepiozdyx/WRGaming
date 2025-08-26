import Foundation

struct EnemySpawnData {
    let type: EnemyType
    let position: Position
}

class EnemySpawnAlgorithm {
    private let minimumDistanceFromPlayer: Int = 3
    private let enemiesPerLevel: Int = 3 // Always spawn exactly 3 enemies
    
    func generateEnemySpawns(
        gridSize: (width: Int, height: Int),
        playerStart: Position,
        obstacles: [Position],
        decorativeElements: [GameElement],
        emptyTiles: [Position],
        level: LevelType
    ) -> [EnemySpawnData] {
        let validPositions = getValidSpawnPositions(
            gridSize: gridSize,
            playerStart: playerStart,
            obstacles: obstacles,
            decorativeElements: decorativeElements,
            emptyTiles: emptyTiles
        )
        
        // Ensure we have enough valid positions
        guard validPositions.count >= enemiesPerLevel else {
            print("Warning: Not enough valid spawn positions (\(validPositions.count)) for \(enemiesPerLevel) enemies")
            // Generate enemies for available positions
            return Array(validPositions.shuffled().prefix(min(validPositions.count, enemiesPerLevel))).map { position in
                EnemySpawnData(type: selectEnemyType(for: position, level: level), position: position)
            }
        }
        
        // Randomly select exactly 3 positions
        let selectedPositions = Array(validPositions.shuffled().prefix(enemiesPerLevel))
        
        return selectedPositions.map { position in
            EnemySpawnData(type: selectEnemyType(for: position, level: level), position: position)
        }
    }
    
    private func getValidSpawnPositions(
        gridSize: (width: Int, height: Int),
        playerStart: Position,
        obstacles: [Position],
        decorativeElements: [GameElement],
        emptyTiles: [Position]
    ) -> [Position] {
        var validPositions: [Position] = []
        
        // Check every grid cell
        for x in 0..<gridSize.width {
            for y in 0..<gridSize.height {
                let position = Position(x: x, y: y)
                
                if isValidSpawnPosition(
                    position: position,
                    playerStart: playerStart,
                    obstacles: obstacles,
                    decorativeElements: decorativeElements,
                    emptyTiles: emptyTiles
                ) {
                    validPositions.append(position)
                }
            }
        }
        
        return validPositions
    }
    
    private func isValidSpawnPosition(
        position: Position,
        playerStart: Position,
        obstacles: [Position],
        decorativeElements: [GameElement],
        emptyTiles: [Position]
    ) -> Bool {
        // Check if position conflicts with player start
        if position == playerStart {
            return false
        }
        
        // Check minimum distance from player start
        let distance = abs(position.x - playerStart.x) + abs(position.y - playerStart.y)
        if distance < minimumDistanceFromPlayer {
            return false
        }
        
        // Check if position has obstacles
        if obstacles.contains(position) {
            return false
        }
        
        // Check if position is an empty tile
        if emptyTiles.contains(position) {
            return false
        }
        
        // Check if position has decorative elements
        for element in decorativeElements {
            if element.position == position {
                return false
            }
        }
        
        return true
    }
    
    private func selectEnemyType(for position: Position, level: LevelType) -> EnemyType {
        // Basic random selection for now
        // Could be enhanced with position-based or level-based logic later
        let allTypes = EnemyType.allCases
        return allTypes.randomElement() ?? .spitter
    }
}