import Foundation

struct LyricsResult: Decodable {
    let trackName: String?
    let artistName: String?
    let plainLyrics: String?
    let syncedLyrics: String?
}

enum LyricsServiceError: LocalizedError {
    case noLyrics
    var errorDescription: String? {
        "Lirik tidak ditemukan pada penyedia yang dicoba."
    }
}

struct LyricsService {
    func search(title: String, artist: String) async throws -> LyricsResult {
        var components = URLComponents(string: "https://lrclib.net/api/search")!
        components.queryItems = [
            URLQueryItem(name: "track_name", value: title),
            URLQueryItem(name: "artist_name", value: artist)
        ]
        guard let url = components.url else { throw URLError(.badURL) }
        var request = URLRequest(url: url)
        request.setValue("AuvalysIOS/1.0", forHTTPHeaderField: "User-Agent")
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse,
              (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        let results = try JSONDecoder().decode([LyricsResult].self, from: data)
        guard let best = results.first(where: {
            !($0.plainLyrics ?? $0.syncedLyrics ?? "").isEmpty
        }) else {
            throw LyricsServiceError.noLyrics
        }
        return best
    }
}
