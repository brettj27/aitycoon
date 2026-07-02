import SwiftUI

struct BankPreviewView: View {
    // Temporary mock financial data for overlay design only.
    private static let transactions: [BankPreviewTransaction] = [
        BankPreviewTransaction(name: "Starting Funds", amount: "+$500", isPositive: true),
        BankPreviewTransaction(name: "Domain Registration", amount: "-$15", isPositive: false),
        BankPreviewTransaction(name: "Student Cloud Credit", amount: "$0", isPositive: true)
    ]

    @State private var confirmationMessage: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Bank")
                        .font(.system(size: 18, weight: .heavy))
                        .foregroundStyle(Color(red: 0.12, green: 0.14, blue: 0.18))

                    Text("Preview account summary")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Color(red: 0.38, green: 0.39, blue: 0.42))
                }

                Spacer()

                HStack(spacing: 6) {
                    BankActionButton(title: "Deposit") {
                        confirmationMessage = "Deposit preview opened"
                    }
                    .accessibilityLabel("Deposit button")

                    BankActionButton(title: "Transfer") {
                        confirmationMessage = "Transfer preview opened"
                    }
                    .accessibilityLabel("Transfer button")
                }
            }

            if let confirmationMessage {
                Text(confirmationMessage)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Color(red: 0.05, green: 0.36, blue: 0.12))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(Color(red: 0.82, green: 0.95, blue: 0.78), in: RoundedRectangle(cornerRadius: 4, style: .continuous))
                    .transition(.opacity)
            }

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 125), spacing: 8)], spacing: 8) {
                BankMetricCard(title: "Current Balance", value: "$500", color: Color(red: 0.05, green: 0.39, blue: 0.13))
                BankMetricCard(title: "Monthly Revenue", value: "$0", color: Color(red: 0.16, green: 0.38, blue: 0.88))
                BankMetricCard(title: "Monthly Expenses", value: "$0", color: Color(red: 0.70, green: 0.20, blue: 0.15))
                BankMetricCard(title: "Runway", value: "Not Calculated", color: Color(red: 0.44, green: 0.36, blue: 0.24))
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Cash Flow Preview")
                    .font(.system(size: 12, weight: .heavy))
                    .foregroundStyle(Color(red: 0.12, green: 0.14, blue: 0.18))

                HStack(alignment: .bottom, spacing: 8) {
                    ForEach([0.40, 0.58, 0.52, 0.70, 0.62], id: \.self) { height in
                        RoundedRectangle(cornerRadius: 2, style: .continuous)
                            .fill(Color(red: 0.19, green: 0.47, blue: 0.92))
                            .frame(width: 18, height: 58 * height)
                    }

                    Spacer()

                    VStack(alignment: .leading, spacing: 5) {
                        Label("Revenue", systemImage: "arrow.up.right")
                            .foregroundStyle(Color(red: 0.05, green: 0.39, blue: 0.13))
                        Label("Expenses", systemImage: "arrow.down.right")
                            .foregroundStyle(Color(red: 0.70, green: 0.20, blue: 0.15))
                    }
                    .font(.system(size: 10, weight: .bold))
                }
                .frame(maxWidth: .infinity)
                .padding(9)
                .background(Color.white.opacity(0.70), in: RoundedRectangle(cornerRadius: 5, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 5).stroke(Color.black.opacity(0.16), lineWidth: 1))
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Transaction History")
                    .font(.system(size: 12, weight: .heavy))
                    .foregroundStyle(Color(red: 0.12, green: 0.14, blue: 0.18))

                ForEach(Self.transactions) { transaction in
                    HStack {
                        Text(transaction.name)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Color(red: 0.18, green: 0.19, blue: 0.22))

                        Spacer()

                        Text(transaction.amount)
                            .font(.system(size: 12, weight: .heavy))
                            .foregroundStyle(transaction.isPositive ? Color(red: 0.05, green: 0.39, blue: 0.13) : Color(red: 0.70, green: 0.20, blue: 0.15))
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 7)
                    .background(Color.white.opacity(0.68), in: RoundedRectangle(cornerRadius: 4, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.black.opacity(0.12), lineWidth: 1))
                }
            }
        }
    }
}

private struct BankMetricCard: View {
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(Color(red: 0.40, green: 0.41, blue: 0.44))
                .lineLimit(1)

            Text(value)
                .font(.system(size: 14, weight: .heavy))
                .foregroundStyle(color)
                .lineLimit(1)
                .minimumScaleFactor(0.78)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(9)
        .background(Color.white.opacity(0.72), in: RoundedRectangle(cornerRadius: 5, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 5).stroke(Color.black.opacity(0.16), lineWidth: 1))
    }
}

private struct BankActionButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 11, weight: .heavy))
                .foregroundStyle(.white)
                .frame(minWidth: 70, minHeight: 30)
                .background(Color(red: 0.11, green: 0.35, blue: 0.86), in: RoundedRectangle(cornerRadius: 4, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.white.opacity(0.38), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}
