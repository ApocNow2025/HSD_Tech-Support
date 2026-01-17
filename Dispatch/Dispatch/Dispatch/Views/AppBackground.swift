import SwiftUI

struct AppBackground: View {
    var body: some View {
        LinearGradient(
            stops: [
                .init(color: Color(red: 1, green: 0, blue: 0), location: 0),
                .init(color: Color(red: 0, green: 0, blue: 1), location: 1)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}
