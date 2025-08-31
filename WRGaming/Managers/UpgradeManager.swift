import Foundation

enum UpgradeType: String, CaseIterable {
    case sword = "sword"
    case armor = "armour"
    case hp = "hp"
    
    var displayName: String {
        switch self {
        case .sword: return "Damage"
        case .armor: return "Armour"
        case .hp: return "Health"
        }
    }
    
    var iconName: String {
        switch self {
        case .sword: return "sword"
        case .armor: return "armor"
        case .hp: return "heart"
        }
    }
    
    var description: String {
        switch self {
        case .sword: return "+5 Damage"
        case .armor: return "+5 Armour"
        case .hp: return "+10 Max HP"
        }
    }
    
    var upgradeValue: Int {
        switch self {
        case .sword: return 5
        case .armor: return 5
        case .hp: return 10
        }
    }
    
    var maxLevel: Int {
        return 7
    }
    
    var costPerLevel: Int {
        return 10
    }
    
    private var userDefaultsKey: String {
        return "upgrade_\(rawValue)_level"
    }
    
    func getCurrentLevel() -> Int {
        return UserDefaults.standard.integer(forKey: userDefaultsKey)
    }
    
    func setLevel(_ level: Int) {
        UserDefaults.standard.set(level, forKey: userDefaultsKey)
    }
}

@MainActor
final class PlayerUpgradeManager: ObservableObject {
    
    static let shared = PlayerUpgradeManager()
    
    @Published private(set) var swordLevel: Int = 0
    @Published private(set) var armorLevel: Int = 0
    @Published private(set) var hpLevel: Int = 0
    
    private init() {
        loadUpgradeLevels()
    }
    
    // MARK: - Level Management
    
    private func loadUpgradeLevels() {
        swordLevel = UpgradeType.sword.getCurrentLevel()
        armorLevel = UpgradeType.armor.getCurrentLevel()
        hpLevel = UpgradeType.hp.getCurrentLevel()
    }
    
    func getLevel(for upgradeType: UpgradeType) -> Int {
        switch upgradeType {
        case .sword: return swordLevel
        case .armor: return armorLevel
        case .hp: return hpLevel
        }
    }
    
    private func setLevel(_ level: Int, for upgradeType: UpgradeType) {
        upgradeType.setLevel(level)
        
        switch upgradeType {
        case .sword: swordLevel = level
        case .armor: armorLevel = level
        case .hp: hpLevel = level
        }
    }
    
    // MARK: - Purchase Logic
    
    func canPurchaseUpgrade(for upgradeType: UpgradeType) -> Bool {
        let currentLevel = getLevel(for: upgradeType)
        
        // Check if already at max level
        guard currentLevel < upgradeType.maxLevel else { return false }
        
        // Check if player has enough gems
        return GemManager.shared.canAfford(upgradeType.costPerLevel)
    }
    
    func purchaseUpgrade(for upgradeType: UpgradeType) -> Bool {
        guard canPurchaseUpgrade(for: upgradeType) else { return false }
        
        // Spend gems
        guard GemManager.shared.spendGems(upgradeType.costPerLevel) else { return false }
        
        // Increase level
        let newLevel = getLevel(for: upgradeType) + 1
        setLevel(newLevel, for: upgradeType)
        
        return true
    }
    
    // MARK: - Player Stats Application
    
    func applyUpgradesToPlayer(_ player: inout Player) {
        // Apply sword upgrades
        let swordUpgrade = swordLevel * UpgradeType.sword.upgradeValue
        player.baseDamage = 10 + swordUpgrade // Base damage 10 from Terms.txt
        
        // Apply armor upgrades
        let armorUpgrade = armorLevel * UpgradeType.armor.upgradeValue
        player.armor = armorUpgrade
        
        // Apply HP upgrades - this needs special handling
        let hpUpgrade = hpLevel * UpgradeType.hp.upgradeValue
        let newMaxHealth = 100 + hpUpgrade // Base health 100 from Terms.txt
        
        // Update max health and heal to full if health increased
        if newMaxHealth > player.maxHealth {
            let healthIncrease = newMaxHealth - player.maxHealth
            player.upgradeMaxHealth(by: healthIncrease)
            player.resetHealth() // Heal to full when upgrading HP
        }
    }
    
    func createUpgradedPlayer() -> Player {
        var player = Player(maxHealth: 100)
        applyUpgradesToPlayer(&player)
        return player
    }
    
    // MARK: - Utility Methods
    
    func getTotalUpgradeValue(for upgradeType: UpgradeType) -> Int {
        return getLevel(for: upgradeType) * upgradeType.upgradeValue
    }
    
    func getTotalSpentGems() -> Int {
        let totalLevels = swordLevel + armorLevel + hpLevel
        return totalLevels * UpgradeType.sword.costPerLevel // All upgrades cost the same
    }
    
    func getProgressPercentage(for upgradeType: UpgradeType) -> Float {
        let currentLevel = getLevel(for: upgradeType)
        return Float(currentLevel) / Float(upgradeType.maxLevel)
    }
    
    // MARK: - Debug/Testing Methods
    
    func resetAllUpgrades() {
        for upgradeType in UpgradeType.allCases {
            setLevel(0, for: upgradeType)
        }
    }
    
    func setUpgradeLevel(_ level: Int, for upgradeType: UpgradeType) {
        let clampedLevel = max(0, min(level, upgradeType.maxLevel))
        setLevel(clampedLevel, for: upgradeType)
    }
}
