import SpriteKit

class EnemyHealthBar: SKNode {
    private let backgroundFrame: SKSpriteNode
    private let healthFill: SKSpriteNode
    private let maxWidth: CGFloat
    
    // Constants for health bar appearance
    private enum Constants {
        static let healthBarHeight: CGFloat = 8
        static let healthBarPadding: CGFloat = 4
        static let animationDuration: TimeInterval = 0.2
    }
    
    init(width: CGFloat) {
        self.maxWidth = width
        
        // Use existing hpFrame asset for background
        let frameTexture = SKTexture(imageNamed: ImageNames.hpFrame.rawValue)
        self.backgroundFrame = SKSpriteNode(texture: frameTexture)
        backgroundFrame.size = CGSize(width: width, height: Constants.healthBarHeight + Constants.healthBarPadding)
        
        // Create health fill rectangle
        let fillWidth = width - Constants.healthBarPadding * 2
        let fillHeight = Constants.healthBarHeight - 2
        self.healthFill = SKSpriteNode(color: .systemGreen, size: CGSize(width: fillWidth, height: fillHeight))
        healthFill.anchorPoint = CGPoint(x: 0, y: 0.5)
        healthFill.position = CGPoint(x: -fillWidth / 2, y: 0)
        
        super.init()
        
        setupHealthBar()
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupHealthBar() {
        // Add background frame
        backgroundFrame.position = .zero
        addChild(backgroundFrame)
        
        // Add health fill on top of frame
        addChild(healthFill)
        
        // Initially hidden
        isHidden = true
    }
    
//    func updateHealth(current: Int, max: Int) {
//        guard max > 0 else { return }
//        
//        let healthPercentage = CGFloat(current) / CGFloat(max)
////        let clampedPercentage = max(0, min(1, healthPercentage))
//        let clampedPercentage = 1.0
//        
//        // Update health fill width
//        let fillWidth = (maxWidth - Constants.healthBarPadding * 2) * clampedPercentage
//        let scaleAction = SKAction.scaleX(to: clampedPercentage, duration: Constants.animationDuration)
//        healthFill.run(scaleAction)
//        
//        // Update color based on health percentage
//        let newColor: UIColor
//        if clampedPercentage > 0.6 {
//            newColor = .systemGreen
//        } else if clampedPercentage > 0.3 {
//            newColor = .systemYellow
//        } else {
//            newColor = .systemRed
//        }
//        
//        let colorAction = SKAction.colorize(with: newColor, colorBlendFactor: 1.0, duration: Constants.animationDuration)
//        healthFill.run(colorAction)
//    }
    
    func show() {
        isHidden = false
        alpha = 0
        let fadeInAction = SKAction.fadeIn(withDuration: 0.3)
        run(fadeInAction)
    }
    
    func hide() {
        let fadeOutAction = SKAction.fadeOut(withDuration: 0.3)
        let hideAction = SKAction.run { [weak self] in
            self?.isHidden = true
        }
        run(SKAction.sequence([fadeOutAction, hideAction]))
    }
}
