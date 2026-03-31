import SwiftData
import Foundation

@Model
final class Visa {
    var id: UUID
    var countryName: String
    var visaType: String
    var startDate: Date
    var endDate: Date
    var notes: String

    init(countryName: String, visaType: String, startDate: Date, endDate: Date, notes: String = "") {
        self.id = UUID()
        self.countryName = countryName
        self.visaType = visaType
        self.startDate = startDate
        self.endDate = endDate
        self.notes = notes
    }

    var daysRemaining: Int {
        let today = Calendar.current.startOfDay(for: Date())
        let expiry = Calendar.current.startOfDay(for: endDate)
        return max(Calendar.current.dateComponents([.day], from: today, to: expiry).day ?? 0, 0)
    }

    var isExpired: Bool {
        Calendar.current.startOfDay(for: endDate) < Calendar.current.startOfDay(for: Date())
    }

    enum Urgency {
        case safe, warning, critical, expired
    }

    var urgency: Urgency {
        if isExpired { return .expired }
        if daysRemaining <= 7 { return .critical }
        if daysRemaining <= 30 { return .warning }
        return .safe
    }
}
