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
    
    var body: some View {
        VStack(spacing: 0) {
            // Background
            Image(.hpFrame)
                .resizable()
                .frame(width: 350, height: 25)
                .background(alignment: .leading) {
                    // Health bar fill
                    Rectangle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [.white, healthColor]),
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        // TODO: make the width of the health bar dependent on the current health level
                        .frame(width: 340, height: 17)
                        .animation(.easeInOut(duration: 0.3), value: healthPercentage)
                        .padding(.horizontal, 5)
                }
            
            // Health text overlay
            Text("\(current) hp")
                .silkscreenFont(14)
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
