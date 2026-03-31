import SwiftUI
import SwiftData

struct AddEditVisaView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @AppStorage("alertDaysInAdvance") private var alertDaysInAdvance = 7

    var existingVisa: Visa?

    @State private var countryName = ""
    @State private var visaType = "Tourist"
    @State private var startDate = Date()
    @State private var endDate = Calendar.current.date(byAdding: .day, value: 90, to: Date()) ?? Date()
    @State private var notes = ""

    private let visaTypes = ["Tourist", "Business", "Work", "Student", "Transit", "Other"]
    private var isEditing: Bool { existingVisa != nil }
    private var isSaveDisabled: Bool { countryName.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        NavigationStack {
            Form {
                Section("Country") {
                    TextField("Country name", text: $countryName)
                }

                Section("Visa Type") {
                    Picker("Type", selection: $visaType) {
                        ForEach(visaTypes, id: \.self) { Text($0).tag($0) }
                    }
                    .pickerStyle(.menu)
                }

                Section("Dates") {
                    DatePicker("Start date", selection: $startDate, displayedComponents: .date)
                    DatePicker("End date", selection: $endDate, in: startDate..., displayedComponents: .date)
                }

                Section("Notes") {
                    TextField("Optional notes", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle(isEditing ? "Edit Visa" : "Add Visa")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .disabled(isSaveDisabled)
                }
            }
            .onAppear(perform: populateIfEditing)
        }
    }

    private func populateIfEditing() {
        guard let visa = existingVisa else { return }
        countryName = visa.countryName
        visaType = visa.visaType
        startDate = visa.startDate
        endDate = visa.endDate
        notes = visa.notes
    }

    private func save() {
        let trimmedName = countryName.trimmingCharacters(in: .whitespaces)
        if let visa = existingVisa {
            visa.countryName = trimmedName
            visa.visaType = visaType
            visa.startDate = startDate
            visa.endDate = endDate
            visa.notes = notes
            NotificationService.schedule(for: visa, daysInAdvance: alertDaysInAdvance)
        } else {
            let visa = Visa(countryName: trimmedName, visaType: visaType, startDate: startDate, endDate: endDate, notes: notes)
            modelContext.insert(visa)
            NotificationService.schedule(for: visa, daysInAdvance: alertDaysInAdvance)
        }
        dismiss()
    }
}
