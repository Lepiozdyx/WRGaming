import Foundation

@MainActor
final class ScoreManager: ObservableObject {
    
    static let shared = ScoreManager()
    
    @Published private(set) var highScore: Int {
        didSet {
            UserDefaults.standard.set(highScore, forKey: "playerHighScore")
        }
    }
    
    private init() {
        self.highScore = UserDefaults.standard.integer(forKey: "playerHighScore")
    }
    
    // MARK: - High Score Management
    
    func updateHighScore(_ newScore: Int) {
        if newScore > highScore {
            highScore = newScore
        }
    }
    
    func resetHighScore() {
        highScore = 0
    }
    
    // MARK: - Utility Methods
    
    func isNewHighScore(_ score: Int) -> Bool {
        return score > highScore
    }
}
