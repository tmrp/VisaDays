import SwiftUI
import SwiftData

struct VisaListView: View {
    @Query(sort: \Visa.endDate) private var visas: [Visa]
    @Environment(\.modelContext) private var modelContext
    @State private var showingAddVisa = false
    @State private var showingSettings = false

    var body: some View {
        NavigationStack {
            Group {
                if visas.isEmpty {
                    emptyState
                } else {
                    List {
                        ForEach(visas) { visa in
                            NavigationLink(destination: VisaDetailView(visa: visa)) {
                                VisaRowView(visa: visa)
                            }
                        }
                        .onDelete(perform: deleteVisas)
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("VisaDays")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button { showingSettings = true } label: {
                        Image(systemName: "gear")
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showingAddVisa = true } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddVisa) {
                AddEditVisaView()
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "doc.plaintext")
                .font(.system(size: 56))
                .foregroundStyle(.secondary)
            Text("No Visas")
                .font(.title2.bold())
            Text("Tap + to add your first visa")
                .foregroundStyle(.secondary)
        }
    }

    private func deleteVisas(at offsets: IndexSet) {
        for index in offsets {
            let visa = visas[index]
            NotificationService.cancel(visaID: visa.id)
            modelContext.delete(visa)
        }
    }
}
