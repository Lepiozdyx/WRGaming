import Foundation

class WaveManager: ObservableObject {
    @Published private(set) var currentWave: Int = 1
    @Published private(set) var isWaveComplete: Bool = false
    @Published private(set) var remainingEnemies: Int = 0
    @Published private(set) var waveStartTime: Date = Date()
    
    private(set) var currentWaveConfig: WaveConfiguration
    
    private let maxWaves = 20
    
    init() {
        self.currentWaveConfig = WaveConfiguration.configuration(for: 1)
        self.remainingEnemies = currentWaveConfig.totalEnemies
    }
    
    // MARK: - Wave Management
    
    func startWave(_ wave: Int) {
        guard wave >= 1 && wave <= maxWaves else {
            print("Invalid wave number: \(wave)")
            return
        }
        
        currentWave = wave
        currentWaveConfig = WaveConfiguration.configuration(for: wave)
        remainingEnemies = currentWaveConfig.totalEnemies
        isWaveComplete = false
        waveStartTime = Date()
        
        print("Starting Wave \(wave) with \(remainingEnemies) enemies")
    }
    
    func enemyDefeated() {
        guard remainingEnemies > 0 else { return }
        
        remainingEnemies -= 1
        
        if remainingEnemies == 0 {
            markWaveComplete()
        }
    }
    
    private func markWaveComplete() {
        isWaveComplete = true
        print("Wave \(currentWave) completed!")
        
        // Trigger wave transition after delay if not final wave
        if currentWave < maxWaves {
            DispatchQueue.main.asyncAfter(deadline: .now() + currentWaveConfig.spawnDelay) { [weak self] in
                self?.transitionToNextWave()
            }
        }
    }
    
    private func transitionToNextWave() {
        guard currentWave < maxWaves else { return }
        
        let nextWave = currentWave + 1
        startWave(nextWave)
    }
    
    func checkWaveCompletion() -> Bool {
        return remainingEnemies == 0
    }
    
    func getNextWaveConfig() -> WaveConfiguration? {
        guard currentWave < maxWaves else { return nil }
        return WaveConfiguration.configuration(for: currentWave + 1)
    }
    
    func isFinalWave() -> Bool {
        return currentWave == maxWaves
    }
    
    // MARK: - Wave Information
    
    func getWaveProgress() -> Float {
        let defeatedEnemies = currentWaveConfig.totalEnemies - remainingEnemies
        return Float(defeatedEnemies) / Float(currentWaveConfig.totalEnemies)
    }
    
    func getOverallProgress() -> Float {
        let completedWaves = currentWave - 1
        let currentWaveProgress = getWaveProgress()
        return (Float(completedWaves) + currentWaveProgress) / Float(maxWaves)
    }
    
    // MARK: - Reset Methods
    
    func resetWaves() {
        currentWave = 1
        currentWaveConfig = WaveConfiguration.configuration(for: 1)
        remainingEnemies = currentWaveConfig.totalEnemies
        isWaveComplete = false
        waveStartTime = Date()
    }
    
    func resetToWave(_ wave: Int) {
        guard wave >= 1 && wave <= maxWaves else { return }
        startWave(wave)
    }
}