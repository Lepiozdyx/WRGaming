import Foundation

struct Achievement: Identifiable {
    let id = UUID()
    let type: AchievementType
    let title: String
    let description: String
    let targetValue: Int
    let isDecorative: Bool
    
    init(type: AchievementType, title: String, description: String, targetValue: Int, isDecorative: Bool = false) {
        self.type = type
        self.title = title
        self.description = description
        self.targetValue = targetValue
        self.isDecorative = isDecorative
    }
}

enum AchievementType: String, CaseIterable {
    case killEnemies10 = "kill_enemies_10"
    case killEnemies20 = "kill_enemies_20" 
    case killEnemies100 = "kill_enemies_100"
    case earnGems10 = "earn_gems_10"
    case earnGems100 = "earn_gems_100"
    case collectCoins10 = "collect_coins_10"
    case collectCoins100 = "collect_coins_100"
    case surviveWave1 = "survive_wave_1"
    
    var achievement: Achievement {
        switch self {
        case .killEnemies10:
            return Achievement(
                type: self,
                title: "First Blood",
                description: "Defeat 10 enemies",
                targetValue: 10
            )
        case .killEnemies20:
            return Achievement(
                type: self,
                title: "Warrior",
                description: "Defeat 20 enemies", 
                targetValue: 20
            )
        case .killEnemies100:
            return Achievement(
                type: self,
                title: "Slayer",
                description: "Defeat 100 enemies",
                targetValue: 100,
                isDecorative: true
            )
        case .earnGems10:
            return Achievement(
                type: self,
                title: "Gem Hunter",
                description: "Collect 10 gems total",
                targetValue: 10
            )
        case .earnGems100:
            return Achievement(
                type: self,
                title: "Gem Master",
                description: "Collect 100 gems total",
                targetValue: 100,
                isDecorative: true
            )
        case .collectCoins10:
            return Achievement(
                type: self,
                title: "Coin Collector",
                description: "Collect 10 coins in runs",
                targetValue: 10
            )
        case .collectCoins100:
            return Achievement(
                type: self,
                title: "Treasure Hunter",
                description: "Collect 100 coins in runs",
                targetValue: 100,
                isDecorative: true
            )
        case .surviveWave1:
            return Achievement(
                type: self,
                title: "Survivor",
                description: "Complete wave 1",
                targetValue: 1
            )
        }
    }
}
