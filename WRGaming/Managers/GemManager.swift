import Foundation

@MainActor
final class GemManager: ObservableObject {
    
    static let shared = GemManager()
    
    @Published private(set) var totalGems: Int {
        didSet {
            UserDefaults.standard.set(totalGems, forKey: "playerGems")
            notifyGemsUpdate()
        }
    }
    
    private init() {
        self.totalGems = UserDefaults.standard.integer(forKey: "playerGems")
    }
    
    // MARK: - Gem Management
    
    func addGems(_ amount: Int) {
        guard amount > 0 else { return }
        totalGems += amount
    }
    
    func spendGems(_ amount: Int) -> Bool {
        guard amount > 0 && totalGems >= amount else { return false }
        totalGems -= amount
        return true
    }
    
    func canAfford(_ amount: Int) -> Bool {
        return totalGems >= amount
    }
    
    // MARK: - Notification System
    
    private func notifyGemsUpdate() {
        NotificationCenter.default.post(
            name: Notification.Name("GemsDidUpdate"),
            object: self
        )
    }
    
    // MARK: - Testing/Debug Methods
    
    func resetGems() {
        totalGems = 0
    }
    
    func setGems(_ amount: Int) {
        totalGems = max(0, amount)
    }
}
