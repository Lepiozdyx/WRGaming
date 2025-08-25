import SwiftUI

struct GameTopBarView: View {
    @ObservedObject var playerStats: PlayerStats
    @ObservedObject var scoreManager = ScoreManager.shared
    
    let onPauseAction: () -> Void
    
    var body: some View {
        HStack {
            // Coin Counter
            HStack(spacing: 8) {
                Image(ImageNames.coin.rawValue)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 24, height: 24)
                
                Text("\(scoreManager.score)")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 15)
                    .fill(Color.black.opacity(0.6))
            )
            
            Spacer()
            
            // Health Bar
            HealthBarView(current: playerStats.hp, maximum: playerStats.maxHp)
                .frame(width: 120, height: 20)
            
            Spacer()
            
            // Pause Button
            Button(action: onPauseAction) {
                Image(ImageNames.pause.rawValue)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 28, height: 28)
            }
            .padding(8)
            .background(
                Circle()
                    .fill(Color.black.opacity(0.6))
            )
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(
            Rectangle()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.black.opacity(0.7),
                            Color.black.opacity(0.3)
                        ]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
        )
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
