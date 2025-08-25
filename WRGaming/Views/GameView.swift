import SwiftUI
import SpriteKit

struct GameView: View {
    
    @Environment(\.dismiss) var dismiss
    @StateObject private var coordinator = GameCoordinator()
    @State private var scene: GameScene?
    
    var body: some View {
        ZStack {
            if let currentScene = scene {
                SpriteView(scene: currentScene)
                    .ignoresSafeArea()
                
                VStack {
                    // Top Bar with game UI
                    GameTopBarView(
                        playerStats: coordinator.playerStats,
                        onPauseAction: {
                            // TODO: Implement pause functionality
                        }
                    )
                    
                    Spacer()
                    
                    // Close button at bottom
                    CloseGameView {
                        coordinator.cleanup()
                        dismiss()
                    }
                    .padding(.horizontal)
                    .padding(.bottom)
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .overlay {
            if coordinator.showEndGame {
                EndgameView(
                    isVictory: coordinator.isVictory,
                    goToMenuAction: {
                        coordinator.cleanup()
                        dismiss()
                    },
                    tryAgainAction: coordinator.resetLevel,
                    nextLvlAction: coordinator.nextLevel
                )
            }
        }
        .onAppear {
            scene = coordinator.setupNewScene(size: UIScreen.main.bounds.size)
        }
        .onDisappear {
            coordinator.cleanup()
        }
    }
}

#Preview {
    GameView()
}
