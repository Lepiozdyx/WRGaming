import SwiftUI

enum CharacterType: String, Codable {
    case cowboy, cowgirl
    case hero
    case berserker, bloater, runner, spitter

    var images: [ImageResource] {
        switch self {
        case .cowboy:
            return [.cowboy, .cowboy1, .cowboy2, .cowboy3, .cowboy4, .cowboy5]
        case .cowgirl:
            return [.cowgirl, .cowgirl1, .cowgirl2, .cowgirl3, .cowgirl4, .cowgirl5]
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
        default:
            return images // Return all textures for legacy characters
        }
    }
}
