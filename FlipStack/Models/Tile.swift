import Foundation

enum TileColor: String, CaseIterable, Equatable, Hashable {
    case red
    case blue
    case green
    case yellow
    case purple
    case orange
    case teal
}

struct Tile: Identifiable, Equatable, Hashable {
    let id: UUID
    let color: TileColor

    init(color: TileColor, id: UUID = UUID()) {
        self.id = id
        self.color = color
    }
}
