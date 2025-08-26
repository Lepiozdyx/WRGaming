import Foundation

struct EnemyTypeCount {
    let type: EnemyType
    let count: Int
}

struct WaveConfiguration {
    let waveNumber: Int
    let enemyComposition: [EnemyTypeCount]
    let backgroundType: FieldType
    let spawnDelay: TimeInterval
    let totalEnemies: Int
    
    init(waveNumber: Int, enemyComposition: [EnemyTypeCount], backgroundType: FieldType, spawnDelay: TimeInterval = 2.0) {
        self.waveNumber = waveNumber
        self.enemyComposition = enemyComposition
        self.backgroundType = backgroundType
        self.spawnDelay = spawnDelay
        self.totalEnemies = enemyComposition.reduce(0) { $0 + $1.count }
    }
    
    func isValidWave(_ wave: Int) -> Bool {
        return wave >= 1 && wave <= 20
    }
    
    static func configuration(for wave: Int) -> WaveConfiguration {
        switch wave {
        // Waves 1-3: 3x spitter, 2x runner, grassField
        case 1...3:
            return WaveConfiguration(
                waveNumber: wave,
                enemyComposition: [
                    EnemyTypeCount(type: .spitter, count: 3),
                    EnemyTypeCount(type: .runner, count: 2)
                ],
                backgroundType: .grass
            )
            
        // Waves 4-7: 2x spitter, 2x runner, 1x bloater, snowField
        case 4...7:
            return WaveConfiguration(
                waveNumber: wave,
                enemyComposition: [
                    EnemyTypeCount(type: .spitter, count: 2),
                    EnemyTypeCount(type: .runner, count: 2),
                    EnemyTypeCount(type: .bloater, count: 1)
                ],
                backgroundType: .snow
            )
            
        // Waves 8-12: 2x runner, 2x bloater, 1x berserker, sandField
        case 8...12:
            return WaveConfiguration(
                waveNumber: wave,
                enemyComposition: [
                    EnemyTypeCount(type: .runner, count: 2),
                    EnemyTypeCount(type: .bloater, count: 2),
                    EnemyTypeCount(type: .berserker, count: 1)
                ],
                backgroundType: .sand
            )
            
        // Waves 13-17: 3x bloater, 2x berserker, grassField
        case 13...17:
            return WaveConfiguration(
                waveNumber: wave,
                enemyComposition: [
                    EnemyTypeCount(type: .bloater, count: 3),
                    EnemyTypeCount(type: .berserker, count: 2)
                ],
                backgroundType: .grass
            )
            
        // Waves 18-20: 2x bloater, 3x berserker, volcanicField
        case 18...20:
            return WaveConfiguration(
                waveNumber: wave,
                enemyComposition: [
                    EnemyTypeCount(type: .bloater, count: 2),
                    EnemyTypeCount(type: .berserker, count: 3)
                ],
                backgroundType: .volcanic
            )
            
        default:
            // Default to wave 1 configuration for invalid waves
            return WaveConfiguration(
                waveNumber: 1,
                enemyComposition: [
                    EnemyTypeCount(type: .spitter, count: 3),
                    EnemyTypeCount(type: .runner, count: 2)
                ],
                backgroundType: .grass
            )
        }
    }
}