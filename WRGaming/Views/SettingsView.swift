import SwiftUI

struct SettingsView: View {
    @StateObject private var settings = SettingsManager.shared
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            BackgroundView(imageName: .bgMenu)
            
            Color.black.opacity(0.5).ignoresSafeArea()
            
            ZStack {
                Image(.backFrame)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 250)
                    .overlay(alignment: .topTrailing) {
                        CloseButtonView { dismiss() }
                    }
                
                VStack(spacing: 20) {
                    Text("Settings")
                        .silkscreenFont(30, font: .bold)
                    
                    HStack(spacing: 30) {
                        Image(.sound)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 45)
                        
                        // Sounds
                        ToggleButtonView(isEnabled: settings.isSoundEnabled) {
                            settings.toggleSound()
                        }
                    }
                    
                    HStack(spacing: 30) {
                        Image(systemName: "music.note")
                            .font(.system(size: 40, weight: .heavy))
                            .foregroundStyle(.white)
                        
                        // Music
                        ToggleButtonView(isEnabled: settings.isMusicEnabled) {
                            settings.toggleMusic()
                        }
                    }
                }
            }
        }
        .navigationBarBackButtonHidden(true)
    }
}

#Preview {
    SettingsView()
}

// MARK: - ToggleButtonView
struct ToggleButtonView: View {
    
    var isEnabled: Bool
    let action: () -> Void
    
    var body: some View {
        Button {
            action()
        } label: {
            Text(isEnabled ? "On" : "Off")
                .silkscreenFont(30, color: .black)
        }
        .buttonStyle(.plain)
    }
}
