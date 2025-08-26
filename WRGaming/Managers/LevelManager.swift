import Foundation

struct Position: Equatable, Hashable {
    let x: Int
    let y: Int
}

struct LevelConfiguration {
    let level: LevelType
    let gridWidth: Int
    let gridHeight: Int
    let playerStart: Position
    let fieldType: FieldType
    let decorativeElements: [GameElement]
    let obstacles: [Position]
    let emptyTiles: [Position]
}

enum LevelType: Int, CaseIterable {
    case level1 = 1
    case level2
    case level3
    case level4
    case level5
    case level6
}

@MainActor
final class LevelManager: ObservableObject {
    
    static let shared = LevelManager()
    
    @Published private(set) var currentLevel: LevelType = .level1
    @Published private(set) var unlockedLevels: Set<LevelType> = [.level1]
    
    private let defaults = UserDefaults.standard
    private let unlockedLevelsKey = "unlockedLevels"
    private let currentLevelKey = "currentLevel"
    
    private init() {
        loadProgress()
    }
    
    // MARK: - Level Configurations
    
    private static let levelConfigurations: [LevelType: LevelConfiguration] = [
        .level1: LevelConfiguration(
            level: .level1,
            gridWidth: 15,
            gridHeight: 10,
            playerStart: Position(x: 7, y: 1),
            fieldType: .grass,
            decorativeElements: [
                GameElement.tree(1, at: (x: 3, y: 5)),
                GameElement.rock(1, at: (x: 8, y: 7)),
                GameElement.grass(1, at: (x: 5, y: 3)),
                GameElement.tree(2, at: (x: 12, y: 4))
            ],
            obstacles: [Position(x: 1, y: 1)],
            emptyTiles: [Position(x: 0, y: 0)]
        ),
        
        .level2: LevelConfiguration(
            level: .level2,
            gridWidth: 15,
            gridHeight: 10,
            playerStart: Position(x: 7, y: 1),
            fieldType: .snow,
            decorativeElements: [
                GameElement.rock(2, at: (x: 4, y: 6)),
                GameElement.tree(1, at: (x: 9, y: 3))
            ],
            obstacles: [],
            emptyTiles: []
        ),
        
        .level3: LevelConfiguration(
            level: .level3,
            gridWidth: 15,
            gridHeight: 10,
            playerStart: Position(x: 7, y: 1),
            fieldType: .sand,
            decorativeElements: [
                GameElement.stump(at: (x: 6, y: 5)),
                GameElement.grass(2, at: (x: 10, y: 2))
            ],
            obstacles: [],
            emptyTiles: []
        ),
        
        .level4: LevelConfiguration(
            level: .level4,
            gridWidth: 15,
            gridHeight: 10,
            playerStart: Position(x: 7, y: 1),
            fieldType: .volcanic,
            decorativeElements: [
                GameElement.rock(1, at: (x: 3, y: 4)),
                GameElement.rock(2, at: (x: 11, y: 6))
            ],
            obstacles: [],
            emptyTiles: []
        ),
        
        .level5: LevelConfiguration(
            level: .level5,
            gridWidth: 15,
            gridHeight: 10,
            playerStart: Position(x: 7, y: 1),
            fieldType: .grass,
            decorativeElements: [
                GameElement.tree(1, at: (x: 2, y: 3)),
                GameElement.tree(2, at: (x: 13, y: 7)),
                GameElement.grass(1, at: (x: 7, y: 5))
            ],
            obstacles: [],
            emptyTiles: []
        ),
        
        .level6: LevelConfiguration(
            level: .level6,
            gridWidth: 15,
            gridHeight: 10,
            playerStart: Position(x: 7, y: 1),
            fieldType: .snow,
            decorativeElements: [
                GameElement.tree(2, at: (x: 4, y: 8)),
                GameElement.rock(1, at: (x: 9, y: 4)),
                GameElement.stump(at: (x: 12, y: 2))
            ],
            obstacles: [],
            emptyTiles: []
        )
    ]
    
    func configuration(for level: LevelType) -> LevelConfiguration {
        guard let config = Self.levelConfigurations[level] else {
            fatalError("Configuration not found for level \(level)")
        }
        return config
    }
    
    func unlockLevel(_ level: LevelType) {
        unlockedLevels.insert(level)
        saveProgress()
    }
    
    func moveToNextLevel() {
        guard let nextLevel = LevelType(rawValue: currentLevel.rawValue + 1) else {
            currentLevel = .level1
            return
        }
        currentLevel = nextLevel
        unlockLevel(nextLevel)
        saveProgress()
    }
    
    // MARK: - Progress Management
    
    private func saveProgress() {
        let unlockedLevelNumbers = unlockedLevels.map { $0.rawValue }
        defaults.set(unlockedLevelNumbers, forKey: unlockedLevelsKey)
        defaults.set(currentLevel.rawValue, forKey: currentLevelKey)
    }
    
    private func loadProgress() {
        if let savedLevelNumbers = defaults.array(forKey: unlockedLevelsKey) as? [Int] {
            unlockedLevels = Set(savedLevelNumbers.compactMap { LevelType(rawValue: $0) })
        }
        
        if let savedCurrentLevel = defaults.value(forKey: currentLevelKey) as? Int,
           let level = LevelType(rawValue: savedCurrentLevel) {
            currentLevel = level
        }
    }
    
    func resetProgress() {
        currentLevel = .level1
        unlockedLevels = [.level1]
        saveProgress()
    }
}

// MARK: - LevelConfiguration Extension for Wave Mapping

extension LevelConfiguration {
    /// Maps level to corresponding wave number for enemy generation
    var waveNumber: Int {
        switch level {
        case .level1: return 1  // Wave 1: 3 spitters, 2 runners, grass field
        case .level2: return 4  // Wave 4: 2 spitters, 2 runners, 1 bloater, snow field
        case .level3: return 8  // Wave 8: 2 runners, 2 bloaters, 1 berserker, sand field
        case .level4: return 13 // Wave 13: 3 bloaters, 2 berserkers, grass field
        case .level5: return 18 // Wave 18: 2 bloaters, 3 berserkers, volcanic field
        case .level6: return 20 // Wave 20: 2 bloaters, 3 berserkers, volcanic field
        }
    }
}
