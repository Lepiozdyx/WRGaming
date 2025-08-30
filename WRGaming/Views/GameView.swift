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
                        onPauseAction: {
                            // TODO: Implement pause functionality
                        }
                    )
                    
                    Spacer()
                    
                    // TODO: Delete button after implement pause functionality
                    HStack {
                        Spacer()
                        
                        CloseButtonView {
                            coordinator.cleanup()
                            dismiss()
                        }
                    }
                }
                .padding()
            }
        }
        .navigationBarBackButtonHidden(true)
        .overlay {
            if coordinator.showEndGame {
                GameOverView(
                    isVictory: coordinator.isVictory,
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
