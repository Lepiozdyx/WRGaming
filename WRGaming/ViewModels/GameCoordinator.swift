import SwiftUI
import SpriteKit

@MainActor
final class GameCoordinator: ObservableObject {
    // MARK: - Published Properties
    
    @Published private(set) var showEndGame = false
    @Published private(set) var isVictory = false
    @Published var playerStats = PlayerStats()
    
    // MARK: - Private Properties
    
    private var viewModel: GameViewModel
    private weak var scene: GameScene?
    private let levelManager = LevelManager.shared
    
    // MARK: - Initialization
    
    init() {
        // GameViewModel now uses default initialization
        self.viewModel = GameViewModel()
    }
    
    // MARK: - Scene Management
    
    func setupNewScene(size: CGSize) -> GameScene {
        let newScene = GameScene(size: size)
        newScene.scaleMode = .aspectFit
        newScene.viewModel = viewModel
        newScene.gameOverCallback = { [weak self] isWin in
            self?.handleGameOver(isWin: isWin)
        }
        scene = newScene
        return newScene
    }
    
    func cleanup() {
        scene?.removeAllChildren()
        scene?.removeFromParent()
        scene = nil
        showEndGame = false
        isVictory = false
        viewModel.startNewGame()
    }
    
    // MARK: - Game Flow Control
    
    func resetLevel() {
        showEndGame = false
        viewModel.startNewGame()
        scene?.resetScene()
    }
    
    func nextLevel() {
        levelManager.moveToNextLevel()
        showEndGame = false
        
        // Create new viewModel with next level configuration
        viewModel = GameViewModel()
        
        // Reset scene with new viewModel
        scene?.viewModel = viewModel
        scene?.resetScene()
    }
    
    // MARK: - Game Actions
    func movePlayer(direction: GameViewModel.Direction) {
        scene?.movePlayer(direction: direction)
    }
    
    func performThrow() {
//        scene?.performThrow()
    }
    
    // MARK: - Private Methods
    private func handleGameOver(isWin: Bool) {
        isVictory = isWin
        if isWin {
            ScoreManager.shared.addScore(10)
        }
        showEndGame = true
    }
}
