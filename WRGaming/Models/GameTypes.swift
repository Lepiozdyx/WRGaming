import Foundation

// MARK: - Position

struct Position: Equatable, Hashable {
    let x: Int
    let y: Int
    
    init(x: Int, y: Int) {
        self.x = x
        self.y = y
    }
}

// MARK: - Position Extensions

extension Position {
    static let zero = Position(x: 0, y: 0)
    
    func distance(to other: Position) -> Int {
        return abs(x - other.x) + abs(y - other.y)
    }
    
    func isAdjacent(to other: Position) -> Bool {
        return distance(to: other) == 1
    }
    
    func adjacentPositions() -> [Position] {
        return [
            Position(x: x + 1, y: y),     // Right
            Position(x: x - 1, y: y),     // Left
            Position(x: x, y: y + 1),     // Up
            Position(x: x, y: y - 1)      // Down
        ]
    }
}

// MARK: - Game State Types

enum GameState {
    case playing
    case inCombat
    case waveComplete
    case gameOver
    case victory
}
