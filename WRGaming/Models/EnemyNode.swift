import SpriteKit

class EnemyNode: SKNode {
    private(set) var enemy: Enemy
    let spriteNode: SKSpriteNode
    
    private let cellSize: CGFloat
    
    // Constants for enemy appearance
    private enum Constants {
        static let animationKey = "idleAnimation"
        static let animationTimePerFrame: TimeInterval = 0.3
        static let combatAnimationKey = "combatAnimation"
    }
    
    init(enemy: Enemy, cellSize: CGFloat) {
        self.enemy = enemy
        self.cellSize = cellSize
        
        // Create sprite node with first texture
        let firstTexture = SKTexture(imageNamed: enemy.type.textures[0].rawValue)
        self.spriteNode = SKSpriteNode(texture: firstTexture)
        
        // Use individual size scale from enemy type
        let enemySizeScale = enemy.type.sizeScale
        let scaledSize = CGSize(
            width: cellSize * enemySizeScale.width,
            height: cellSize * enemySizeScale.height
        )
        spriteNode.scale(to: scaledSize)
        
        super.init()
        
        setupNode()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupNode() {
        // Add sprite node
        addChild(spriteNode)
        
        // Start idle animation
        startIdleAnimation()
    }
    
    // MARK: - Enemy Data Updates
    
    func updateEnemy(_ newEnemy: Enemy) {
        let oldCombatState = enemy.isInCombat
        
        enemy = newEnemy
        
        // Update combat state if changed
        if oldCombatState != enemy.isInCombat {
            updateForCombatState()
        }
        
        // Update death state
        updateForDeathState()
    }
    
    // MARK: - Animation Methods
    
    func startIdleAnimation() {
        // Stop any existing animation
        spriteNode.removeAction(forKey: Constants.animationKey)
        
        // Get textures for this enemy type
        let textures = enemy.type.textures.map { SKTexture(imageNamed: $0.rawValue) }
        
        // Create animation action
        let animateAction = SKAction.animate(with: textures, timePerFrame: Constants.animationTimePerFrame)
        let repeatAction = SKAction.repeatForever(animateAction)
        
        // Start animation
        spriteNode.run(repeatAction, withKey: Constants.animationKey)
    }
    
    func stopIdleAnimation() {
        spriteNode.removeAction(forKey: Constants.animationKey)
        
        // Reset to default texture
        let defaultTexture = SKTexture(imageNamed: enemy.type.textures[0].rawValue)
        spriteNode.texture = defaultTexture
    }
    
    func startCombatAnimation() {
        // Stop idle animation
        stopIdleAnimation()
        
        // Start subtle combat pulse animation
        let scaleUp = SKAction.scale(to: 1.05, duration: 0.3)
        let scaleDown = SKAction.scale(to: 1.0, duration: 0.3)
        let combatPulse = SKAction.sequence([scaleUp, scaleDown])
        let repeatCombat = SKAction.repeatForever(combatPulse)
        
        spriteNode.run(repeatCombat, withKey: Constants.combatAnimationKey)
    }
    
    func stopCombatAnimation() {
        spriteNode.removeAction(forKey: Constants.combatAnimationKey)
        
        // Reset scale
        let resetScale = SKAction.scale(to: 1.0, duration: 0.2)
        spriteNode.run(resetScale)
        
        // Return to idle animation
        startIdleAnimation()
    }
    
    // MARK: - State Updates
    
    func updateForCombatState() {
        if enemy.isInCombat {
            startCombatAnimation()
        } else {
            stopCombatAnimation()
        }
    }
    
    func updateForDeathState() {
        if enemy.isDead {
            stopIdleAnimation()
            spriteNode.removeAction(forKey: Constants.combatAnimationKey)
            
            // Fade out animation
            let fadeAction = SKAction.fadeAlpha(to: 0.3, duration: 0.5)
            spriteNode.run(fadeAction)
        } else {
            // Reset appearance if enemy is revived (shouldn't happen normally)
            let fadeAction = SKAction.fadeAlpha(to: 1.0, duration: 0.5)
            spriteNode.run(fadeAction)
            startIdleAnimation()
        }
    }
    
    // MARK: - Position Updates
    
    func setGamePosition(gridX: Int, gridY: Int, using positionCalculator: (Int, Int) -> CGPoint) {
        position = positionCalculator(gridX, gridY)
    }
}
