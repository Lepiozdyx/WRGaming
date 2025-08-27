import SwiftUI

struct GameTopBarView: View {
    @ObservedObject var playerStats: PlayerStats
    @ObservedObject var scoreManager = ScoreManager.shared
    
    let onPauseAction: () -> Void
    
    var body: some View {
        HStack {
            ScoreboardView(value: scoreManager.score)
            
            Spacer()
            
            // Health Bar
            HealthBarView(current: playerStats.hp, maximum: playerStats.maxHp)
            
            Spacer()
            
            // Pause Button
            Button(action: onPauseAction) {
                CircleButtonView(name: .pause)
            }
        }
    }
}

#Preview {
    GameTopBarView(
        playerStats: {
            let stats = PlayerStats()
            stats.hp = 75
            return stats
        }(),
        onPauseAction: {}
    )
}
