import SwiftUI

struct GameTopBarView: View {
    let player: Player // Direct Player struct instead of PlayerStats class
    let currentCoins: Int // Current run coins (reset after death)
    
    let onPauseAction: () -> Void
    
    var body: some View {
        HStack {
            ScoreboardView(value: currentCoins)
            
            Spacer()
            
            // Health Bar - using Player struct properties
            HealthBarView(current: player.currentHealth, maximum: player.maxHealth)
            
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
        player: Player(maxHealth: 100), // Create Player with partial health for preview
        currentCoins: 25,
        onPauseAction: {}
    )
}
