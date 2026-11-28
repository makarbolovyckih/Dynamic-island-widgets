import ActivityKit
import EventKit
import MediaPlayer
import Foundation

enum IslandController {

    // MARK: Start / update / end
    static func show(_ mode: IslandMode) async {
        let state = await content(for: mode)
        let content = ActivityContent(state: state, staleDate: nil)
        if let existing = Activity<IslandAttributes>.activities.first {
            await existing.update(content)
        } else {
            _ = try? Activity<IslandAttributes>.request(attributes: IslandAttributes(), content: content)
        }
    }

    static func end() async {
        for a in Activity<IslandAttributes>.activities { await a.end(nil, dismissalPolicy: .immediate) }
    }

    // MARK: Content
    static func content(for mode: IslandMode) async -> IslandAttributes.ContentState {
        switch mode {
        case .weather:  return await weather()
        case .calendar: return await calendar()
        case .music:    return await music()
        case .custom:
            return .init(mode: .custom, symbol: "text.bubble.fill",
                         title: Store.customTitle, subtitle: Store.customSubtitle, trailing: "")
        }
    }

    // MARK: Weather (Open-Meteo: free, no API key, no paid dev account needed)
    private struct OpenMeteo: Decodable {
        struct Current: Decodable { let temperature_2m: Double; let weather_code: Int }
        let current: Current
    }

    private static func weather() async -> IslandAttributes.ContentState {
        let url = URL(string: "https://api.open-meteo.com/v1/forecast?latitude=\(Store.lat)&longitude=\(Store.lon)&current=temperature_2m,weather_code&timezone=auto")!
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let w = try JSONDecoder().decode(OpenMeteo.self, from: data)
            let (sym, text) = describe(w.current.weather_code)
            return .init(mode: .weather, symbol: sym, title: text, subtitle: "Current conditions",
                         trailing: "\(Int(w.current.temperature_2m.rounded()))°")
        } catch {
            return .init(mode: .weather, symbol: "cloud.slash", title: "Weather unavailable", subtitle: "Check connection", trailing: "--")
        }
    }

    private static func describe(_ code: Int) -> (String, String) {
        switch code {
        case 0: return ("sun.max.fill", "Clear")
        case 1, 2: return ("cloud.sun.fill", "Partly cloudy")
        case 3: return ("cloud.fill", "Overcast")
        case 45, 48: return ("cloud.fog.fill", "Fog")
        case 51...57: return ("cloud.drizzle.fill", "Drizzle")
        case 61...67, 80...82: return ("cloud.rain.fill", "Rain")
        case 71...77, 85, 86: return ("snowflake", "Snow")
        case 95...99: return ("cloud.bolt.rain.fill", "Thunderstorm")
        default: return ("cloud.fill", "Cloudy")
        }
    }

    // MARK: Calendar (EventKit)
    private static func calendar() async -> IslandAttributes.ContentState {
        let store = EKEventStore()
        guard (try? await store.requestFullAccessToEvents()) == true else {
            return .init(mode: .calendar, symbol: "calendar.badge.exclamationmark", title: "No calendar access", subtitle: "Allow in Settings", trailing: "")
        }
        let ids = Store.calIDs
        let cals = ids.isEmpty ? nil : store.calendars(for: .event).filter { ids.contains($0.calendarIdentifier) }
        let pred = store.predicateForEvents(withStart: Date(), end: Date().addingTimeInterval(86_400), calendars: cals)
        guard let next = store.events(matching: pred).filter({ !$0.isAllDay }).sorted(by: { $0.startDate < $1.startDate }).first else {
            return .init(mode: .calendar, symbol: "calendar", title: "Nothing coming up", subtitle: "Next 24 hours", trailing: "")
        }
        return .init(mode: .calendar, symbol: "calendar", title: next.title ?? "Event",
                     subtitle: next.location ?? next.calendar.title,
                     trailing: next.startDate.formatted(date: .omitted, time: .shortened))
    }

    // MARK: Music (MediaPlayer: your library's playlists)
    private static func music() async -> IslandAttributes.ContentState {
        guard await MPMediaLibrary.requestAuthorization() == .authorized else {
            return .init(mode: .music, symbol: "music.note", title: "No music access", subtitle: "Allow in Settings", trailing: "")
        }
        let player = MPMusicPlayerController.systemMusicPlayer
        var playlistName = "Now Playing"
        if !Store.playlistID.isEmpty,
           let pl = (MPMediaQuery.playlists().collections as? [MPMediaPlaylist])?
                .first(where: { String($0.persistentID) == Store.playlistID }) {
            playlistName = pl.name ?? "Playlist"
            player.setQueue(with: pl)
            player.play()
            try? await Task.sleep(for: .seconds(1))
        }
        let song = player.nowPlayingItem
        return .init(mode: .music, symbol: "music.note.list",
                     title: song?.title ?? playlistName,
                     subtitle: song?.artist ?? playlistName, trailing: "")
    }
}
