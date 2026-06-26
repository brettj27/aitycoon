import Combine
import Foundation

enum CompanyStage {
    case dormRoom
}

final class GameState: ObservableObject {
    @Published var companyName: String
    @Published var cash: Int
    @Published var companyStage: CompanyStage

    init(
        companyName: String = "Dorm Room Labs",
        cash: Int = 500,
        companyStage: CompanyStage = .dormRoom
    ) {
        self.companyName = companyName
        self.cash = cash
        self.companyStage = companyStage
    }
}
