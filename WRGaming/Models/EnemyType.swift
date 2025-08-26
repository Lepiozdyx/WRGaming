import Foundation

enum EnemyType: String, CaseIterable {
    case spitter
    case runner
    case bloater
    case berserker
    
    var health: Int {
        switch self {
        case .spitter: return 30
        case .runner: return 20
        case .bloater: return 80
        case .berserker: return 60
        }
    }
    
    var damage: Int {
        switch self {
        case .spitter: return 8
        case .runner: return 12
        case .bloater: return 15
        case .berserker: return 25
        }
    }
    
    var attackSpeed: TimeInterval {
        return 1.0 // 1 attack per second for all types
    }
    
    var textures: [ImageNames] {
        switch self {
        case .spitter: return [.spitter1, .spitter2]
        case .runner: return [.runner1, .runner2]
        case .bloater: return [.bloater1, .bloater2]
        case .berserker: return [.berserker1, .berserker2]
        }
    }
    
    var displayName: String {
        switch self {
        case .spitter: return "Spitter"
        case .runner: return "Runner"
        case .bloater: return "Bloater"
        case .berserker: return "Berserker"
        }
    }
}