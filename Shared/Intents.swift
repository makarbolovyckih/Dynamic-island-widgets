import AppIntents

struct ShowIslandIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Show on Dynamic Island"
    static let isDiscoverable = false

    @Parameter(title: "Mode", default: .weather) var mode: IslandMode

    init() {}
    init(mode: IslandMode) { self.mode = mode }

    func perform() async throws -> some IntentResult {
        await IslandController.show(mode)
        return .result()
    }
}

struct EndIslandIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Hide Dynamic Island"
    static let isDiscoverable = false
    init() {}
    func perform() async throws -> some IntentResult {
        await IslandController.end()
        return .result()
    }
}
