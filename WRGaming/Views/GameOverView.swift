import SwiftUI

struct GameOverView: View {
    
    var isVictory: Bool
    var currentRunCoins: Int
    
    let goToMenuAction: () -> ()
    let tryAgainAction: () -> ()
    
    private var titleText: String {
        isVictory ? "Victory!" : "Game Over"
    }
    
    private var titleColor: Color {
        isVictory ? .cyan : .red
    }
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.7).ignoresSafeArea()
            
            ZStack {
                Image(.backFrame)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 250)
                    .overlay(alignment: .bottom) {
                        HStack(spacing: 40) {
                            Button {
                                goToMenuAction()
                            } label: {
                                CircleButtonView(name: .home)
                            }
                            
                            Button {
                                tryAgainAction()
                            } label: {
                                CircleButtonView(name: .restart)
                            }
                        }
                        .padding(.bottom, 15)
                    }
                
                VStack(spacing: 20) {
                    // Title
                    Text(titleText)
                        .silkscreenFont(30, color: titleColor, font: .bold)
                        .shadow(color: .black.opacity(0.5), radius: 2)
                    
                    // Score display - always show for both victory and game over
                    VStack(spacing: 8) {
                        HStack(spacing: 8) {
                            Image(.coin)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 25, height: 25)
                            
                            Text("Score: \(currentRunCoins)")
                                .silkscreenFont(20, color: .yellow, font: .bold)
                        }
                        
                        if isVictory {
                            Text("Perfect Run!")
                                .silkscreenFont(14, color: .cyan)
                        } else {
                            Text("Better luck next time!")
                                .silkscreenFont(12, color: .white.opacity(0.7))
                        }
                    }
                }
                .padding(.bottom, 60)
            }
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        // Victory preview
        GameOverView(
            isVictory: true,
            currentRunCoins: 125,
            goToMenuAction: {},
            tryAgainAction: {}
        )
        
        // Game over preview
        GameOverView(
            isVictory: false,
            currentRunCoins: 47,
            goToMenuAction: {},
            tryAgainAction: {}
        )
    }
}
