import Foundation

// !! Change this to your own App Group ID (must match both targets' capability) !!
let appGroupID = "group.com.example.IslandHub"

enum Store {
    static let d = UserDefaults(suiteName: appGroupID) ?? .standard

    static var lat: Double { get { d.object(forKey: "lat") as? Double ?? 43.6532 } set { d.set(newValue, forKey: "lat") } }
    static var lon: Double { get { d.object(forKey: "lon") as? Double ?? -79.3832 } set { d.set(newValue, forKey: "lon") } }
    static var calIDs: [String] { get { d.stringArray(forKey: "calIDs") ?? [] } set { d.set(newValue, forKey: "calIDs") } }
    static var playlistID: String { get { d.string(forKey: "playlistID") ?? "" } set { d.set(newValue, forKey: "playlistID") } }
    static var customTitle: String { get { d.string(forKey: "customTitle") ?? "Focus time" } set { d.set(newValue, forKey: "customTitle") } }
    static var customSubtitle: String { get { d.string(forKey: "customSubtitle") ?? "Back soon" } set { d.set(newValue, forKey: "customSubtitle") } }
}
