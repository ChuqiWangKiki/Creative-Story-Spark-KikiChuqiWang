import SwiftUI

extension Color {
    init(hex: UInt) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

struct Choice: Identifiable {
    let name: String
    let imageName: String
    let symbol: String
    let colors: [Color]
    var id: String { name }

    static let seeYourself = "See yourself in the story"

    static let settings: [Choice] = [
        Choice(name: "Future City", imageName: "Future City", symbol: "building.2.fill", colors: [Color(hex: 0x6FA8DC), Color(hex: 0x3B6EA5)]),
        Choice(name: "Magic Forest", imageName: "Magic Forest", symbol: "leaf.fill", colors: [Color(hex: 0x1E4A47), Color(hex: 0x2E6B4C)]),
        Choice(name: "Under the sea", imageName: "Under the sea", symbol: "fish.fill", colors: [Color(hex: 0x3FA7C9), Color(hex: 0x174A7A)]),
        Choice(name: "Video Game", imageName: "Video Game", symbol: "gamecontroller.fill", colors: [Color(hex: 0x2A1F5C), Color(hex: 0x5B3FA0)]),
        Choice(name: "Space", imageName: "Space", symbol: "moon.stars.fill", colors: [Color(hex: 0x0E1430), Color(hex: 0x2A2457)])
    ]

    static let featuredCharacter = Choice(name: seeYourself, imageName: seeYourself, symbol: "person.2.fill", colors: [Color(hex: 0xFDE3C2), Color(hex: 0xF2B58A)])

    static let characters: [Choice] = [
        Choice(name: "Dinosaur", imageName: "Dinosaur", symbol: "leaf.fill", colors: [Color(hex: 0xD8F0C8), Color(hex: 0x7BB061)]),
        Choice(name: "Astronaut", imageName: "Astronaut", symbol: "person.fill", colors: [Color(hex: 0xDDE6F5), Color(hex: 0x8DB6E6)]),
        Choice(name: "Wizard", imageName: "Wizard", symbol: "wand.and.stars", colors: [Color(hex: 0xE6DAFF), Color(hex: 0x8C74C9)]),
        Choice(name: "Robot", imageName: "Robot", symbol: "cpu", colors: [Color(hex: 0xCFE0F2), Color(hex: 0x8DB6E6)]),
        Choice(name: "Talking Cat", imageName: "Talking Cat", symbol: "cat.fill", colors: [Color(hex: 0xF8E3C8), Color(hex: 0xF0B97E)])
    ]

    static func find(_ name: String) -> Choice? {
        ([featuredCharacter] + settings + characters).first { $0.name == name }
    }
}
