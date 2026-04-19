import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \InventoryPin.createdAt) private var pins: [InventoryPin]

    @State private var selectedPin: InventoryPin?
    @State private var draftItemText = ""

    var body: some View {
        ZStack {
            InventoryARView(selectedPin: $selectedPin, modelContext: modelContext, pins: pins)
                .ignoresSafeArea()

            VStack {
                topHUD
                Spacer()
                disclaimer
            }
            .padding()

            if let selectedPin {
                popup(for: selectedPin)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .padding()
            }
        }
        .background(.black)
        .animation(.spring(response: 0.3, dampingFraction: 0.85), value: selectedPin?.id)
    }

    private var topHUD: some View {
        GlassCard {
            HStack(spacing: 10) {
                Image(systemName: "arkit")
                    .foregroundStyle(Color.cyanAccent)
                Text("SpatialStash")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.white)
                Spacer()
                Text("Pins: \(pins.count)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
            }
        }
    }

    private var disclaimer: some View {
        GlassCard {
            Text("Educational use only. AR accuracy depends on lighting conditions and LiDAR availability. Avoid protected branding in labels.")
                .font(.caption.weight(.medium))
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func popup(for pin: InventoryPin) -> some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(pin.title)
                        .font(.title3.weight(.bold))
                        .foregroundStyle(.white)
                    Spacer()
                    Button {
                        selectedPin = nil
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(Color.cyanAccent)
                            .font(.title3)
                    }
                    .buttonStyle(.plain)
                }

                Text("Contents")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.cyanAccent)

                if pin.items.isEmpty {
                    Text("No items saved.")
                        .foregroundStyle(.white.opacity(0.85))
                } else {
                    ForEach(pin.items, id: \.self) { item in
                        HStack(spacing: 8) {
                            Circle().fill(Color.cyanAccent).frame(width: 7, height: 7)
                            Text(item)
                                .foregroundStyle(.white)
                        }
                    }
                }

                HStack {
                    TextField("Add item", text: $draftItemText)
                        .textFieldStyle(.plain)
                        .padding(8)
                        .background(Color.white.opacity(0.15), in: RoundedRectangle(cornerRadius: 8))
                        .foregroundStyle(.white)

                    Button("Save") {
                        let trimmed = draftItemText.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !trimmed.isEmpty else { return }
                        pin.items.append(trimmed)
                        try? modelContext.save()
                        draftItemText = ""
                    }
                    .font(.subheadline.weight(.bold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.cyanAccent, in: RoundedRectangle(cornerRadius: 10))
                    .foregroundStyle(.black)
                }
            }
        }
        .frame(maxWidth: 420)
        .accessibilityElement(children: .contain)
    }
}
