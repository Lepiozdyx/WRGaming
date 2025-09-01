import SwiftUI

enum FieldType: String, CaseIterable {
    case grass = "grassField"
    case snow = "snowField"
    case sand = "sandField"
    case volcanic = "volcanicField"
    
    var color: Color {
        Color(self.rawValue)
    }
    
    var displayName: String {
        switch self {
        case .grass: return "Grass Field"
        case .snow: return "Snow Field"
        case .sand: return "Sand Field"
        case .volcanic: return "Volcanic Field"
        }
    }
}

struct StaticMapConfiguration {
    let gridSize: (width: Int, height: Int) = (15, 10)
    let playerStartPosition: Position = Position(x: 13, y: 0) // Bottom-right corner
    
    // Single static decorative elements layout for all waves
    let decorativeElements: [GameElement] = [
        .tree(1, at: (x: 0, y: 8)),
        .tree(2, at: (x: 1, y: 4)),
        .tree(1, at: (x: 2, y: 1)),
        .tree(1, at: (x: 6, y: 4)),
        .tree(2, at: (x: 5, y: 8)),
        .tree(2, at: (x: 10, y: 0)),
        .tree(2, at: (x: 12, y: 7)),
        
        .rock(1, at: (x: 8, y: 6)),
        .rock(2, at: (x: 3, y: 5)),
        .rock(2, at: (x: 11, y: 2)),
        
        .stump(at: (x: 7, y: 5)),
        .stump(at: (x: 1, y: 8)),
        .stump(at: (x: 14, y: 5)),
        
        .grass(2, at: (x: 4, y: 1)),
        .grass(1, at: (x: 0, y: 0)),
        .grass(1, at: (x: 7, y: 0)),
        .grass(2, at: (x: 9, y: 7)),
        .grass(2, at: (x: 13, y: 8)),
        .grass(1, at: (x: 11, y: 7)),
        .grass(1, at: (x: 10, y: 3)),
        .grass(1, at: (x: 9, y: 0)),
        .grass(2, at: (x: 6, y: 9))
    ]
    
    // No obstacles - all decorative elements are passable
    let obstacles: [Position] = []
    
    // No empty tiles - full grid is available
    let emptyTiles: [Position] = []
    
    // Get field type based on current wave (background color changes)
    func getFieldType(for wave: Int) -> FieldType {
        switch wave {
        case 1...3:
            return .grass
        case 4...7:
            return .snow
        case 8...12:
            return .sand
        case 13...17:
            return .grass
        case 18...20:
            return .volcanic
        default:
            return .grass
        }
    }
    
    // Check if position has decorative element
    func hasDecorativeElement(at position: Position) -> Bool {
        return decorativeElements.contains { $0.position == position }
    }
    
    // Get decorative element at position
    func getDecorativeElement(at position: Position) -> GameElement? {
        return decorativeElements.first { $0.position == position }
    }
    
    // Get all occupied positions (for enemy spawn algorithm)
    func getOccupiedPositions() -> [Position] {
        return decorativeElements.map { $0.position }
    }
}

// MARK: - Global Static Map Instance

extension StaticMapConfiguration {
    static let shared = StaticMapConfiguration()
}
