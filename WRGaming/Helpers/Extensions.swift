import SwiftUI

enum Silkscreen: String {
    case regular = "Silkscreen-Regular"
    case bold = "Silkscreen-Bold"
}

extension Text {
    func silkscreenFont(
        _ size: CGFloat,
        color: Color = .white,
        textAlignment: TextAlignment = .center,
        font: Silkscreen = .regular
    ) -> some View {
        let baseFont = UIFont(name: font.rawValue, size: size) ?? UIFont.systemFont(ofSize: size, weight: .regular)
        
        let scaledFont = UIFontMetrics(forTextStyle: .headline).scaledFont(for: baseFont)

        return self
            .font(Font(scaledFont))
            .foregroundStyle(color)
            .shadow(color: .black, radius: 0.5)
            .multilineTextAlignment(textAlignment)
    }
}

extension View {
    func playSound() -> some View {
        self.simultaneousGesture(
            TapGesture()
                .onEnded { _ in
                    Task { @MainActor in
                        SettingsManager.shared.playClick()
                    }
                }
        )
    }
}
