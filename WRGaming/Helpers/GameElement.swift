import Foundation

enum GameElementType {
    case tree(Int)  // Tree with variant number (1 or 2)
    case rock(Int)  // Rock with variant number (1 or 2) 
    case grass(Int) // Grass with variant number (1 or 2)
    case stump      // Stump (single variant)
    
    var imageName: ImageNames {
        switch self {
        case .tree(1): return .tree1
        case .tree(2): return .tree2
        case .rock(1): return .rock1
        case .rock(2): return .rock2
        case .grass(1): return .grass1
        case .grass(2): return .grass2
        case .stump: return .stump
        default: return .tree1 // Fallback
        }
    }
}

struct GameElement {
    let type: GameElementType
    let position: Position
    
    var imageName: String {
        return type.imageName.rawValue
    }
    
    var sizeScale: (width: CGFloat, height: CGFloat) {
        switch type {
        case .tree(_):
            return (width: 0.8, height: 1.2)
        case .rock(_):
            return (width: 0.6, height: 0.8)
        case .grass(_):
            return (width: 0.4, height: 0.6)
        case .stump:
            return (width: 0.7, height: 0.9)
        }
    }
    
    // Factory methods for creating specific element types
    static func tree(_ variant: Int, at position: (x: Int, y: Int)) -> GameElement {
        return GameElement(
            type: .tree(variant),
            position: Position(x: position.x, y: position.y)
        )
    }
    
    static func rock(_ variant: Int, at position: (x: Int, y: Int)) -> GameElement {
        return GameElement(
            type: .rock(variant),
            position: Position(x: position.x, y: position.y)
        )
    }
    
    static func grass(_ variant: Int, at position: (x: Int, y: Int)) -> GameElement {
        return GameElement(
            type: .grass(variant),
            position: Position(x: position.x, y: position.y)
        )
    }
    
    static func stump(at position: (x: Int, y: Int)) -> GameElement {
        return GameElement(
            type: .stump,
            position: Position(x: position.x, y: position.y)
        )
    }
}
