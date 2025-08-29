import SwiftUI
import SpriteKit
import Combine

@MainActor
final class GameCoordinator: ObservableObject {
    // MARK: - Published Properties
    
    @Published private(set) var showEndGame = false
    @Published private(set) var isVictory = false
    @Published var playerStats = PlayerStats()
    @Published private(set) var currentRunCoins: Int = 0
    
    // MARK: - Private Properties
    
    private var viewModel: GameViewModel
    private weak var scene: GameScene?
    private var previousWave: Int = 0
    private var cancellables = Set<AnyCancellable>()
    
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
        
        // Update stats from viewModel
        syncPlayerStats()
        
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
        syncPlayerStats()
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
            .sink { [weak self] gameState in
                self?.handleGameStateChange(gameState)
            }
            .store(in: &cancellables)
        
        // Observe wave changes for background updates
        viewModel.$currentWave
            .sink { [weak self] newWave in
                self?.handleWaveChange(newWave)
            }
            .store(in: &cancellables)
        
        // Observe player health changes
        viewModel.$player
            .sink { [weak self] player in
                self?.syncPlayerStats()
            }
            .store(in: &cancellables)
        
        // Observe resource changes
        viewModel.$activeResources
            .sink { [weak self] _ in
                self?.scene?.updateResources()
            }
            .store(in: &cancellables)
        
        // Observe enemy changes for visual updates
        viewModel.$enemies
            .sink { [weak self] enemies in
                self?.scene?.updateEnemies(enemies)
            }
            .store(in: &cancellables)
        
        // Observe coins and gems changes
        viewModel.$totalCoins
            .sink { [weak self] totalCoins in
                self?.currentRunCoins = totalCoins
            }
            .store(in: &cancellables)
        
        viewModel.$totalGems
            .sink { [weak self] totalGems in
                // Update persistent gem storage
                GemManager.shared.addGems(totalGems - GemManager.shared.totalGems)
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
            // Normal gameplay states - scene will handle UI updates if needed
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
    
    private func syncPlayerStats() {
        playerStats.hp = viewModel.player.currentHealth
        playerStats.maxHp = viewModel.player.maxHealth
        // TODO: Sync other stats when upgrade system is implemented
    }
    
    private func handleGameOver(isWin: Bool) {
        isVictory = isWin
        
        // Record final scores
        if currentRunCoins > 0 {
            ScoreManager.shared.addScore(currentRunCoins)
        }
        
        // Gems are already saved through GemManager observer
        // They persist between games as permanent currency
        
        showEndGame = true
    }
    
    deinit {
        cancellables.removeAll()
    }
}
