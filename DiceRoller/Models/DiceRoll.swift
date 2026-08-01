import Foundation

/// One completed dice roll shown in the optional history list.
struct DiceRoll: Identifiable, Equatable {
    let id = UUID()
    let value: Int
    let rolledAt: Date

    var face: String {
        switch value {
        case 1: return "⚀"
        case 2: return "⚁"
        case 3: return "⚂"
        case 4: return "⚃"
        case 5: return "⚄"
        case 6: return "⚅"
        default: return "?"
        }
    }
}
