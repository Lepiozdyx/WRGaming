import SwiftUI

struct HealthBarView: View {
    let current: Int
    let maximum: Int
    
    private var healthPercentage: Double {
        guard maximum > 0 else { return 0 }
        return Double(current) / Double(maximum)
    }
    
    private var healthColor: Color {
        switch healthPercentage {
        case 0.7...1.0:
            return .teal.opacity(0.8)
        case 0.3..<0.7:
            return .yellow
        default:
            return .red
        }
    }
    
    // Constants for health bar dimensions
    private let frameWidth: CGFloat = 250
    private let frameHeight: CGFloat = 20
    private let fillMaxWidth: CGFloat = 242
    private let fillHeight: CGFloat = 13
    private let fillPadding: CGFloat = 4
    
    var body: some View {
        VStack(spacing: 0) {
            // Health bar with frame and fill
            ZStack(alignment: .leading) {
                // Background frame
                Image(.hpFrame)
                    .resizable()
                    .frame(width: frameWidth, height: frameHeight)
                
                // Health bar fill that changes width based on health percentage
                Rectangle()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [.white, healthColor]),
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(
                        width: fillMaxWidth * healthPercentage,
                        height: fillHeight
                    )
                    .padding(.leading, fillPadding)
                    .animation(.easeInOut(duration: 0.3), value: healthPercentage)
            }
            
            // Health text overlay
//            Text("\(current) hp")
//                .silkscreenFont(14)
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        HealthBarView(current: 100, maximum: 100)
        
        HealthBarView(current: 50, maximum: 100)
        
        HealthBarView(current: 20, maximum: 100)
    }
}
