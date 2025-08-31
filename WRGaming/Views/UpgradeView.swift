import SwiftUI

struct UpgradeView: View {
    @StateObject private var gemManager = GemManager.shared
    @StateObject private var upgradeManager = PlayerUpgradeManager.shared
    @Environment(\.dismiss) private var dismiss
    
    @State private var showPurchaseAnimation: UpgradeType? = nil
    
    var body: some View {
        ZStack {
            BackgroundView(imageName: .bgMenu)
            
            Color.black.opacity(0.4).ignoresSafeArea()
            
            // Header with gems and close button
            VStack {
                HStack {
                    ScoreboardView(value: gemManager.totalGems, icon: .gem3)
                    
                    Spacer()
                    
                    CloseButtonView { dismiss() }
                }
                Spacer()
            }
            .padding()
            
            // Upgrade cards
            VStack {
                Text("Impovements")
                    .silkscreenFont(30, font: .bold)
                
                HStack(spacing: 20) {
                    ForEach(UpgradeType.allCases, id: \.rawValue) { upgradeType in
                        UpgradeCardView(
                            upgradeType: upgradeType,
                            currentLevel: upgradeManager.getLevel(for: upgradeType),
                            totalGems: gemManager.totalGems,
                            onPurchase: {
                                purchaseUpgrade(upgradeType)
                            }
                        )
                        .scaleEffect(showPurchaseAnimation == upgradeType ? 1.05 : 1.0)
                        .animation(.easeInOut(duration: 0.2), value: showPurchaseAnimation)
                    }
                }
            }
        }
        .navigationBarBackButtonHidden(true)
    }
    
    // MARK: - Private Methods
    
    private func purchaseUpgrade(_ upgradeType: UpgradeType) {
        // Check if purchase is possible
        guard upgradeManager.canPurchaseUpgrade(for: upgradeType) else {
            // Could add haptic feedback for failed purchase
            return
        }
        
        // Attempt purchase
        let purchaseSuccessful = upgradeManager.purchaseUpgrade(for: upgradeType)
        
        if purchaseSuccessful {
            // Show purchase animation
            withAnimation(.easeInOut(duration: 0.2)) {
                showPurchaseAnimation = upgradeType
            }
            
            // Reset animation after delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                withAnimation(.easeInOut(duration: 0.2)) {
                    showPurchaseAnimation = nil
                }
            }
            
            // Play success sound (if needed)
            SettingsManager.shared.playClick()
        }
    }
}

#Preview {
    NavigationStack {
        UpgradeView()
    }
}
