import SwiftUI

struct GameOverView: View {
    
    var isVictory: Bool
    
    let goToMenuAction: () -> ()
    let tryAgainAction: () -> ()
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.5).ignoresSafeArea()
            
            ZStack {
                Image(.backFrame)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 200)
                    .overlay(alignment: .bottom) {
                        HStack(spacing: 40) {
                            Button {
                                goToMenuAction()
                            } label: {
                                CircleButtonView(name: .home)
                            }
                            
                            Button {
                                tryAgainAction()
                            } label: {
                                CircleButtonView(name: .restart)
                            }
                        }
                    }
                
                VStack(spacing: 20) {
                    Text(isVictory ? "win" : "Game over")
                        .silkscreenFont(30, font: .bold)
                    
                    if isVictory {
                        HStack {
                            Text("Score: ")
                                .silkscreenFont(22, color: .black)
                            
                            // TODO: Current game coins score
                            Text("100")
                                .silkscreenFont(22, color: .black)
                        }
                    }
                }
                .padding(.bottom, 40)
            }
        }
    }
}

#Preview {
    GameOverView(isVictory: true, goToMenuAction: {}, tryAgainAction: {})
}
