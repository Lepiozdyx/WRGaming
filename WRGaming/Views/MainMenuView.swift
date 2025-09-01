import SwiftUI

struct MainMenuView: View {
    
    @StateObject private var gemManager = GemManager.shared
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var settings = SettingsManager.shared
    
    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundView()
                
                VStack {
                    HStack(alignment: .top) {
                        ScoreboardView(value: gemManager.totalGems, icon: .gems)
                        
                        Spacer()
                        
                        VStack(spacing: 20) {
                            // SettingsView
                            NavigationLink(destination: SettingsView()) {
                                CircleButtonView(name: .gear)
                            }
                            
                            // LadderView
                            NavigationLink(destination: LadderView() ) {
                                CircleButtonView(name: .ladder)
                            }
                        }
                    }
                    Spacer()
                }
                .padding()
                
                HStack {
                    Spacer()
                    Spacer()
                    VStack(spacing: 15) {
                        // GameView
                        NavigationLink(destination: GameView()) {
                            MenuButtonView(name: "Play")
                        }
                        
                        // UpgradeView
                        NavigationLink(destination: UpgradeView()) {
                            MenuButtonView(name: "Shop")
                        }
                        
                        // AchievementsView
                        NavigationLink(destination: AchievementsView()) {
                            MenuButtonView(name: "Awards")
                        }
                    }
                    Spacer()
                }
                .padding()
            }
        }
        .onAppear {
            OrientationManager.shared.lockLandscape()
            settings.playBackgroundMusic()
        }
        .onChange(of: scenePhase) { newPhase in
            switch newPhase {
            case .active:
                OrientationManager.shared.lockLandscape()
                settings.playBackgroundMusic()
            case .background, .inactive:
                settings.stopBackgroundMusic()
            @unknown default:
                break
            }
        }
    }
}

#Preview {
    MainMenuView()
}
