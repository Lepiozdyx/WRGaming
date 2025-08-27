import SwiftUI

struct LoadingView: View {
    
    @State private var progressBar: CGFloat = 0
    
    var body: some View {
        ZStack {
            
            
            Image(.hpFrame)
                .resizable()
                .frame(width: 250, height: 30)
                .background(alignment: .leading) {
                    Rectangle()
                        .fill(.yellow)
                        .frame(width: progressBar * 240, height: 20)
                        .padding(.horizontal, 5)
                }
        }
        .onAppear {
            withAnimation(.linear(duration: 1)) {
                progressBar = 1
            }
        }
    }
}

#Preview {
    LoadingView()
}
