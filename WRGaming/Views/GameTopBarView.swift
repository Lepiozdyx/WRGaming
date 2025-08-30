import SwiftUI

struct GameTopBarView: View {
    @Environment(\.dismiss) var dismiss
    let player: Player // Direct Player struct instead of PlayerStats class
    let currentCoins: Int // Current run coins (reset after death)
    
    let cleanupAction: () -> Void
    
    var body: some View {
        HStack {
            ScoreboardView(value: currentCoins)
            
            Spacer()
            
            // Health Bar - using Player struct properties
            HealthBarView(current: player.currentHealth, maximum: player.maxHealth)
            
            Spacer()
            
            // Close Button
            CloseButtonView {
                cleanupAction()
                dismiss()
            }
        }
    }
}

#Preview {
    GameTopBarView(
        player: Player(maxHealth: 100), // Create Player with partial health for preview
        currentCoins: 25,
        cleanupAction: {}
    )
}
