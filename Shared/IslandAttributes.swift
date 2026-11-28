import ActivityKit
import AppIntents

enum IslandMode: String, AppEnum, Codable, CaseIterable {
    case weather, calendar, music, custom

    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Island Mode"
    static let caseDisplayRepresentations: [IslandMode: DisplayRepresentation] = [
        .weather: "Weather", .calendar: "Calendar", .music: "Music", .custom: "Custom Note"
    ]
}

struct IslandAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var mode: IslandMode
        var symbol: String
        var title: String
        var subtitle: String
        var trailing: String
    }
}
