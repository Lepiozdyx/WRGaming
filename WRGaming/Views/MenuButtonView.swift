import SwiftUI

struct MenuButtonView: View {
    let name: String
    
    var body: some View {
        Image(.capsuleButton)
            .resizable()
            .scaledToFit()
            .frame(width: 160)
            .overlay {
                Text(name)
                    .silkscreenFont(22, font: .bold)
            }
            .playSound()
    }
}

#Preview {
    MenuButtonView(name: "Play")
}
