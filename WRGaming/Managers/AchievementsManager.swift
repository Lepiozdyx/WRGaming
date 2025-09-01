import Foundation

@MainActor
final class AchievementsManager: ObservableObject {
    
    static let shared = AchievementsManager()
    
    @Published private(set) var completedAchievements: Set<String> = []
    @Published private(set) var totalCoinsCollected: Int = 0
    
    private let allAchievements: [Achievement] = AchievementType.allCases.map { $0.achievement }
    
    private init() {
        loadCompletedAchievements()
        loadTotalCoinsCollected()
        startObserving()
    }
    
    // MARK: - Achievement Status
    
    func isAchievementCompleted(_ achievement: Achievement) -> Bool {
        return completedAchievements.contains(achievement.type.rawValue)
    }
    
    func isAchievementCompleted(_ type: AchievementType) -> Bool {
        return completedAchievements.contains(type.rawValue)
    }
    
    func getAllAchievements() -> [Achievement] {
        return allAchievements
    }
    
    func getCompletedCount() -> Int {
        return completedAchievements.count
    }
    
    func getTotalCount() -> Int {
        return allAchievements.count
    }
    
    // MARK: - Progress Tracking
    
    func getCurrentProgress(for achievement: Achievement) -> Int {
        switch achievement.type {
        case .killEnemies10, .killEnemies20, .killEnemies100:
            return StatisticsManager.shared.totalEnemiesKilled
        case .earnGems10, .earnGems100:
            return GemManager.shared.totalGems
        case .collectCoins10, .collectCoins100:
            return totalCoinsCollected
        case .surviveWave1:
            return StatisticsManager.shared.maxWaveReached
        }
    }
    
    func getProgressPercentage(for achievement: Achievement) -> Float {
        let currentProgress = getCurrentProgress(for: achievement)
        return min(1.0, Float(currentProgress) / Float(achievement.targetValue))
    }
    
    // MARK: - Coins Tracking
    
    func addCoinsFromRun(_ coins: Int) {
        totalCoinsCollected += coins
        saveTotalCoinsCollected()
        checkAchievements()
    }
    
    // MARK: - Achievement Checking
    
    private func checkAchievements() {
        var newlyCompleted: [Achievement] = []
        
        for achievement in allAchievements {
            guard !achievement.isDecorative && !isAchievementCompleted(achievement) else { continue }
            
            let currentProgress = getCurrentProgress(for: achievement)
            
            if currentProgress >= achievement.targetValue {
                completedAchievements.insert(achievement.type.rawValue)
                newlyCompleted.append(achievement)
            }
        }
        
        if !newlyCompleted.isEmpty {
            saveCompletedAchievements()
            
            // Could add notification or sound effect here
            for achievement in newlyCompleted {
                print("Achievement unlocked: \(achievement.title)")
            }
        }
    }
    
    // MARK: - Observers
    
    private func startObserving() {
        // Check achievements when statistics change
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(statisticsDidUpdate),
            name: Notification.Name("StatisticsDidUpdate"),
            object: nil
        )
        
        // Check achievements when gems change
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(gemsDidUpdate),
            name: Notification.Name("GemsDidUpdate"),
            object: nil
        )
    }
    
    @objc private func statisticsDidUpdate() {
        checkAchievements()
    }
    
    @objc private func gemsDidUpdate() {
        checkAchievements()
    }
    
    // MARK: - Persistence
    
    private func loadCompletedAchievements() {
        if let data = UserDefaults.standard.data(forKey: "completedAchievements"),
           let decoded = try? JSONDecoder().decode(Set<String>.self, from: data) {
            completedAchievements = decoded
        }
    }
    
    private func saveCompletedAchievements() {
        if let encoded = try? JSONEncoder().encode(completedAchievements) {
            UserDefaults.standard.set(encoded, forKey: "completedAchievements")
        }
    }
    
    private func loadTotalCoinsCollected() {
        totalCoinsCollected = UserDefaults.standard.integer(forKey: "totalCoinsCollected")
    }
    
    private func saveTotalCoinsCollected() {
        UserDefaults.standard.set(totalCoinsCollected, forKey: "totalCoinsCollected")
    }
    
    // MARK: - Testing/Debug Methods
    
    func resetAllAchievements() {
        completedAchievements.removeAll()
        totalCoinsCollected = 0
        saveCompletedAchievements()
        saveTotalCoinsCollected()
    }
    
    func completeAchievement(_ type: AchievementType) {
        completedAchievements.insert(type.rawValue)
        saveCompletedAchievements()
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}
