import SwiftUI

@main
struct ChewCountPhoneApp: App {
    @StateObject private var store = SessionStore()
    @StateObject private var connectivityManager: PhoneConnectivityManager

    init() {
        let store = SessionStore()
        _store = StateObject(wrappedValue: store)
        _connectivityManager = StateObject(wrappedValue: PhoneConnectivityManager(sessionStore: store))
    }

    var body: some Scene {
        WindowGroup {
            HistoryView(store: store)
                .onAppear {
                    _ = connectivityManager // keep alive
                }
        }
    }
}
