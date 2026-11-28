import WidgetKit
import SwiftUI
import ActivityKit
import AppIntents

@main
struct IslandHubWidgets: WidgetBundle {
    var body: some Widget {
        IslandLiveActivity()
        WeatherControl()
        CalendarControl()
        MusicControl()
        CustomControl()
        EndControl()
    }
}

// MARK: Control Center buttons
struct WeatherControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: "island.weather") {
            ControlWidgetButton(action: ShowIslandIntent(mode: .weather)) {
                Label("Weather", systemImage: "cloud.sun.fill")
            }
        }.displayName("Island: Weather")
    }
}
struct CalendarControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: "island.calendar") {
            ControlWidgetButton(action: ShowIslandIntent(mode: .calendar)) {
                Label("Next Event", systemImage: "calendar")
            }
        }.displayName("Island: Calendar")
    }
}
struct MusicControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: "island.music") {
            ControlWidgetButton(action: ShowIslandIntent(mode: .music)) {
                Label("Playlist", systemImage: "music.note.list")
            }
        }.displayName("Island: Music")
    }
}
struct CustomControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: "island.custom") {
            ControlWidgetButton(action: ShowIslandIntent(mode: .custom)) {
                Label("Note", systemImage: "text.bubble.fill")
            }
        }.displayName("Island: Custom Note")
    }
}
struct EndControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: "island.end") {
            ControlWidgetButton(action: EndIslandIntent()) {
                Label("Hide Island", systemImage: "xmark.circle.fill")
            }
        }.displayName("Island: Hide")
    }
}

// MARK: Live Activity / Dynamic Island
struct IslandLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: IslandAttributes.self) { context in
            let s = context.state
            HStack(spacing: 14) {
                Image(systemName: s.symbol).font(.largeTitle)
                VStack(alignment: .leading) {
                    Text(s.title).font(.headline).lineLimit(1)
                    Text(s.subtitle).font(.subheadline).foregroundStyle(.secondary).lineLimit(1)
                }
                Spacer()
                Text(s.trailing).font(.title2.bold())
            }
            .padding()
        } dynamicIsland: { context in
            let s = context.state
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) { Image(systemName: s.symbol).font(.title).padding(.leading, 6) }
                DynamicIslandExpandedRegion(.trailing) { Text(s.trailing).font(.title2.bold()).padding(.trailing, 6) }
                DynamicIslandExpandedRegion(.center) { Text(s.title).font(.headline).lineLimit(1) }
                DynamicIslandExpandedRegion(.bottom) {
                    HStack {
                        Text(s.subtitle).font(.subheadline).foregroundStyle(.secondary).lineLimit(1)
                        Spacer()
                        Button(intent: EndIslandIntent()) { Image(systemName: "xmark.circle.fill") }
                            .buttonStyle(.plain)
                    }
                }
            } compactLeading: {
                Image(systemName: s.symbol)
            } compactTrailing: {
                Text(s.trailing).font(.caption.bold())
            } minimal: {
                Image(systemName: s.symbol)
            }
        }
    }
}
