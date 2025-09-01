import Foundation

@MainActor
final class StatisticsManager: ObservableObject {
    
    static let shared = StatisticsManager()
    
    @Published private(set) var totalEnemiesKilled: Int {
        didSet {
            UserDefaults.standard.set(totalEnemiesKilled, forKey: "totalEnemiesKilled")
            notifyStatisticsUpdate()
        }
    }
    
    @Published private(set) var maxWaveReached: Int {
        didSet {
            UserDefaults.standard.set(maxWaveReached, forKey: "maxWaveReached")
            notifyStatisticsUpdate()
        }
    }
    
    private init() {
        self.totalEnemiesKilled = UserDefaults.standard.integer(forKey: "totalEnemiesKilled")
        self.maxWaveReached = UserDefaults.standard.integer(forKey: "maxWaveReached")
    }
    
    // MARK: - Enemy Statistics
    
    func addEnemyKill() {
        totalEnemiesKilled += 1
    }
    
    func addEnemyKills(_ count: Int) {
        totalEnemiesKilled += count
    }
    
    // MARK: - Wave Statistics
    
    func updateMaxWave(_ wave: Int) {
        if wave > maxWaveReached {
            maxWaveReached = wave
        }
    }
    
    // MARK: - Notification System
    
    private func notifyStatisticsUpdate() {
        NotificationCenter.default.post(
            name: Notification.Name("StatisticsDidUpdate"),
            object: self
        )
    }
    
    // MARK: - Reset Methods
    
    func resetAllStatistics() {
        totalEnemiesKilled = 0
        maxWaveReached = 0
    }
    
    func resetEnemyStatistics() {
        totalEnemiesKilled = 0
    }
    
    func resetWaveStatistics() {
        maxWaveReached = 0
    }
}
