import Foundation

struct AudioTrack: Identifiable, Codable, Hashable {
    var id: String { fileName }
    let fileName: String
    var title: String
    var artist: String
    var album: String
    var duration: Double

    var displayTitle: String {
        title.isEmpty
            ? URL(fileURLWithPath: fileName).deletingPathExtension().lastPathComponent
            : title
    }
}

enum RepeatMode: String, CaseIterable, Identifiable {
    case off, all, one
    var id: String { rawValue }
    var label: String {
        switch self {
        case .off: "Repeat off"
        case .all: "Repeat all"
        case .one: "Repeat one"
        }
    }
}
