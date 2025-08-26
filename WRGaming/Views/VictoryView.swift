import SwiftUI

struct VictoryView: View {
    let totalCoins: Int
    let totalGems: Int
    let scoreAchieved: Int
    let levelCompleted: Int
    let hasNextLevel: Bool
    let goToMenuAction: () -> Void
    let newGameAction: () -> Void
    
    var body: some View {
        ZStack {
            BackgroundView(imageName: .bg1)
            
            VStack(spacing: 0) {
                // Main container with victory image and rewards
                ZStack {
                    Image(.underlay5)
                        .resizable()
                        .frame(maxWidth: 400, maxHeight: 550)
                    
                    VStack(spacing: 20) {
                        // Victory Image
                        Image(.win)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 180)
                            .padding(.top, 30)
                        
                        // Level Completion Message
                        Text("Level \(levelCompleted) Complete!")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.green)
                            .padding(.bottom, 10)
                        
                        // Rewards Panel
                        VStack(spacing: 15) {
                            Text("Rewards Earned:")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(.bottom, 5)
                            
                            HStack {
                                Image(.coin)
                                    .resizable()
                                    .frame(width: 24, height: 24)
                                Text("Coins:")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.white)
                                Spacer()
                                Text("+\(totalCoins)")
                                    .font(.system(size: 18, weight: .bold))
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
                                Text("+\(totalGems)")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.cyan)
                            }
                            .padding(.horizontal, 30)
                            
                            HStack {
                                Image(.thumbsUp)
                                    .resizable()
                                    .frame(width: 24, height: 24)
                                Text("Score:")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.white)
                                Spacer()
                                Text("\(scoreAchieved)")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.orange)
                            }
                            .padding(.horizontal, 30)
                        }
                        .padding(.vertical, 20)
                        .background(
                            RoundedRectangle(cornerRadius: 15)
                                .fill(Color.black.opacity(0.3))
                        )
                        .padding(.horizontal, 20)
                        
                        // Level Progress Info
                        if hasNextLevel {
                            Text("Next Level Unlocked!")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.green)
                                .padding(.vertical, 10)
                        } else {
                            Text("All Levels Complete!")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.yellow)
                                .padding(.vertical, 10)
                        }
                        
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
                                        .fill(Color.orange.opacity(0.8))
                                )
                            }
                            
                            Button(action: newGameAction) {
                                HStack {
                                    Image(.ladder)
                                        .resizable()
                                        .frame(width: 20, height: 20)
                                    Text(hasNextLevel ? "Next Level" : "Play Again")
                                        .font(.system(size: 16, weight: .semibold))
                                }
                                .foregroundColor(.white)
                                .padding(.horizontal, 25)
                                .padding(.vertical, 12)
                                .background(
                                    RoundedRectangle(cornerRadius: 25)
                                        .fill(Color.green.opacity(0.8))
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
                    
