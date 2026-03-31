import SwiftUI
import SwiftData

@main
struct VisaDaysApp: App {
    init() {
        Task { await NotificationService.requestPermission() }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: Visa.self)
    }
}
