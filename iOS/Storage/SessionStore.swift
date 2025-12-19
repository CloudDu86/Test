import Foundation
import Combine

public final class SessionStore: ObservableObject {
    @Published public private(set) var sessions: [MealSession] = []
    private let fileURL: URL
    private var saveCancellable: AnyCancellable?

    public init(filename: String = "meal_sessions.json") {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first ?? URL(fileURLWithPath: NSTemporaryDirectory())
        fileURL = documents.appendingPathComponent(filename)
        load()
        saveCancellable = $sessions
            .dropFirst()
            .sink { [weak self] _ in
                self?.save()
            }
    }

    public func load() {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            sessions = []
            return
        }
        do {
            let data = try Data(contentsOf: fileURL)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let decoded = try decoder.decode([MealSession].self, from: data)
            sessions = decoded.sorted { $0.startAt > $1.startAt }
        } catch {
            print("Failed to load sessions: \(error)")
            sessions = []
        }
    }

    public func append(_ session: MealSession) {
        sessions.insert(session, at: 0)
    }

    public func save() {
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(sessions)
            try data.write(to: fileURL)
        } catch {
            print("Failed to save sessions: \(error)")
        }
    }
}
