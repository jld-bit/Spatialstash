import SwiftUI

struct PinAttachmentView: View {
    let title: String

    var body: some View {
        GlassCard {
            HStack(spacing: 8) {
                Image(systemName: "shippingbox.fill")
                    .foregroundStyle(Color.cyanAccent)
                Text(title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
            }
        }
        .frame(width: 180)
        .accessibilityLabel("Inventory pin note for \(title)")
    }
}
