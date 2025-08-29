import SwiftUI

struct ScoreboardView: View {
    let value: Int
    var icon: ImageResource = .coin
    
    var body: some View {
        Image(.scoreFrame)
            .resizable()
            .frame(width: 115, height: 45)
            .overlay(alignment: .leading) {
                Image(icon)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 25)
                    .offset(x: 8)
            }
            .overlay {
                Text("\(value)")
                    .silkscreenFont(18, font: .bold)
                    .offset(x: 20)
            }
    }
}

#Preview {
    ScoreboardView(value: 120)
}
