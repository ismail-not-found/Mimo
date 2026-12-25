import WidgetKit
import SwiftUI

struct MimoTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> MimoWidgetEntry {
        MimoWidgetEntry(
            date: Date(),
            senderNickname: "Arkadaşın",
            noteContent: "Güzel bir günler dilerim ❤️",
            imageUrl: nil,
            paperColor: "#FFF8F0",
            createdAt: Date()
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (MimoWidgetEntry) -> ()) {
        let entry = loadLatestEntry()
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<MimoWidgetEntry>) -> ()) {
        let entry = loadLatestEntry()
        let timeline = Timeline(entries: [entry], policy: .atEnd)
        completion(timeline)
    }

    private func loadLatestEntry() -> MimoWidgetEntry {
        let defaults = UserDefaults(suiteName: "group.com.ismail.mimo")
        let senderNickname = defaults?.string(forKey: "widget_sender_nickname")
        let noteContent = defaults?.string(forKey: "widget_note_content")
        let imageUrl = defaults?.string(forKey: "widget_image_url")
        let paperColor = defaults?.string(forKey: "widget_paper_color")
        let createdAtString = defaults?.string(forKey: "widget_created_at")
        let createdAt = createdAtString.flatMap { ISO8601DateFormatter().date(from: $0) }

        return MimoWidgetEntry(
            date: Date(),
            senderNickname: senderNickname,
            noteContent: noteContent,
            imageUrl: imageUrl,
            paperColor: paperColor,
            createdAt: createdAt
        )
    }
}
