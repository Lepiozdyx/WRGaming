import SwiftUI

struct CloseButtonView: View {
    let action: () -> ()
    
    var body: some View {
        Button {
            SettingsManager.shared.playClick()
            action()
        } label: {
            CircleButtonView(name: .x)
        }
    }
}

#Preview {
    CloseButtonView(action: {})
}
