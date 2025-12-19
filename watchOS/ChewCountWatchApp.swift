import SwiftUI

@main
struct ChewCountWatchApp: App {
    var body: some Scene {
        WindowGroup {
            MealView()
                .onAppear {
                    _ = WatchConnectivityManager.shared
                }
        }
    }
}
