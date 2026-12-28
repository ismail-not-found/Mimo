import SwiftUI
import WidgetKit

struct MimoWidgetEntryView: View {
    let entry: MimoWidgetEntry

    var body: some View {
        ZStack {
            // Paper background
            Color(hex: entry.paperColor ?? "#FFF8F0")
                .ignoresSafeArea()

            VStack(spacing: 12) {
                Image("MimoLogo")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 32)

                if let imageString = entry.imageUrl,
                   let imageUrl = URL(string: imageString) {
                    AsyncImage(url: imageUrl) { phase in
                        if let image = phase.image {
                            image
                                .resizable()
                                .scaledToFit()
                                .frame(maxHeight: 120)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        } else if phase.error != nil {
                            Image(systemName: "photo")
                                .foregroundStyle(Color(hex: "#353039").opacity(0.5))
                        } else {
                            ProgressView()
                        }
                    }
                }

                if let senderNickname = entry.senderNickname {
                    Text(senderNickname)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(Color(hex: "#353039"))
                        .lineLimit(1)
                }

                if let noteContent = entry.noteContent {
                    Text(noteContent)
                        .font(.body)
                        .fontWeight(.medium)
                        .foregroundColor(Color(hex: "#353039"))
                        .multilineTextAlignment(.center)
                        .lineLimit(3)
                }

                if let createdAt = entry.createdAt {
                    Text(createdAt, style: .date)
                        .font(.caption2)
                        .foregroundColor(Color(hex: "#353039").opacity(0.6))
                }
            }
            .padding(16)
        }
    }
}

struct MimoWidget: Widget {
    let kind: String = "MimoWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: MimoTimelineProvider()) { entry in
            MimoWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Mimo")
        .description("Önemli kişinizin el yazısıyla notunuzu ekranınızda görün.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

@main
struct MimoWidgetExtension: WidgetBundle {
    var body: some Widget {
        MimoWidget()
    }
}

// MARK: - Color hex helper
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
