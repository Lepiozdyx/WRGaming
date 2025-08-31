import SwiftUI

struct UpgradeCardView: View {
    let upgradeType: UpgradeType
    let currentLevel: Int
    let totalGems: Int
    let onPurchase: () -> Void
    
    private var isMaxLevel: Bool {
        currentLevel >= upgradeType.maxLevel
    }
    
    private var canAfford: Bool {
        totalGems >= upgradeType.costPerLevel
    }
    
    private var isButtonEnabled: Bool {
        !isMaxLevel && canAfford
    }
    
    private var buttonOpacity: Double {
        isButtonEnabled ? 1.0 : 0.5
    }
    
    private var currentValue: Int {
        currentLevel * upgradeType.upgradeValue
    }
    
    // Card dimensions
    private let cardWidth: CGFloat = 180
    private let cardHeight: CGFloat = 220
    private let iconSize: CGFloat = 50
    
    var body: some View {
        VStack(spacing: 0) {
            // Main card body
            ZStack {
                // Card background
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color.white.opacity(0.1),
                                Color.white.opacity(0.05)
                            ]),
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: cardWidth, height: cardHeight - 40) // Leave space for button
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.white.opacity(0.2), lineWidth: 2)
                    )
                
                VStack(spacing: 12) {
                    // Upgrade icon
                    Image(upgradeType.iconName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: iconSize, height: iconSize)
                        .shadow(color: .black.opacity(0.3), radius: 2)
                    
                    // Upgrade name
                    Text(upgradeType.displayName)
                        .silkscreenFont(18, font: .bold)
                    
                    // Current effect value
                    Text(isMaxLevel ? "MAX" : "+\(currentValue)")
                        .silkscreenFont(14, color: isMaxLevel ? .cyan : .yellow)
                    
                    Spacer().frame(height: 8)
                    
                    // Progress bar
                    UpgradeProgressView(
                        currentLevel: currentLevel,
                        maxLevel: upgradeType.maxLevel
                    )
                    
                    Spacer()
                }
                .padding(.top, 16)
                .padding(.horizontal, 12)
            }
            
            // Purchase button
            Button(action: onPurchase) {
                HStack(spacing: 6) {
                    Image(.gem3)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                    
                    Text(isMaxLevel ? "MAX" : "\(upgradeType.costPerLevel)")
                        .silkscreenFont(16, 
                                       color: isMaxLevel ? .gray : (isButtonEnabled ? .white : .red),
                                       font: .bold)
                }
                .frame(width: cardWidth - 20, height: 35)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(
                            isMaxLevel ? 
                                Color.gray.opacity(0.3) : 
                                (isButtonEnabled ? 
                                    Color.green.opacity(0.6) : 
                                    Color.red.opacity(0.6))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(
                                    isMaxLevel ? 
                                        Color.gray.opacity(0.5) : 
                                        (isButtonEnabled ? 
                                            Color.green.opacity(0.8) : 
                                            Color.red.opacity(0.8)), 
                                    lineWidth: 1
                                )
                        )
                )
                .opacity(buttonOpacity)
            }
            .disabled(!isButtonEnabled)
            .playSound()
        }
        .frame(width: cardWidth, height: cardHeight)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.black.opacity(0.2))
                .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 2)
        )
    }
}

#Preview {
    HStack(spacing: 20) {
        // Different states for preview
        UpgradeCardView(
            upgradeType: .sword,
            currentLevel: 0,
            totalGems: 15,
            onPurchase: {}
        )
        
        UpgradeCardView(
            upgradeType: .armor,
            currentLevel: 3,
            totalGems: 5,
            onPurchase: {}
        )
        
        UpgradeCardView(
            upgradeType: .hp,
            currentLevel: 7,
            totalGems: 100,
            onPurchase: {}
        )
    }
    .padding()
    .background(Color.black)
}
