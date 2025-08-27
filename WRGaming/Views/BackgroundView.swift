import SwiftUI

struct BackgroundView: View {
    var imageName: ImageResource = .bgMenu
    
    var body: some View {
        Image(imageName)
            .resizable()
            .ignoresSafeArea()
    }
}

#Preview {
    BackgroundView(imageName: .bgMenu)
}
