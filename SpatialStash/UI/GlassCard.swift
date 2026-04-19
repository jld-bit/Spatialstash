import SwiftUI

struct GlassCard<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(14)
            .background(.ultraThinMaterial.opacity(0.9), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.cyanAccent.opacity(0.65), lineWidth: 1)
            )
            .shadow(color: Color.cyanAccent.opacity(0.25), radius: 18, x: 0, y: 8)
    }
}

extension Color {
    static let cyanAccent = Color(red: 0, green: 229 / 255, blue: 1)
}
