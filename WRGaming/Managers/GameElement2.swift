import Foundation

enum ElementType {
    case tree(variant: Int) // 1 or 2
    case rock(variant: Int) // 1, 2, or stump (3)
    case grass(variant: Int) // 1 or 2
    
    var imageName: String {
        switch self {
        case .tree(let variant): 
            return "tree\(variant)"
        case .rock(let variant): 
            return variant == 3 ? "stump" : "rock\(variant)"
        case .grass(let variant): 
            return "grass\(variant)"
        }
    }
    
    var isPassable: Bool {
        // All decorative elements are passable (player can move through them)
        return true
    }
    
    var displayName: String {
        switch self {
        case .tree(let variant): 
            return "Tree \(variant)"
        case .rock(let variant): 
            return variant == 3 ? "Stump" : "Rock \(variant)"
        case .grass(let variant): 
            return "Grass \(variant)"
        }
    }
    
    // Helper method to get appropriate size scaling
    var sizeScale: (width: CGFloat, height: CGFloat) {
        switch self {
        case .tree:
            return (0.4, 0.8) // Trees are taller
        case .rock:
            return (0.3, 0.4) // Rocks are smaller
        case .grass:
            return (0.2, 0.2) // Grass is smallest
        }
    }
}

struct GameElement2 {
    let type: ElementType
    let position: (x: Int, y: Int)
    
    init(type: ElementType, x: Int, y: Int) {
        self.type = type
        self.position = (x: x, y: y)
    }
    
    init(type: ElementType, position: (x: Int, y: Int)) {
        self.type = type
        self.position = position
    }
}

// MARK: - Convenience Extensions

extension GameElement2 {
    var imageName: String {
        type.imageName
    }
    
    var isPassable: Bool {
        type.isPassable
    }
    
    var displayName: String {
        type.displayName
    }
    
    var sizeScale: (width: CGFloat, height: CGFloat) {
        type.sizeScale
    }
}

// MARK: - Factory Methods

extension GameElement2 {
    static func tree(_ variant: Int, at position: (x: Int, y: Int)) -> GameElement2 {
        GameElement2(type: .tree(variant: variant), position: position)
    }
    
    static func rock(_ variant: Int, at position: (x: Int, y: Int)) -> GameElement2 {
        GameElement2(type: .rock(variant: variant), position: position)
    }
    
    static func stump(at position: (x: Int, y: Int)) -> GameElement2 {
        GameElement2(type: .rock(variant: 3), position: position)
    }
    
    static func grass(_ variant: Int, at position: (x: Int, y: Int)) -> GameElement2 {
        GameElement2(type: .grass(variant: variant), position: position)
    }
}
