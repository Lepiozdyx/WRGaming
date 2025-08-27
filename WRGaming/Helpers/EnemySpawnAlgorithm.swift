import Foundation

struct EnemySpawnData {
    let type: EnemyType
    let position: Position
}

class EnemySpawnAlgorithm {
    private let minimumDistanceFromPlayer: Int = 2 // Reduced from 3 for better spawning
    
    func generateEnemySpawns(
        gridSize: (width: Int, height: Int),
        playerStart: Position,
        obstacles: [Position],
        decorativeElements: [GameElement],
        emptyTiles: [Position],
        waveConfig: WaveConfiguration
    ) -> [EnemySpawnData] {
        let validPositions = getValidSpawnPositions(
            gridSize: gridSize,
            playerStart: playerStart,
            obstacles: obstacles,
            decorativeElements: decorativeElements,
            emptyTiles: emptyTiles
        )
        
        // Generate enemies based on wave configuration
        return spawnEnemiesFromConfig(waveConfig: waveConfig, validPositions: validPositions)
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
    
    private func spawnEnemiesFromConfig(waveConfig: WaveConfiguration, validPositions: [Position]) -> [EnemySpawnData] {
        var spawns: [EnemySpawnData] = []
        let availablePositions = validPositions.shuffled()
        
        // Ensure we have enough positions for all enemies
        let totalEnemies = waveConfig.totalEnemies
        guard availablePositions.count >= totalEnemies else {
            print("Warning: Not enough valid spawn positions (\(availablePositions.count)) for \(totalEnemies) enemies")
            // Spawn as many as possible
            for (index, position) in availablePositions.enumerated() {
                if index < waveConfig.enemyComposition.count {
                    let enemyTypeCount = waveConfig.enemyComposition[index % waveConfig.enemyComposition.count]
                    spawns.append(EnemySpawnData(type: enemyTypeCount.type, position: position))
                }
            }
            return spawns
        }
        
        // Spawn enemies according to wave configuration
        var positionIndex = 0
        for enemyTypeCount in waveConfig.enemyComposition {
            for _ in 0..<enemyTypeCount.count {
                guard positionIndex < availablePositions.count else { break }
                let position = availablePositions[positionIndex]
                spawns.append(EnemySpawnData(type: enemyTypeCount.type, position: position))
                positionIndex += 1
            }
        }
        
        return spawns
    }
}
