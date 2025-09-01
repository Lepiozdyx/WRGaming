import SwiftUI

struct LadderView: View {
    @StateObject private var scoreManager = ScoreManager.shared
    @StateObject private var gemManager = GemManager.shared
    @StateObject private var statisticsManager = StatisticsManager.shared
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            BackgroundView(imageName: .bgMenu)
            
            Color.black.opacity(0.5).ignoresSafeArea()
            
            ZStack {
                Image(.backFrame)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 300)
                    .overlay(alignment: .topTrailing) {
                        CloseButtonView { dismiss() }
                    }
                
                VStack(spacing: 25) {
                    Text("Records")
                        .silkscreenFont(30, font: .bold)
                    
                    VStack(alignment: .leading, spacing: 10) {
                        // Best run score (coins)
                        StatisticRowView(
                            title: "Best Run",
                            value: scoreManager.highScore,
                            icon: .coin
                        )
                        
                        // Total gems collected
                        StatisticRowView(
                            title: "Total Gems",
                            value: gemManager.totalGems,
                            icon: .gems
                        )
                        
                        // Enemies killed
                        StatisticRowView(
                            title: "Enemies Killed",
                            value: statisticsManager.totalEnemiesKilled,
                            icon: .spitter1
                        )
                        
                        // Max wave reached
                        StatisticRowView(
                            title: "Max Wave",
                            value: statisticsManager.maxWaveReached,
                            icon: .berserker2
                        )
                    }
                }
            }
        }
        .navigationBarBackButtonHidden(true)
    }
}

// MARK: - StatisticRowView

private struct StatisticRowView: View {
    let title: String
    let value: Int
    let icon: ImageResource
    
    var body: some View {
        HStack(spacing: 4) {
            // Icon
            Image(icon)
                .resizable()
                .scaledToFit()
                .frame(height: 30)
            
            // Title
            Text(title)
                .silkscreenFont(18)
            
            Text("\(value)")
                .silkscreenFont(18, color: .yellow, font: .bold)
        }
    }
}

#Preview {
    NavigationStack {
        LadderView()
    }
}
