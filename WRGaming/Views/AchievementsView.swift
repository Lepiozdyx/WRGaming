import SwiftUI

struct AchievementsView: View {
    @StateObject private var achievementsManager = AchievementsManager.shared
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            BackgroundView(imageName: .bgMenu)
            
            Color.black.opacity(0.4).ignoresSafeArea()
            
            VStack {
                HStack(alignment: .top) {
                    Spacer()
                    
                    // Title and progress
                    VStack(spacing: 4) {
                        Text("Achievements")
                            .silkscreenFont(30, font: .bold)
                        
                        // Overall progress
                        Text("\(achievementsManager.getCompletedCount())/\(achievementsManager.getTotalCount()) Completed")
                            .silkscreenFont(16, color: .yellow)
                    }
                    
                    Spacer()
                    
                    CloseButtonView { dismiss() }
                }
                Spacer()
            }
            .padding()
            
            
            // Achievements horizontal scroll
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 20) {
                    ForEach(achievementsManager.getAllAchievements()) { achievement in
                        AchievementCardView(
                            achievement: achievement,
                            currentProgress: achievementsManager.getCurrentProgress(for: achievement),
                            isCompleted: achievementsManager.isAchievementCompleted(achievement)
                        )
                    }
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .onAppear {
            Task {
                await MainActor.run {
                    achievementsManager.addCoinsFromRun(0)
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        AchievementsView()
    }
}
