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
    
    init(type: ResourceType, at position: Position, value: Int) {
        self.type = type
        self.position = position
        self.value = value
    }
}

protocol ResourceManagerDelegate: AnyObject {
    func resourceDropsSpawned(_ drops: [ResourceDrop])
    func resourceCollected(_ resource: ResourceDrop)
}

class ResourceManager: ObservableObject {
    weak var delegate: ResourceManagerDelegate?
    
    @Published private(set) var activeDrops: [ResourceDrop] = []
    
    // Session totals - only for current game run, reset on game restart
    @Published private(set) var sessionCoins: Int = 0
    
    // MARK: - Drop Generation
    
    func generateDrops(for defeatedEnemy: Enemy,
                      gridSize: (width: Int, height: Int),
                      occupiedPositions: Set<Position>) -> [ResourceDrop] {
        let enemyPosition = defeatedEnemy.position
        let dropPositions = calculateDropPositions(around: enemyPosition,
                                                   gridSize: gridSize,
                                                   occupiedPositions: occupiedPositions)
        
        var drops: [ResourceDrop] = []
        
        // Get exact drop amounts from enemy type according to Terms.txt
        let coinAmount = defeatedEnemy.type.coinDrop
        let gemAmount = defeatedEnemy.type.gemDrop
        
        // Generate individual drops if we have enough positions
        if dropPositions.count >= (coinAmount + gemAmount) {
            // Generate coins (exact amount from enemy type)
            for i in 0..<coinAmount {
                let coinDrop = ResourceDrop(type: .coin, at: dropPositions[i], value: 1)
                drops.append(coinDrop)
            }
            
            // Generate gems (exact amount from enemy type)
            let startIndex = coinAmount
            for i in startIndex..<(startIndex + gemAmount) {
                let gemDrop = ResourceDrop(type: .gem, at: dropPositions[i], value: 1)
                drops.append(gemDrop)
            }
        } else {
            // If not enough positions, create consolidated drops
            if dropPositions.count >= 2 {
                // Create one coin drop with total coin value
                let coinDrop = ResourceDrop(type: .coin, at: dropPositions[0], value: coinAmount)
                drops.append(coinDrop)
                
                // Create one gem drop with total gem value
                let gemDrop = ResourceDrop(type: .gem, at: dropPositions[1], value: gemAmount)
                drops.append(gemDrop)
            } else if dropPositions.count == 1 {
                // Create combined drop at enemy position - prioritize gems
                let gemDrop = ResourceDrop(type: .gem, at: dropPositions[0], value: gemAmount)
                drops.append(gemDrop)
                // Create coin drop at same position but offset visually
                let coinDrop = ResourceDrop(type: .coin, at: dropPositions[0], value: coinAmount)
                drops.append(coinDrop)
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
        
        // Shuffle and return positions
        return availablePositions.shuffled()
    }
    
    // MARK: - Collection
    
    func collectResource(at position: Position) -> ResourceDrop? {
        guard let index = activeDrops.firstIndex(where: { $0.position == position }) else {
            return nil
        }
        
        let collectedDrop = activeDrops.remove(at: index)
        
        // Handle different resource types
        switch collectedDrop.type {
        case .coin:
            sessionCoins += collectedDrop.value
        case .gem:
            // Gems are saved immediately to persistent storage (permanent currency)
            Task { @MainActor in
                GemManager.shared.addGems(collectedDrop.value)
            }
            // Don't accumulate gems in session totals - they're permanent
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
    
    // MARK: - Session Totals (for current game run only)
    
    var totalCoins: Int {
        return sessionCoins
    }
    
    var totalGems: Int {
        return 0 // Gems are saved immediately to persistent storage, not accumulated locally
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
        sessionCoins = 0
        // sessionGems not reset as gems are permanent currency
    }
    
    func resetResourcesKeepTotals() {
        activeDrops.removeAll()
    }
    
    // MARK: - Statistics
    
    func getTotalResourceValue() -> Int {
        return sessionCoins // Gems are not included as they're permanent currency stored elsewhere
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
