import Foundation
import WatchConnectivity

public final class PhoneConnectivityManager: NSObject, WCSessionDelegate, ObservableObject {
    private let sessionStore: SessionStore

    public init(sessionStore: SessionStore) {
        self.sessionStore = sessionStore
        super.init()
        activate()
    }

    private func activate() {
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        session.delegate = self
        session.activate()
    }

    // MARK: WCSessionDelegate
    public func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        if let error = error {
            print("WCSession activation failed: \(error)")
        }
    }

    public func session(_ session: WCSession, didReceiveUserInfo userInfo: [String : Any] = [:]) {
        handlePayload(userInfo)
    }

    public func session(_ session: WCSession, didReceiveMessage message: [String : Any]) {
        handlePayload(message)
    }

    private func handlePayload(_ payload: [String: Any]) {
        do {
            let data: Data
            if let jsonString = payload["session_json"] as? String, let jsonData = jsonString.data(using: .utf8) {
                data = jsonData
            } else {
                data = try JSONSerialization.data(withJSONObject: payload, options: [])
            }
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let session = try decoder.decode(MealSession.self, from: data)
            DispatchQueue.main.async {
                self.sessionStore.append(session)
            }
        } catch {
            print("Failed to decode session from watch: \(error)")
        }
    }
}
