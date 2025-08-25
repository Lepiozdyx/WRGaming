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
            return .green
        case 0.3..<0.7:
            return .yellow
        default:
            return .red
        }
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // Background
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.black.opacity(0.3))
                    .overlay(
                        RoundedRectangle(cornerRadius: 4)
                            .stroke(Color.white.opacity(0.6), lineWidth: 1)
                    )
                
                // Health bar fill
                RoundedRectangle(cornerRadius: 3)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                healthColor.opacity(0.9),
                                healthColor
                            ]),
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: geometry.size.width * healthPercentage)
                    .animation(.easeInOut(duration: 0.3), value: healthPercentage)
                
                // Health text overlay
                HStack {
                    Spacer()
                    Text("\(current)/\(maximum)")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.8), radius: 1, x: 0, y: 1)
                    Spacer()
                }
            }
        }
    }
}

#Preview("Full Health") {
    HealthBarView(current: 100, maximum: 100)
        .frame(width: 120, height: 20)
}

#Preview("Half Health") {
    HealthBarView(current: 50, maximum: 100)
        .frame(width: 120, height: 20)
}

#Preview("Low Health") {
    HealthBarView(current: 15, maximum: 100)
        .frame(width: 120, height: 20)
}
