import SwiftUI

struct UpgradeProgressView: View {
    let currentLevel: Int
    let maxLevel: Int
    
    private var progressPercentage: Double {
        guard maxLevel > 0 else { return 0 }
        return Double(currentLevel) / Double(maxLevel)
    }
    
    private var fillColor: Color {
        switch progressPercentage {
        case 0.0:
            return .gray.opacity(0.3)
        case 0.1..<0.5:
            return .orange
        case 0.5..<0.8:
            return .yellow
        case 0.8..<1.0:
            return .green
        case 1.0:
            return .cyan
        default:
            return .gray
        }
    }
    
    // Constants for progress bar dimensions
    private let barWidth: CGFloat = 100
    private let barHeight: CGFloat = 8
    
    var body: some View {
        VStack(spacing: 4) {
            // Progress bar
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
            
            // Level indicator
            Text("\(currentLevel)/\(maxLevel)")
                .silkscreenFont(12, color: .white.opacity(0.8))
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        // Different progress states for preview
        UpgradeProgressView(currentLevel: 0, maxLevel: 7)
        UpgradeProgressView(currentLevel: 2, maxLevel: 7)
        UpgradeProgressView(currentLevel: 4, maxLevel: 7)
        UpgradeProgressView(currentLevel: 6, maxLevel: 7)
        UpgradeProgressView(currentLevel: 7, maxLevel: 7)
    }
}
