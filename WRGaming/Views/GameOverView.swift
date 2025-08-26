import SwiftUI

struct GameOverView: View {
    let waveReached: Int
    let totalCoins: Int
    let totalGems: Int
    let goToMenuAction: () -> Void
    let restartAction: () -> Void
    
    var body: some View {
        ZStack {
            BackgroundView(imageName: .bg2)
            
            VStack(spacing: 0) {
                // Main container with defeat image and stats
                ZStack {
                    Image(.underlay5)
                        .resizable()
                        .frame(maxWidth: 400, maxHeight: 500)
                    
                    VStack(spacing: 20) {
                        // Defeat Image
                        Image(.lose)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 180)
                            .padding(.top, 30)
                        
                        // Statistics Panel
                        VStack(spacing: 15) {
                            HStack {
                                Text("Wave Reached:")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.white)
                                Spacer()
                                Text("\(waveReached)")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.yellow)
                            }
                            .padding(.horizontal, 30)
                            
                            HStack {
                                Image(.coin)
                                    .resizable()
                                    .frame(width: 24, height: 24)
                                Text("Coins:")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.white)
                                Spacer()
                                Text("\(totalCoins)")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.yellow)
                            }
                            .padding(.horizontal, 30)
                            
                            HStack {
                                Image(.gem1)
                                    .resizable()
                                    .frame(width: 24, height: 24)
                                Text("Gems:")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.white)
                                Spacer()
                                Text("\(totalGems)")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.cyan)
                            }
                            .padding(.horizontal, 30)
                        }
                        .padding(.vertical, 20)
                        .background(
                            RoundedRectangle(cornerRadius: 15)
                                .fill(Color.black.opacity(0.3))
                        )
                        .padding(.horizontal, 20)
                        
                        // Action Buttons
                        HStack(spacing: 30) {
                            Button(action: goToMenuAction) {
                                HStack {
                                    Image(.home)
                                        .resizable()
                                        .frame(width: 20, height: 20)
                                    Text("Home")
                                        .font(.system(size: 16, weight: .semibold))
                                }
                                .foregroundColor(.white)
                                .padding(.horizontal, 25)
                                .padding(.vertical, 12)
                                .background(
                                    RoundedRectangle(cornerRadius: 25)
                                        .fill(Color.red.opacity(0.8))
                                )
                            }
                            
                            Button(action: restartAction) {
                                HStack {
                                    Image(.restart)
                                        .resizable()
                                        .frame(width: 20, height: 20)
                                    Text("Restart")
                                        .font(.system(size: 16, weight: .semibold))
                                }
                                .foregroundColor(.white)
                                .padding(.horizontal, 25)
                                .padding(.vertical, 12)
                                .background(
                                    RoundedRectangle(cornerRadius: 25)
                                        .fill(Color.blue.opacity(0.8))
                                )
                            }
                        }
                        .padding(.bottom, 30)
                    }
                }
                .padding()
            }
        }
    }
}
