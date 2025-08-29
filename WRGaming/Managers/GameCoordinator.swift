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
        syncPlayerStats() // Initial sync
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
        
        // Force initial stats sync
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
        
        // Reset stats after cleanup
        DispatchQueue.main.async { [weak self] in
            self?.syncPlayerStats()
        }
    }
    
    // MARK: - Game Flow Control
    
    func resetLevel() {
        showEndGame = false
        currentRunCoins = 0
        viewModel.startNewGame()
        scene?.resetScene()
        
        // Force sync after reset
        DispatchQueue.main.async { [weak self] in
            self?.syncPlayerStats()
        }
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
        
        // Observe player health changes - CRITICAL FIX
        viewModel.$player
            .receive(on: DispatchQueue.main)
            .sink { [weak self] player in
                self?.syncPlayerStats()
            }
            .store(in: &cancellables)
        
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
        
        // Observe gems changes - direct addition
        viewModel.$totalGems
            .receive(on: DispatchQueue.main)
            .sink { [weak self] totalGems in
                // Add gems directly from current run to persistent storage
                if totalGems > 0 {
                    GemManager.shared.addGems(totalGems)
                    // Reset gems in view model to avoid double counting
                    // Note: This should only happen at game end, not during resource collection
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
            // Normal gameplay states - ensure stats are synced
            syncPlayerStats()
        }
    }
    
    private func handleWaveChange(_ newWave: Int) {
        // Update background when wave changes
        if newWave != previousWave && previousWave > 0 {
            scene?.updateBackgroundForWave()
        }
        previousWave = newWave
        
        // Sync stats on wave change
        syncPlayerStats()
    }
    
    private func syncPlayerStats() {
        let player = viewModel.player
        
        // Force update on main thread with immediate effect
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            // Update all player stats
            self.playerStats.hp = player.currentHealth
            self.playerStats.maxHp = player.maxHealth
            self.playerStats.damage = player.baseDamage
            self.playerStats.attackSpeed = player.attackSpeed
            
            // Force view refresh by triggering objectWillChange
            self.objectWillChange.send()
        }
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
