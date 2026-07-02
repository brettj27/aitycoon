import SwiftUI

enum RetroComputerApp: String, CaseIterable, Identifiable {
    case marketplace = "Marketplace"
    case inventory = "Inventory"
    case bank = "Bank"

    var id: String { rawValue }

    var symbolName: String {
        switch self {
        case .marketplace:
            "storefront"
        case .inventory:
            "shippingbox.fill"
        case .bank:
            "building.columns.fill"
        }
    }

    var tileColors: [Color] {
        switch self {
        case .marketplace:
            [Color(red: 0.97, green: 0.50, blue: 0.20), Color(red: 0.78, green: 0.23, blue: 0.18)]
        case .inventory:
            [Color(red: 0.73, green: 0.48, blue: 0.24), Color(red: 0.48, green: 0.29, blue: 0.14)]
        case .bank:
            [Color(red: 0.33, green: 0.56, blue: 0.96), Color(red: 0.10, green: 0.26, blue: 0.66)]
        }
    }
}

struct MarketplacePreviewItem: Identifiable {
    let id = UUID()
    let icon: String
    let name: String
    let description: String
    let price: Int
}

struct InventoryPreviewItem: Identifiable {
    enum Category: String, CaseIterable, Identifiable {
        case all = "All"
        case equipment = "Equipment"
        case resources = "Resources"

        var id: String { rawValue }
    }

    let id = UUID()
    let icon: String
    let name: String
    let quantity: Int
    let status: String
    let category: Category
}

struct BankPreviewTransaction: Identifiable {
    let id = UUID()
    let name: String
    let amount: String
    let isPositive: Bool
}
