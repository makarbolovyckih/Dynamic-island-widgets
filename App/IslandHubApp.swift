import SwiftUI
import EventKit
import MediaPlayer
import CoreLocation

@main
struct IslandHubApp: App {
    var body: some Scene { WindowGroup { ContentView() } }
}

final class LocationFetcher: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var label = String(format: "%.3f, %.3f", Store.lat, Store.lon)
    private let mgr = CLLocationManager()
    override init() { super.init(); mgr.delegate = self }
    func fetch() { mgr.requestWhenInUseAuthorization(); mgr.requestLocation() }
    func locationManager(_ m: CLLocationManager, didUpdateLocations locs: [CLLocation]) {
        guard let l = locs.last else { return }
        Store.lat = l.coordinate.latitude; Store.lon = l.coordinate.longitude
        label = String(format: "%.3f, %.3f", Store.lat, Store.lon)
    }
    func locationManager(_ m: CLLocationManager, didFailWithError error: Error) {}
}

struct ContentView: View {
    @StateObject private var loc = LocationFetcher()
    @State private var calendars: [EKCalendar] = []
    @State private var selectedCals = Set(Store.calIDs)
    @State private var playlists: [MPMediaPlaylist] = []
    @State private var playlistID = Store.playlistID
    @State private var title = Store.customTitle
    @State private var subtitle = Store.customSubtitle

    var body: some View {
        NavigationStack {
            Form {
                Section("Weather") {
                    LabeledContent("Location", value: loc.label)
                    Button("Use my current location") { loc.fetch() }
                    Button("Show on Island") { Task { await IslandController.show(.weather) } }
                }
                Section("Calendar — which calendars to include") {
                    ForEach(calendars, id: \.calendarIdentifier) { cal in
                        Toggle(cal.title, isOn: Binding(
                            get: { selectedCals.contains(cal.calendarIdentifier) },
                            set: { on in
                                if on { selectedCals.insert(cal.calendarIdentifier) } else { selectedCals.remove(cal.calendarIdentifier) }
                                Store.calIDs = Array(selectedCals)
                            }))
                    }
                    Button("Show on Island") { Task { await IslandController.show(.calendar) } }
                }
                Section("Music — playlist to start") {
                    Picker("Playlist", selection: $playlistID) {
                        Text("Current / none").tag("")
                        ForEach(playlists, id: \.persistentID) { Text($0.name ?? "Untitled").tag(String($0.persistentID)) }
                    }
                    .onChange(of: playlistID) { _, new in Store.playlistID = new }
                    Button("Play & show on Island") { Task { await IslandController.show(.music) } }
                }
                Section("Custom note (your stand-in for Messages)") {
                    TextField("Title", text: $title).onChange(of: title) { _, v in Store.customTitle = v }
                    TextField("Subtitle", text: $subtitle).onChange(of: subtitle) { _, v in Store.customSubtitle = v }
                    Button("Show on Island") { Task { await IslandController.show(.custom) } }
                }
                Section {
                    Button("Hide Island", role: .destructive) { Task { await IslandController.end() } }
                } footer: {
                    Text("Now add the Island controls in Control Center: swipe down → + → Add a Control.")
                }
            }
            .navigationTitle("Island Hub")
            .task { await loadSources() }
        }
    }

    private func loadSources() async {
        let ek = EKEventStore()
        if (try? await ek.requestFullAccessToEvents()) == true { calendars = ek.calendars(for: .event) }
        if await MPMediaLibrary.requestAuthorization() == .authorized {
            playlists = (MPMediaQuery.playlists().collections as? [MPMediaPlaylist]) ?? []
        }
    }
}
