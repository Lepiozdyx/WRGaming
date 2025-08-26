import Foundation

enum ResourceType: String, CaseIterable {
    case coin
    case gem
    
    var displayName: String {
        switch self {
        case .coin: return "Coin"
        case .gem: return "Gem"
        }
    }
    
    var imageName: String {
        switch self {
        case .coin: return "coin"
        case .gem: return "gem1" // Using gem1 as default
        }
    }
}

struct ResourceDrop: Identifiable {
    let id = UUID()
    let type: ResourceType
    let position: Position
    let value: Int
    
    init(type: ResourceType, at position: Position) {
        self.type = type
        self.position = position
        
        // Set value based on type
        switch type {
        case .coin:
            self.value = Int.random(in: 5...15)
        case .gem:
            self.value = Int.random(in: 1...3)
        }
    }
}

protocol ResourceManagerDelegate: AnyObject {
    func resourceDropsSpawned(_ drops: [ResourceDrop])
    func resourceCollected(_ resource: ResourceDrop)
}

class ResourceManager: ObservableObject {
    weak var delegate: ResourceManagerDelegate?
    
    @Published private(set) var activeDrops: [ResourceDrop] = []
    @Published private(set) var totalCoins: Int = 0
    @Published private(set) var totalGems: Int = 0
    
    // MARK: - Drop Generation
    
    func generateDrops(for defeatedEnemy: Enemy, 
                      gridSize: (width: Int, height: Int),
                      occupiedPositions: Set<Position>) -> [ResourceDrop] {
        let enemyPosition = defeatedEnemy.position
        let dropPositions = calculateDropPositions(around: enemyPosition, 
                                                   gridSize: gridSize,
                                                   occupiedPositions: occupiedPositions)
        
        var drops: [ResourceDrop] = []
        
        // Generate coins (guaranteed)
        let coinCount = Int.random(in: 2...4)
        for i in 0..<min(coinCount, dropPositions.count) {
            let coinDrop = ResourceDrop(type: .coin, at: dropPositions[i])
            drops.append(coinDrop)
        }
        
        // Generate gems (chance based)
        if dropPositions.count > coinCount && Bool.random() {
            let gemCount = Int.random(in: 1...2)
            let startIndex = coinCount
            for i in startIndex..<min(startIndex + gemCount, dropPositions.count) {
                let gemDrop = ResourceDrop(type: .gem, at: dropPositions[i])
                drops.append(gemDrop)
            }
        }
        
        // Add to active drops
        activeDrops.append(contentsOf: drops)
        
        // Notify delegate
        delegate?.resourceDropsSpawned(drops)
        
        return drops
    }
    
    private func calculateDropPositions(around centerPosition: Position, 
                                       gridSize: (width: Int, height: Int),
                                       occupiedPositions: Set<Position>) -> [Position] {
        var availablePositions: [Position] = []
        
        // Start with the enemy's position
        if !occupiedPositions.contains(centerPosition) {
            availablePositions.append(centerPosition)
        }
        
        // Add adjacent positions
        let adjacentOffsets = [
            (0, 1),   // Up
            (0, -1),  // Down
            (1, 0),   // Right
            (-1, 0),  // Left
            (1, 1),   // Up-Right
            (-1, 1),  // Up-Left
            (1, -1),  // Down-Right
            (-1, -1)  // Down-Left
        ]
        
        for offset in adjacentOffsets {
            let newPosition = Position(x: centerPosition.x + offset.0, y: centerPosition.y + offset.1)
            
            // Check bounds
            guard newPosition.x >= 0 && newPosition.x < gridSize.width &&
                  newPosition.y >= 0 && newPosition.y < gridSize.height else {
                continue
            }
            
            // Check if position is occupied
            if !occupiedPositions.contains(newPosition) {
                availablePositions.append(newPosition)
            }
        }
        
        // Shuffle and return up to 5 positions
        return Array(availablePositions.shuffled().prefix(5))
    }
    
    // MARK: - Collection
    
    func collectResource(at position: Position) -> ResourceDrop? {
        guard let index = activeDrops.firstIndex(where: { $0.position == position }) else {
            return nil
        }
        
        let collectedDrop = activeDrops.remove(at: index)
        
        // Update totals
        switch collectedDrop.type {
        case .coin:
            totalCoins += collectedDrop.value
        case .gem:
            totalGems += collectedDrop.value
        }
        
        // Notify delegate
        delegate?.resourceCollected(collectedDrop)
        
        return collectedDrop
    }
    
    func hasResourceAt(position: Position) -> Bool {
        return activeDrops.contains { $0.position == position }
    }
    
    func getResourceAt(position: Position) -> ResourceDrop? {
        return activeDrops.first { $0.position == position }
    }
    
    // MARK: - Cleanup
    
    func clearAllDrops() {
        activeDrops.removeAll()
    }
    
    func clearDropsInArea(positions: [Position]) {
        activeDrops.removeAll { drop in
            positions.contains(drop.position)
        }
    }
    
    // MARK: - Reset
    
    func resetResources() {
        activeDrops.removeAll()
        totalCoins = 0
        totalGems = 0
    }
    
    func resetResourcesKeepTotals() {
        activeDrops.removeAll()
    }
    
    // MARK: - Statistics
    
    func getTotalResourceValue() -> Int {
        return totalCoins + (totalGems * 5) // Gems worth 5x coins
    }
    
    func getActiveDropCount() -> Int {
        return activeDrops.count
    }
    
    func getActiveDropsByType() -> [ResourceType: Int] {
        var counts: [ResourceType: Int] = [:]
        for drop in activeDrops {
            counts[drop.type, default: 0] += 1
        }
        return counts
    }
}