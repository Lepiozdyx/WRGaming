import SwiftUI
import SpriteKit
import Combine

@MainActor
final class GameCoordinator: ObservableObject {
    // MARK: - Published Properties
    
    @Published private(set) var showEndGame = false
    @Published private(set) var isVictory = false
    @Published private(set) var currentRunCoins: Int = 0
    
    // MARK: - Private Properties
    
    private var viewModel: GameViewModel
    private weak var scene: GameScene?
    private var previousWave: Int = 0
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Computed Properties (Direct access to ViewModel)
    
    var player: Player {
        viewModel.player
    }
    
    var gameState: GameState {
        viewModel.gameState
    }
    
    // MARK: - Initialization
    
    init() {
        self.viewModel = GameViewModel()
        setupObservers()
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
        currentRunCoins = 0
        viewModel.startNewGame()
        previousWave = 0
    }
    
    // MARK: - Game Flow Control
    
    func resetLevel() {
        showEndGame = false
        currentRunCoins = 0
        viewModel.startNewGame()
        scene?.resetScene()
        previousWave = 0
    }
    
    // MARK: - Game Actions
    
    func movePlayer(direction: GameViewModel.Direction) {
        scene?.movePlayer(direction: direction)
    }
    
    func performUltimate() {
        // TODO: Implement ultimate ability
        // This will be implemented when combat system is ready
    }
    
    // MARK: - Private Methods
    
    private func setupObservers() {
        // Observe game state changes
        viewModel.$gameState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] gameState in
                self?.handleGameStateChange(gameState)
            }
            .store(in: &cancellables)
        
        // Observe wave changes for background updates
        viewModel.$currentWave
            .receive(on: DispatchQueue.main)
            .sink { [weak self] newWave in
                self?.handleWaveChange(newWave)
            }
            .store(in: &cancellables)
        
        // Observe player health changes - REMOVED DUPLICATE OBSERVER
        // HP updates now handled directly through computed property
        
        // Observe resource changes
        viewModel.$activeResources
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.scene?.updateResources()
            }
            .store(in: &cancellables)
        
        // Observe enemy changes for visual updates
        viewModel.$enemies
            .receive(on: DispatchQueue.main)
            .sink { [weak self] enemies in
                self?.scene?.updateEnemies(enemies)
            }
            .store(in: &cancellables)
        
        // Observe coins changes - immediate update
        viewModel.$totalCoins
            .receive(on: DispatchQueue.main)
            .sink { [weak self] totalCoins in
                self?.currentRunCoins = totalCoins
            }
            .store(in: &cancellables)
        
        // Observe gems changes - save immediately to persistent storage
        viewModel.$totalGems
            .receive(on: DispatchQueue.main)
            .sink { totalGems in
                // Save gems immediately when collected (persistent currency)
                if totalGems > 0 {
                    GemManager.shared.addGems(totalGems)
                    // Reset gems in ResourceManager to avoid double counting
                    // This will be handled by resetting sessionGems after save
                }
            }
            .store(in: &cancellables)
    }
    
    private func handleGameStateChange(_ gameState: GameState) {
        switch gameState {
        case .gameOver:
            handleGameOver(isWin: false)
        case .victory:
            handleGameOver(isWin: true)
        case .waveComplete:
            // Wave completion is handled through wave change observer
            break
        case .playing, .inCombat:
            // Normal gameplay states - no additional handling needed
            break
        }
    }
    
    private func handleWaveChange(_ newWave: Int) {
        // Update background when wave changes
        if newWave != previousWave && previousWave > 0 {
            scene?.updateBackgroundForWave()
        }
        previousWave = newWave
    }
    
    private func handleGameOver(isWin: Bool) {
        isVictory = isWin
        
        // Record final scores
        if currentRunCoins > 0 {
            ScoreManager.shared.addScore(currentRunCoins)
        }
        
        // Save collected gems to persistent storage
        let gemsCollected = viewModel.totalGems
        if gemsCollected > 0 {
            GemManager.shared.addGems(gemsCollected)
        }
        
        showEndGame = true
    }
    
    deinit {
        cancellables.removeAll()
    }
}
