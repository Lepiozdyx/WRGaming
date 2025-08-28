import SwiftUI

enum CharacterType: String, Codable {
    case hero
    case berserker, bloater, runner, spitter

    var images: [ImageResource] {
        switch self {
        case .hero:
            return [.hero1, .hero2]
        case .berserker:
            return [.berserker1, .berserker2]
        case .bloater:
            return [.bloater1, .bloater2]
        case .runner:
            return [.runner1, .runner2]
        case .spitter:
            return [.spitter1, .spitter2]
        }
    }
    
    var defaultSkin: ImageResource {
        images[0]
    }
    
    // For dual-texture animation
    var animationTextures: [ImageResource] {
        switch self {
        case .hero, .berserker, .bloater, .runner, .spitter:
            return Array(images.prefix(2)) // Use first 2 textures for animation
        }
    }
}
