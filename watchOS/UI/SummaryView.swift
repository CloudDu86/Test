import SwiftUI

struct SummaryView: View {
    let session: MealSession
    let onSave: () -> Void
    let onDiscard: () -> Void

    private var durationText: String {
        let minutes = session.durationSec / 60
        let seconds = session.durationSec % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    var body: some View {
        VStack(spacing: 12) {
            Text("Summary")
                .font(.headline)
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Total chews")
                    Spacer()
                    Text("\(session.chewCount)")
                }
                HStack {
                    Text("Duration")
                    Spacer()
                    Text(durationText)
                }
                HStack {
                    Text("Chews/min")
                    Spacer()
                    Text(String(format: "%.1f", session.chewPerMin))
                }
            }
            .font(.body)
            Button("Save") { onSave() }
                .buttonStyle(.borderedProminent)
            Button("Discard") { onDiscard() }
                .buttonStyle(.bordered)
        }
        .padding()
    }
}

struct SummaryView_Previews: PreviewProvider {
    static var previews: some View {
        SummaryView(session: MealSession(startAt: Date(), endAt: Date(), durationSec: 180, chewCount: 120, chewPerMin: 40), onSave: {}, onDiscard: {})
    }
}
