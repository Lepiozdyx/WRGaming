import SpriteKit

class EnemyNode: SKNode {
    let enemy: Enemy
    let spriteNode: SKSpriteNode
    let healthBarNode: EnemyHealthBar
    
    private let cellSize: CGFloat
    
    // Constants for enemy appearance
    private enum Constants {
        static let healthBarOffset: CGFloat = 30 // Pixels above enemy sprite
        static let animationKey = "idleAnimation"
        static let animationTimePerFrame: TimeInterval = 0.3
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
        
        // Create health bar
        let healthBarWidth = cellSize * 0.8
        self.healthBarNode = EnemyHealthBar(width: healthBarWidth)
        healthBarNode.position = CGPoint(x: 0, y: Constants.healthBarOffset)
        
        super.init()
        
        setupNode()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupNode() {
        // Add sprite node
        addChild(spriteNode)
        
        // Add health bar (initially hidden)
        addChild(healthBarNode)
        
        // Start idle animation
        startIdleAnimation()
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
    
    // MARK: - Health Bar Methods
    
    func showHealthBar() {
        healthBarNode.show()
//        updateHealthBar()
    }
    
    func hideHealthBar() {
        healthBarNode.hide()
    }
    
//    func updateHealthBar() {
//        healthBarNode.updateHealth(current: enemy.currentHealth, max: enemy.maxHealth)
//    }
    
    // MARK: - State Updates
    
    func updateForCombatState() {
        if enemy.isInCombat {
            showHealthBar()
        } else {
            hideHealthBar()
        }
    }
    
    func updateForDeathState() {
        if enemy.isDead {
            stopIdleAnimation()
            
            // Fade out animation
            let fadeAction = SKAction.fadeAlpha(to: 0.3, duration: 0.5)
            spriteNode.run(fadeAction)
            
            hideHealthBar()
        } else {
            // Reset appearance if enemy is revived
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
