import Foundation

struct EnemySpawnData {
    let type: EnemyType
    let position: Position
}

class EnemySpawnAlgorithm {
    private let minimumDistanceFromPlayer: Int = 2
    private let minimumDistanceBetweenEnemies: Int = 2
    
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
        
        // Note: Decorative elements are passable, so enemies can spawn on them
        // This is according to game design - decorative elements don't block movement or spawning
        
        return true
    }
    
    private func spawnEnemiesFromConfig(waveConfig: WaveConfiguration, validPositions: [Position]) -> [EnemySpawnData] {
        var spawns: [EnemySpawnData] = []
        var usedPositions: Set<Position> = []
        let availablePositions = validPositions.shuffled()
        
        // Ensure we have enough positions for all enemies
        let totalEnemies = waveConfig.totalEnemies
        guard availablePositions.count >= totalEnemies else {
            print("Warning: Not enough valid spawn positions (\(availablePositions.count)) for \(totalEnemies) enemies")
            
            // Spawn as many as possible without distance restrictions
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
        
        // Spawn enemies according to wave configuration with distance restrictions
        for enemyTypeCount in waveConfig.enemyComposition {
            for _ in 0..<enemyTypeCount.count {
                guard let position = findValidPositionWithDistanceCheck(
                    availablePositions: availablePositions,
                    usedPositions: usedPositions
                ) else {
                    print("Warning: Could not find valid position for enemy spawn")
                    continue
                }
                
                spawns.append(EnemySpawnData(type: enemyTypeCount.type, position: position))
                usedPositions.insert(position)
            }
        }
        
        return spawns
    }
    
    private func findValidPositionWithDistanceCheck(
        availablePositions: [Position],
        usedPositions: Set<Position>
    ) -> Position? {
        // First try to find a position with minimum distance from other enemies
        for position in availablePositions {
            if usedPositions.isEmpty {
                return position
            }
            
            let hasValidDistance = usedPositions.allSatisfy { usedPosition in
                let distance = abs(position.x - usedPosition.x) + abs(position.y - usedPosition.y)
                return distance >= minimumDistanceBetweenEnemies
            }
            
            if hasValidDistance {
                return position
            }
        }
        
        // If no position satisfies distance requirements, use any available position
        return availablePositions.first { !usedPositions.contains($0) }
    }
}
