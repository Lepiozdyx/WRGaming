import Foundation

enum GameElementType {
    case tree(variant: Int)    // variants 1-2
    case rock(variant: Int)    // variants 1-2
    case stump                 // single variant
    case grass(variant: Int)   // variants 1-2
    
    var imageName: String {
        switch self {
        case .tree(let variant):
            return "tree\(variant)"
        case .rock(let variant):
            return "rock\(variant)"
        case .stump:
            return "stump"
        case .grass(let variant):
            return "grass\(variant)"
        }
    }
    
    var imageResource: ImageNames {
        switch self {
        case .tree(1): return .tree1
        case .tree(2): return .tree2
        case .rock(1): return .rock1
        case .rock(2): return .rock2
        case .stump: return .stump
        case .grass(1): return .grass1
        case .grass(2): return .grass2
        default: return .tree1 // Fallback
        }
    }
    
    var displayName: String {
        switch self {
        case .tree(let variant):
            return "Tree \(variant)"
        case .rock(let variant):
            return "Rock \(variant)"
        case .stump:
            return "Stump"
        case .grass(let variant):
            return "Grass \(variant)"
        }
    }
    
    var sizeScale: (width: CGFloat, height: CGFloat) {
        switch self {
        case .tree:
            return (width: 1.2, height: 1.2)
        case .rock:
            return (width: 0.9, height: 0.6)
        case .stump:
            return (width: 0.7, height: 0.7)
        case .grass:
            return (width: 0.6, height: 0.5)
        }
    }
    
    // All decorative elements are passable (player can move through them)
    var isPassable: Bool {
        return true
    }
}

struct GameElement {
    let type: GameElementType
    let position: Position
    
    var imageName: String {
        return type.imageName
    }
    
    var imageResource: ImageNames {
        return type.imageResource
    }
    
    var displayName: String {
        return type.displayName
    }
    
    var sizeScale: (width: CGFloat, height: CGFloat) {
        return type.sizeScale
    }
    
    var isPassable: Bool {
        return type.isPassable
    }
    
    init(type: GameElementType, position: Position) {
        self.type = type
        self.position = position
    }
    
    init(type: GameElementType, x: Int, y: Int) {
        self.type = type
        self.position = Position(x: x, y: y)
    }
}

// MARK: - Factory Methods

extension GameElement {
    static func tree(_ variant: Int, at position: (x: Int, y: Int)) -> GameElement {
        return GameElement(
            type: .tree(variant: variant),
            position: Position(x: position.x, y: position.y)
        )
    }
    
    static func rock(_ variant: Int, at position: (x: Int, y: Int)) -> GameElement {
        return GameElement(
            type: .rock(variant: variant),
            position: Position(x: position.x, y: position.y)
        )
    }
    
    static func stump(at position: (x: Int, y: Int)) -> GameElement {
        return GameElement(
            type: .stump,
            position: Position(x: position.x, y: position.y)
        )
    }
    
    static func grass(_ variant: Int, at position: (x: Int, y: Int)) -> GameElement {
        return GameElement(
            type: .grass(variant: variant),
            position: Position(x: position.x, y: position.y)
        )
    }
}
