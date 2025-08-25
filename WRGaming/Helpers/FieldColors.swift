import SwiftUI

enum FieldType: String, CaseIterable {
    case grass = "grassField"
    case snow = "snowField"
    case sand = "sandField"
    case volcanic = "volcanicField"
    
    var color: Color {
        Color(self.rawValue)
    }
    
    var displayName: String {
        switch self {
        case .grass: return "Grass Field"
        case .snow: return "Snow Field"
        case .sand: return "Sand Field"
        case .volcanic: return "Volcanic Field"
        }
    }
}