import SwiftUI

struct MarketplacePreviewView: View {
    // Temporary mock marketplace data for overlay design only.
    private static let items: [MarketplacePreviewItem] = [
        MarketplacePreviewItem(
            icon: "laptopcomputer",
            name: "Used Laptop",
            description: "A basic computer for a new employee.",
            price: 250
        ),
        MarketplacePreviewItem(
            icon: "cloud.fill",
            name: "Cloud Compute Credits",
            description: "Temporary compute capacity for model training.",
            price: 100
        ),
        MarketplacePreviewItem(
            icon: "chair.lounge.fill",
            name: "Office Chair",
            description: "Improves the workspace setup.",
            price: 75
        ),
        MarketplacePreviewItem(
            icon: "hammer.fill",
            name: "Developer Toolkit",
            description: "Basic software tools for product development.",
            price: 150
        )
    ]

    @State private var purchasedItemIDs: Set<UUID> = []

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Marketplace")
                        .font(.system(size: 18, weight: .heavy))
                        .foregroundStyle(Color(red: 0.12, green: 0.14, blue: 0.18))

                    Text("Preview catalog")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Color(red: 0.38, green: 0.39, blue: 0.42))
                }

                Spacer()

                Text("Available Cash: $500")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 6)
                    .background(Color(red: 0.04, green: 0.35, blue: 0.12), in: RoundedRectangle(cornerRadius: 4, style: .continuous))
            }

            VStack(spacing: 8) {
                ForEach(Self.items) { item in
                    MarketplaceItemRow(
                        item: item,
                        isPurchased: purchasedItemIDs.contains(item.id),
                        onBuy: {
                            purchasedItemIDs.insert(item.id)
                        }
                    )
                }
            }
        }
    }
}

private struct MarketplaceItemRow: View {
    let item: MarketplacePreviewItem
    let isPurchased: Bool
    let onBuy: () -> Void

    var body: some View {
        HStack(spacing: 9) {
            Image(systemName: item.icon)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 36, height: 36)
                .background(Color(red: 0.13, green: 0.38, blue: 0.86), in: RoundedRectangle(cornerRadius: 5, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 5).stroke(Color.white.opacity(0.45), lineWidth: 1))

            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Color(red: 0.10, green: 0.11, blue: 0.14))

                Text(item.description)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(Color(red: 0.38, green: 0.39, blue: 0.42))
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 8)

            VStack(alignment: .trailing, spacing: 5) {
                Text("$\(item.price)")
                    .font(.system(size: 12, weight: .heavy))
                    .foregroundStyle(Color(red: 0.07, green: 0.34, blue: 0.10))

                Button(action: onBuy) {
                    Text(isPurchased ? "Purchased" : "Buy")
                        .font(.system(size: 11, weight: .heavy))
                        .foregroundStyle(.white)
                        .frame(minWidth: 72, minHeight: 28)
                        .background(
                            isPurchased ? Color(red: 0.39, green: 0.46, blue: 0.52) : Color(red: 0.12, green: 0.44, blue: 0.92),
                            in: RoundedRectangle(cornerRadius: 4, style: .continuous)
                        )
                        .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.white.opacity(0.38), lineWidth: 1))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(isPurchased ? "Purchased" : "Buy") \(item.name)")
            }
        }
        .padding(8)
        .background(Color.white.opacity(0.72), in: RoundedRectangle(cornerRadius: 5, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 5).stroke(Color.black.opacity(0.16), lineWidth: 1))
    }
}
