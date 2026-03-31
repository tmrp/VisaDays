import SwiftUI
import MapKit
import UIKit

struct VisaDetailView: View {
    @Environment(\.openURL) private var openURL
    @AppStorage("alertDaysInAdvance") private var alertDaysInAdvance = 7
    @State private var showingEditSheet = false
    @State private var locationService = LocationService()
    @State private var borderCrossings: [MKMapItem] = []
    @State private var immigrationOffices: [MKMapItem] = []
    @State private var isLoadingLocations = false
    @State private var hasLoadedLocations = false
    @State private var mapCameraPosition: MapCameraPosition = .automatic

    let visa: Visa

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                countdownCard
                datesCard
                if !visa.notes.isEmpty { notesCard }
                nearbyLocationsSection
            }
            .padding()
        }
        .navigationTitle(visa.countryName)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Edit") { showingEditSheet = true }
            }
        }
        .sheet(isPresented: $showingEditSheet) {
            AddEditVisaView(existingVisa: visa)
        }
        .onAppear {
            locationService.requestLocation()
            tryLoadLocations()
        }
        .onChange(of: locationService.userLocation) {
            tryLoadLocations()
        }
    }

    // MARK: - Countdown Card

    private var countdownCard: some View {
        VStack(spacing: 6) {
            if visa.isExpired {
                Text("Expired")
                    .font(.system(size: 56, weight: .bold, design: .rounded))
                    .foregroundStyle(.secondary)
            } else {
                Text("\(visa.daysRemaining)")
                    .font(.system(size: 80, weight: .bold, design: .rounded))
                    .foregroundStyle(urgencyColor)
                Text("days remaining")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }
            Text("Expires \(visa.endDate.formatted(date: .long, time: .omitted))")
                .font(.caption)
                .foregroundStyle(.tertiary)
                .padding(.top, 2)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .background(urgencyColor.opacity(0.08), in: RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Dates Card

    private var datesCard: some View {
        VStack(spacing: 0) {
            row(label: "Visa Type", value: visa.visaType)
            Divider().padding(.leading, 16)
            row(label: "Start Date", value: visa.startDate.formatted(date: .long, time: .omitted))
            Divider().padding(.leading, 16)
            row(label: "End Date", value: visa.endDate.formatted(date: .long, time: .omitted))
        }
        .background(Color(UIColor.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
    }

    private func row(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .multilineTextAlignment(.trailing)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    // MARK: - Notes Card

    private var notesCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Notes")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 4)
            Text(visa.notes)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(Color(UIColor.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
        }
    }

    // MARK: - Nearby Locations

    private var nearbyLocationsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Nearby Locations")
                .font(.headline)

            if locationService.authorizationStatus == .denied || locationService.authorizationStatus == .restricted {
                locationDeniedView
            } else {
                ZStack(alignment: .center) {
                    mapView
                    if isLoadingLocations {
                        ProgressView()
                            .padding(10)
                            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
                    }
                }
                if !immigrationOffices.isEmpty || !borderCrossings.isEmpty {
                    legend
                }
            }
        }
    }

    private var mapView: some View {
        Map(position: $mapCameraPosition) {
            if let coord = locationService.userLocation?.coordinate {
                Annotation("You", coordinate: coord) {
                    Image(systemName: "person.circle.fill")
                        .font(.title2)
                        .foregroundStyle(.blue)
                        .background(Circle().fill(.white).padding(-2))
                        .shadow(radius: 2)
                }
            }
            ForEach(immigrationOffices, id: \.self) { item in
                Annotation(item.name ?? "Immigration", coordinate: item.placemark.coordinate) {
                    mapPin(systemImage: "building.2.fill", color: .purple)
                }
            }
            ForEach(borderCrossings, id: \.self) { item in
                Annotation(item.name ?? "Border", coordinate: item.placemark.coordinate) {
                    mapPin(systemImage: "arrow.left.arrow.right.circle.fill", color: .orange)
                }
            }
        }
        .frame(height: 300)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func mapPin(systemImage: String, color: Color) -> some View {
        Image(systemName: systemImage)
            .font(.title3)
            .foregroundStyle(color)
            .padding(6)
            .background(Circle().fill(.white))
            .shadow(radius: 2)
    }

    private var legend: some View {
        HStack(spacing: 20) {
            Label("Immigration Office", systemImage: "building.2.fill")
                .foregroundStyle(.purple)
            Label("Border Crossing", systemImage: "arrow.left.arrow.right.circle.fill")
                .foregroundStyle(.orange)
        }
        .font(.caption)
        .frame(maxWidth: .infinity, alignment: .center)
    }

    private var locationDeniedView: some View {
        VStack(spacing: 12) {
            Image(systemName: "location.slash.fill")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
            Text("Location Access Required")
                .font(.headline)
            Text("Enable location in Settings to see nearby border crossings and immigration offices.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .font(.callout)
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    openURL(url)
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(UIColor.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Helpers

    private var urgencyColor: Color {
        switch visa.urgency {
        case .safe: .green
        case .warning: .orange
        case .critical: .red
        case .expired: .secondary
        }
    }

    private func tryLoadLocations() {
        guard !hasLoadedLocations, let location = locationService.userLocation else { return }
        hasLoadedLocations = true
        Task { await loadNearbyLocations(near: location) }
    }

    private func loadNearbyLocations(near location: CLLocation) async {
        isLoadingLocations = true
        defer { isLoadingLocations = false }

        async let offices = locationService.searchNearby(query: "immigration office", near: location)
        async let borders = locationService.searchNearby(query: "border crossing", near: location)
        (immigrationOffices, borderCrossings) = await (offices, borders)

        mapCameraPosition = .automatic
    }
}
