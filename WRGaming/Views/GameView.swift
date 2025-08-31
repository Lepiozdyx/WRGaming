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
                    // Top Bar with game UI - using Player struct directly
                    GameTopBarView(
                        player: coordinator.player, // Direct access to Player struct
                        currentCoins: coordinator.currentRunCoins,
                        cleanupAction: {
                            coordinator.cleanup()
                        }
                    )
                    
                    Spacer()
                }
                .padding()
            }
        }
        .navigationBarBackButtonHidden(true)
        .overlay {
            if coordinator.showEndGame {
                GameOverView(
                    isVictory: coordinator.isVictory,
                    currentRunCoins: coordinator.currentRunCoins,
                    goToMenuAction: {
                        coordinator.cleanup()
                        dismiss()
                    },
                    tryAgainAction: coordinator.resetLevel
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
