import SwiftUI

struct GameTopBarView: View {
    @ObservedObject var playerStats: PlayerStats
    let currentCoins: Int // Current run coins (reset after death)
    
    let onPauseAction: () -> Void
    
    var body: some View {
        HStack {
            ScoreboardView(value: currentCoins)
            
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
        currentCoins: 25,
        onPauseAction: {}
    )
}
