import SwiftUI
import SwiftData

@main
struct SpatialStashApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [InventoryPin.self])
    }
}
