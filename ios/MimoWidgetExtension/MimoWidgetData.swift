import Foundation

/// App Groups shared container ile Flutter ile paylaşılan widget verisi.
struct MimoWidgetData: Codable {
    let senderNickname: String?
    let noteContent: String?
    let imageUrl: String?
    let paperColor: String?
    let createdAt: String? // ISO8601 string
}

/// Widget timeline girişi.
struct MimoWidgetEntry: TimelineEntry {
    let date: Date
    let senderNickname: String?
    let noteContent: String?
    let imageUrl: String?
    let paperColor: String?
    let createdAt: Date?
}
