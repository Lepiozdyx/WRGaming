import Foundation
import SpriteKit

protocol BackgroundControllerDelegate: AnyObject {
    func backgroundTransitionStarted(from: FieldType, to: FieldType)
    func backgroundTransitionCompleted(to: FieldType)
}

class BackgroundController {
    weak var delegate: BackgroundControllerDelegate?
    
    private weak var scene: SKScene?
    private var currentBackgroundNode: SKSpriteNode?
    private var currentFieldType: FieldType = .grass
    
    private let transitionDuration: TimeInterval = 1.0
    private let backgroundZPosition: CGFloat = -1000
    
    init(scene: SKScene) {
        self.scene = scene
    }
    
    // MARK: - Background Management
    
    func setupInitialBackground(fieldType: FieldType, size: CGSize) {
        currentFieldType = fieldType
        currentBackgroundNode?.removeFromParent()
        
        let bgNode = createBackgroundNode(fieldType: fieldType, size: size)
        scene?.addChild(bgNode)
        currentBackgroundNode = bgNode
    }
    
    func updateBackground(to newFieldType: FieldType, size: CGSize, animated: Bool = true) {
        guard newFieldType != currentFieldType else { return }
        
        if animated {
            animateTransition(from: currentFieldType, to: newFieldType, size: size)
        } else {
            setupInitialBackground(fieldType: newFieldType, size: size)
        }
    }
    
    private func createBackgroundNode(fieldType: FieldType, size: CGSize) -> SKSpriteNode {
        let bgColor = UIColor(fieldType.color)
        let bgNode = SKSpriteNode(color: bgColor, size: size)
        bgNode.position = .zero
        bgNode.zPosition = backgroundZPosition
        return bgNode
    }
    
    // MARK: - Animation
    
    private func animateTransition(from oldType: FieldType, to newType: FieldType, size: CGSize) {
        guard let scene = scene else { return }
        
        delegate?.backgroundTransitionStarted(from: oldType, to: newType)
        
        // Create new background node
        let newBackgroundNode = createBackgroundNode(fieldType: newType, size: size)
        newBackgroundNode.alpha = 0.0
        scene.addChild(newBackgroundNode)
        
        // Animate transition
        let fadeOutAction = SKAction.fadeAlpha(to: 0.0, duration: transitionDuration)
        let fadeInAction = SKAction.fadeAlpha(to: 1.0, duration: transitionDuration)
        
        // Fade out old background
        currentBackgroundNode?.run(fadeOutAction) { [weak self] in
            self?.currentBackgroundNode?.removeFromParent()
        }
        
        // Fade in new background
        newBackgroundNode.run(fadeInAction) { [weak self] in
            self?.currentFieldType = newType
            self?.currentBackgroundNode = newBackgroundNode
            self?.delegate?.backgroundTransitionCompleted(to: newType)
        }
    }
    
    // MARK: - State
    
    func getCurrentFieldType() -> FieldType {
        return currentFieldType
    }
    
    func isTransitioning() -> Bool {
        // Check if there are multiple background nodes (indicating transition)
        let backgroundNodes = scene?.children.compactMap { $0 as? SKSpriteNode }
            .filter { $0.zPosition == backgroundZPosition }
        return (backgroundNodes?.count ?? 0) > 1
    }
    
    // MARK: - Cleanup
    
    func cleanup() {
        currentBackgroundNode?.removeFromParent()
        currentBackgroundNode = nil
    }
    
    // MARK: - Size Updates
    
    func updateSize(_ newSize: CGSize) {
        currentBackgroundNode?.size = newSize
    }
}