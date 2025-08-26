import Foundation

enum EnemyType: String, CaseIterable {
    case spitter
    case runner
    case fatso  // Uses bloater textures
    case berserker
    
    var health: Int {
        switch self {
        case .spitter: return 20
        case .runner: return 30
        case .fatso: return 40
        case .berserker: return 50
        }
    }
    
    var damage: Int {
        switch self {
        case .spitter, .runner: return 10
        case .fatso: return 20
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
        case .fatso: return [.bloater1, .bloater2] // Note: Fatso uses bloater textures
        case .berserker: return [.berserker1, .berserker2]
        }
    }
    
    var displayName: String {
        switch self {
        case .spitter: return "Spitter"
        case .runner: return "Runner"
        case .fatso: return "Fatso"
        case .berserker: return "Berserker"
        }
    }
}