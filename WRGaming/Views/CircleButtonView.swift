import SwiftUI

struct CircleButtonView: View {
    let name: ImageResource
    
    var body: some View {
        Image(.circleButton)
            .resizable()
            .scaledToFit()
            .frame(width: 50)
            .overlay {
                Image(name)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 30)
                    .padding()
            }
            .playSound()
    }
}

#Preview {
    CircleButtonView(name: .ladder)
}
