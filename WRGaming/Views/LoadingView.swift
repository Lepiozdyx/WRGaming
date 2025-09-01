import SwiftUI

struct LoadingView: View {
    @State private var animateLogo = false
    
    var body: some View {
        ZStack {
            Image(.logo)
                .resizable()
                .scaledToFit()
                .frame(height: 300)
                .scaleEffect(animateLogo ? 1.04 : 0.96)
                .animation(
                    .easeInOut(duration: 0.7).repeatForever(autoreverses: true),
                    value: animateLogo
                )
        }
        .onAppear {
            animateLogo.toggle()
        }
    }
}

#Preview {
    LoadingView()
}
