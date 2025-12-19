import Foundation
import WatchConnectivity

final class WatchConnectivityManager: NSObject, WCSessionDelegate, ObservableObject {
    static let shared = WatchConnectivityManager()
    private override init() {
        super.init()
        activate()
    }

    private func activate() {
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        session.delegate = self
        session.activate()
    }

    func send(session: MealSession) {
        guard WCSession.isSupported() else { return }
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        if let data = try? encoder.encode(session), let jsonString = String(data: data, encoding: .utf8) {
            WCSession.default.transferUserInfo(["session_json": jsonString])
        } else {
            let payload: [String: Any] = [
                "id": session.id.uuidString,
                "startAt": session.startAt.timeIntervalSince1970,
                "endAt": session.endAt.timeIntervalSince1970,
                "durationSec": session.durationSec,
                "chewCount": session.chewCount,
                "chewPerMin": session.chewPerMin
            ]
            WCSession.default.transferUserInfo(payload)
        }
    }

    // MARK: WCSessionDelegate
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        if let error = error { print("Watch WCSession activation error: \(error)") }
    }
}
