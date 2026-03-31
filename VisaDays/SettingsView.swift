import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("alertDaysInAdvance") private var alertDaysInAdvance = 7
    @Query private var visas: [Visa]

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Stepper(
                        "Alert \(alertDaysInAdvance) day\(alertDaysInAdvance == 1 ? "" : "s") before expiry",
                        value: $alertDaysInAdvance,
                        in: 1...90
                    )
                } header: {
                    Text("Expiry Alerts")
                } footer: {
                    Text("You'll receive a notification \(alertDaysInAdvance) day\(alertDaysInAdvance == 1 ? "" : "s") before each visa expires.")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        rescheduleAll()
                        dismiss()
                    }
                }
            }
        }
    }

    private func rescheduleAll() {
        for visa in visas {
            NotificationService.schedule(for: visa, daysInAdvance: alertDaysInAdvance)
        }
    }
}
