import SwiftUI
import AVFoundation
import UniformTypeIdentifiers

struct MusicFile: Identifiable, Hashable {
    let id = UUID()
    let url: URL
    var title: String { url.deletingPathExtension().lastPathComponent }
}

struct ContentView: View {
    @State private var tracks: [MusicFile] = []
    @State private var player: AVPlayer?
    @State private var playingID: UUID?
    @State private var isPlaying = false
    @State private var showImporter = false
    @State private var message: String?

    var body: some View {
        NavigationStack {
            VStack(spacing: 18) {
                VStack(spacing: 8) {
                    Image(systemName: "waveform")
                        .font(.system(size: 48, weight: .light))
                        .foregroundStyle(.mint)
                    Text("AUVALYS")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .tracking(3)
                    Text("Your music, your space")
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 22)

                HStack {
                    Text("LIBRARY").font(.caption.bold()).tracking(2)
                    Spacer()
                    Button {
                        showImporter = true
                    } label: {
                        Label("Import Musik", systemImage: "plus")
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.mint)
                }

                if tracks.isEmpty {
                    ContentUnavailableView(
                        "Belum ada musik",
                        systemImage: "music.note.list",
                        description: Text("Impor file audio dari aplikasi Files untuk mulai mendengarkan.")
                    )
                    .frame(maxHeight: .infinity)
                } else {
                    List(tracks) { track in
                        HStack(spacing: 12) {
                            Image(systemName: playingID == track.id ? "waveform" : "music.note")
                                .foregroundStyle(.mint)
                                .frame(width: 28)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(track.title).lineLimit(1)
                                Text(track.url.pathExtension.uppercased())
                                    .font(.caption2).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button {
                                play(track)
                            } label: {
                                Image(systemName: playingID == track.id && isPlaying ? "pause.fill" : "play.fill")
                                    .foregroundStyle(.mint)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.vertical, 4)
                        .listRowBackground(Color.white.opacity(0.04))
                    }
                    .listStyle(.plain)
                }

                if let message {
                    Text(message).font(.caption).foregroundStyle(.orange)
                }

                if let playingID, let current = tracks.first(where: { $0.id == playingID }) {
                    VStack(spacing: 12) {
                        Text(current.title).font(.headline).lineLimit(1)
                        HStack(spacing: 28) {
                            Button { playPrevious() } label: {
                                Image(systemName: "backward.end.fill")
                            }
                            Button { togglePlayback() } label: {
                                Image(systemName: isPlaying ? "pause.circle.fill" : "play.circle.fill")
                                    .font(.system(size: 46))
                            }
                            Button { playNext() } label: {
                                Image(systemName: "forward.end.fill")
                            }
                        }
                        .font(.title2)
                        .tint(.mint)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 18))
                }
            }
            .padding()
            .navigationBarHidden(true)
            .fileImporter(
                isPresented: $showImporter,
                allowedContentTypes: [.audio],
                allowsMultipleSelection: true,
                onCompletion: importFiles
            )
            .onAppear(perform: loadSavedFiles)
        }
    }

    private var musicFolder: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Music", isDirectory: true)
    }

    private func loadSavedFiles() {
        try? FileManager.default.createDirectory(at: musicFolder, withIntermediateDirectories: true)
        let urls = (try? FileManager.default.contentsOfDirectory(
            at: musicFolder, includingPropertiesForKeys: nil
        )) ?? []
        tracks = urls.filter { ["mp3", "m4a", "aac", "wav", "aiff", "caf"].contains($0.pathExtension.lowercased()) }
            .map { MusicFile(url: $0) }
            .sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
    }

    private func importFiles(_ result: Result<[URL], Error>) {
        do {
            let urls = try result.get()
            for source in urls {
                let access = source.startAccessingSecurityScopedResource()
                defer { if access { source.stopAccessingSecurityScopedResource() } }
                var destination = musicFolder.appendingPathComponent(source.lastPathComponent)
                var n = 2
                while FileManager.default.fileExists(atPath: destination.path) {
                    let base = source.deletingPathExtension().lastPathComponent
                    destination = musicFolder.appendingPathComponent("\(base)-\(n).\(source.pathExtension)")
                    n += 1
                }
                try FileManager.default.copyItem(at: source, to: destination)
            }
            loadSavedFiles()
            message = nil
        } catch {
            message = "Gagal mengimpor: \(error.localizedDescription)"
        }
    }

    private func play(_ track: MusicFile) {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
            player = AVPlayer(url: track.url)
            playingID = track.id
            player?.play()
            isPlaying = true
        } catch {
            message = "Audio tidak dapat diputar: \(error.localizedDescription)"
        }
    }

    private func togglePlayback() {
        guard let player else { return }
        if isPlaying { player.pause() } else { player.play() }
        isPlaying.toggle()
    }

    private func playNext() {
        guard let playingID, let index = tracks.firstIndex(where: { $0.id == playingID }),
              tracks.indices.contains(index + 1) else { return }
        play(tracks[index + 1])
    }

    private func playPrevious() {
        guard let playingID, let index = tracks.firstIndex(where: { $0.id == playingID }),
              index > 0 else { return }
        play(tracks[index - 1])
    }
}