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
    private let iconSize: CGFloat = 70
    
    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 2) {
                // Upgrade icon
                Image(upgradeType.iconName)
                    .resizable()
                    .scaledToFit()
                    .frame(height: iconSize)
                    .padding(10)
                    .background(
                        Image(.rays)
                            .resizable()
                    )
                
                // Upgrade name
                Text(upgradeType.displayName)
                    .silkscreenFont(16)
                
                // Current effect value
                Text(isMaxLevel ? "MAX" : "+\(currentValue)")
                    .silkscreenFont(14, color: isMaxLevel ? .cyan : .yellow)
                
                // Progress bar
                UpgradeProgressView(
                    currentLevel: currentLevel,
                    maxLevel: upgradeType.maxLevel
                )
            }
            .padding(.vertical)
            
            // Purchase button
            Button(action: onPurchase) {
                HStack(spacing: 6) {
                    Image(.gems)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 20)
                    
                    Text(isMaxLevel ? "MAX" : "\(upgradeType.costPerLevel)")
                        .silkscreenFont(16,
                                        color: isMaxLevel ? .gray : (isButtonEnabled ? .white : .red),
                                        font: .bold)
                }
                .frame(width: cardWidth - 20, height: 35)
                .padding(.horizontal, 4)
                .padding(.vertical, 8)
                .background(
                    Image(.capsuleButton)
                        .resizable()
                )
            }
            .disabled(!isButtonEnabled)
            .playSound()
        }
        .frame(width: cardWidth, height: cardHeight)
        .background(
            Image(.backFrame)
                .resizable()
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
}
