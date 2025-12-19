import SwiftUI

struct HistoryView: View {
    @ObservedObject var store: SessionStore

    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }()

    var body: some View {
        NavigationView {
            List(store.sessions) { session in
                VStack(alignment: .leading, spacing: 4) {
                    Text(dateFormatter.string(from: session.startAt))
                        .font(.headline)
                    HStack {
                        Text("Chews: \(session.chewCount)")
                        Spacer()
                        Text("Duration: \(session.durationSec / 60)m \(session.durationSec % 60)s")
                    }
                    .font(.subheadline)
                    Text(String(format: "Chews/min: %.1f", session.chewPerMin))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }
            .navigationTitle("Meal History")
        }
    }
}

struct HistoryView_Previews: PreviewProvider {
    static var previews: some View {
        let store = SessionStore()
        store.sessions = [
            MealSession(startAt: Date(), endAt: Date(), durationSec: 120, chewCount: 80, chewPerMin: 40),
            MealSession(startAt: Date().addingTimeInterval(-3600), endAt: Date(), durationSec: 300, chewCount: 200, chewPerMin: 40)
        ]
        return HistoryView(store: store)
    }
}
