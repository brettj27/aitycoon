import SwiftUI

struct InventoryPreviewView: View {
    // Temporary mock inventory data for overlay design only.
    private static let items: [InventoryPreviewItem] = [
        InventoryPreviewItem(icon: "laptopcomputer", name: "Dorm Laptop", quantity: 2, status: "In Use", category: .equipment),
        InventoryPreviewItem(icon: "cloud.fill", name: "Student Cloud Credits", quantity: 100, status: "Available", category: .resources),
        InventoryPreviewItem(icon: "book.closed.fill", name: "Notebook", quantity: 3, status: "Available", category: .resources),
        InventoryPreviewItem(icon: "cup.and.saucer.fill", name: "Coffee Maker", quantity: 1, status: "Active", category: .equipment)
    ]

    @State private var selectedCategory: InventoryPreviewItem.Category = .all

    private var filteredItems: [InventoryPreviewItem] {
        guard selectedCategory != .all else { return Self.items }
        return Self.items.filter { $0.category == selectedCategory }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Inventory")
                        .font(.system(size: 18, weight: .heavy))
                        .foregroundStyle(Color(red: 0.12, green: 0.14, blue: 0.18))

                    Text("Mock company-owned items")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Color(red: 0.38, green: 0.39, blue: 0.42))
                }

                Spacer()
            }

            HStack(spacing: 5) {
                ForEach(InventoryPreviewItem.Category.allCases) { category in
                    Button {
                        selectedCategory = category
                    } label: {
                        Text(category.rawValue)
                            .font(.system(size: 11, weight: .heavy))
                            .foregroundStyle(selectedCategory == category ? .white : Color(red: 0.12, green: 0.20, blue: 0.44))
                            .frame(minHeight: 30)
                            .padding(.horizontal, 9)
                            .background(
                                selectedCategory == category ? Color(red: 0.15, green: 0.40, blue: 0.90) : Color.white.opacity(0.72),
                                in: RoundedRectangle(cornerRadius: 4, style: .continuous)
                            )
                            .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.black.opacity(0.18), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
            }

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 170), spacing: 8)], spacing: 8) {
                ForEach(filteredItems) { item in
                    InventoryItemCard(item: item)
                }
            }
        }
    }
}

private struct InventoryItemCard: View {
    let item: InventoryPreviewItem

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: item.icon)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 34, height: 34)
                    .background(iconColor, in: RoundedRectangle(cornerRadius: 5, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 5).stroke(Color.white.opacity(0.45), lineWidth: 1))

                VStack(alignment: .leading, spacing: 2) {
                    Text(item.name)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Color(red: 0.10, green: 0.11, blue: 0.14))
                        .lineLimit(2)

                    Text(item.category.rawValue)
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(Color(red: 0.42, green: 0.43, blue: 0.46))
                }
            }

            HStack {
                Label("Qty \(item.quantity)", systemImage: "number")
                    .font(.system(size: 11, weight: .semibold))

                Spacer()

                Text(item.status)
                    .font(.system(size: 10, weight: .heavy))
                    .foregroundStyle(statusColor)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 4)
                    .background(statusColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 4, style: .continuous))
            }
            .foregroundStyle(Color(red: 0.26, green: 0.27, blue: 0.30))
        }
        .padding(9)
        .background(Color.white.opacity(0.74), in: RoundedRectangle(cornerRadius: 5, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 5).stroke(Color.black.opacity(0.16), lineWidth: 1))
    }

    private var iconColor: Color {
        switch item.category {
        case .all:
            Color.gray
        case .equipment:
            Color(red: 0.16, green: 0.37, blue: 0.84)
        case .resources:
            Color(red: 0.16, green: 0.52, blue: 0.20)
        }
    }

    private var statusColor: Color {
        switch item.status {
        case "In Use", "Active":
            Color(red: 0.05, green: 0.38, blue: 0.12)
        default:
            Color(red: 0.18, green: 0.30, blue: 0.64)
        }
    }
}
