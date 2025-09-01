import SwiftUI

struct AchievementCardView: View {
    let achievement: Achievement
    let currentProgress: Int
    let isCompleted: Bool
    
    private var progressPercentage: Float {
        return min(1.0, Float(currentProgress) / Float(achievement.targetValue))
    }
    
    private var progressText: String {
        if isCompleted {
            return "Completed!"
        } else if achievement.isDecorative {
            return "in progress..."
        } else {
            return "\(currentProgress)/\(achievement.targetValue)"
        }
    }
    
    private var progressColor: Color {
        if isCompleted {
            return .cyan
        } else if achievement.isDecorative {
            return .gray.opacity(0.6)
        } else {
            return .yellow
        }
    }
    
    private let cardWidth: CGFloat = 180
    private let cardHeight: CGFloat = 200
    
    var body: some View {
        ZStack {
            Image(.backFrame)
                .resizable()
                .frame(width: cardWidth, height: cardHeight)
                .overlay(alignment: .bottomTrailing) {
                    // Achievement completion indicator
                    if isCompleted {
                        ZStack {
                            Image(.circleButton)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 40)
                            
                            Image(systemName: "checkmark")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.green)
                        }
                    } else if achievement.isDecorative {
                        ZStack {
                            Image(.circleButton)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 40)
                            
                            Image(systemName: "lock.fill")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.yellow)
                        }
                    }
                }
                .overlay {
                    VStack {
                        // Achievement title
                        Text(achievement.title)
                            .silkscreenFont(14, font: .bold)
                        
                        // Achievement description
                        Text(achievement.description)
                            .silkscreenFont(10, color: .white.opacity(0.8))
                        
                        Spacer()
                        
                        // Progress information
                        VStack(spacing: 4) {
                            // Progress text
                            Text(progressText)
                                .silkscreenFont(14, color: progressColor)
                            
                            // Progress bar (if not decorative)
                            if !achievement.isDecorative {
                                AchievementProgressView(
                                    currentProgress: currentProgress,
                                    targetValue: achievement.targetValue,
                                    isCompleted: isCompleted
                                )
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 40)
                }
        }
    }
}

// MARK: - AchievementProgressView

private struct AchievementProgressView: View {
    let currentProgress: Int
    let targetValue: Int
    let isCompleted: Bool
    
    private var progressPercentage: Double {
        guard targetValue > 0 else { return 0 }
        return min(1.0, Double(currentProgress) / Double(targetValue))
    }
    
    private var fillColor: Color {
        if isCompleted {
            return .cyan
        } else {
            switch progressPercentage {
            case 0.0:
                return .gray.opacity(0.3)
            case 0.1..<0.5:
                return .orange
            case 0.5..<0.8:
                return .yellow
            case 0.8..<1.0:
                return .green
            default:
                return .gray
            }
        }
    }
    
    // Constants for progress bar dimensions
    private let barWidth: CGFloat = 100
    private let barHeight: CGFloat = 8
    
    var body: some View {
        ZStack(alignment: .leading) {
            // Background
            Rectangle()
                .fill(Color.black.opacity(0.3))
                .frame(width: barWidth, height: barHeight)
                .overlay(
                    Rectangle()
                        .stroke(Color.white.opacity(0.2), lineWidth: 1)
                )
            
            // Fill based on progress
            Rectangle()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [fillColor.opacity(0.8), fillColor]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: barWidth * progressPercentage, height: barHeight)
                .animation(.easeInOut(duration: 0.3), value: progressPercentage)
        }
    }
}

#Preview {
    HStack(spacing: 20) {
        // Completed achievement
        AchievementCardView(
            achievement: AchievementType.killEnemies10.achievement,
            currentProgress: 15,
            isCompleted: true
        )
        
        // In progress achievement
        AchievementCardView(
            achievement: AchievementType.earnGems10.achievement,
            currentProgress: 6,
            isCompleted: false
        )
        
        // Decorative achievement
        AchievementCardView(
            achievement: AchievementType.killEnemies100.achievement,
            currentProgress: 25,
            isCompleted: false
        )
    }
}
