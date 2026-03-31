import SwiftUI

struct VisaRowView: View {
    let visa: Visa

    var body: some View {
        HStack(spacing: 14) {
            Circle()
                .fill(urgencyColor)
                .frame(width: 10, height: 10)

            VStack(alignment: .leading, spacing: 2) {
                Text(visa.countryName)
                    .font(.headline)
                Text(visa.visaType)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if visa.isExpired {
                Text("Expired")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                VStack(alignment: .trailing, spacing: 0) {
                    Text("\(visa.daysRemaining)")
                        .font(.title2.bold())
                        .foregroundStyle(urgencyColor)
                    Text("days left")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
    }

    private var urgencyColor: Color {
        switch visa.urgency {
        case .safe: .green
        case .warning: .orange
        case .critical: .red
        case .expired: .secondary
        }
    }
}
