import SwiftUI

final class MealViewModel: ObservableObject {
    @Published var chewCount: Int = 0
    @Published var elapsedSec: Int = 0
    @Published var isRunning: Bool = false
    @Published var completedSession: MealSession?

    private let motionService = MotionService()
    private let detector = ChewDetector()
    private var timer: Timer?
    private var startDate: Date?

    init() {
        detector.$chewCount
            .receive(on: DispatchQueue.main)
            .assign(to: &$chewCount)
    }

    var chewsPerMinute: Double {
        guard elapsedSec > 0 else { return 0 }
        return Double(chewCount) / (Double(elapsedSec) / 60.0)
    }

    func startMeal() {
        guard !isRunning else { return }
        startDate = Date()
        detector.reset()
        elapsedSec = 0
        isRunning = true
        motionService.onSample = { [weak self] sample in
            self?.detector.process(sample: sample)
        }
        motionService.start()
        startTimer()
    }

    func stopMeal() {
        guard isRunning, let startDate else { return }
        isRunning = false
        motionService.stop()
        timer?.invalidate()
        timer = nil
        let endDate = Date()
        let duration = Int(endDate.timeIntervalSince(startDate))
        let perMin = duration > 0 ? Double(chewCount) / (Double(duration) / 60.0) : 0
        let session = MealSession(startAt: startDate, endAt: endDate, durationSec: duration, chewCount: chewCount, chewPerMin: perMin)
        completedSession = session
    }

    func resetSession() {
        completedSession = nil
        chewCount = 0
        elapsedSec = 0
        isRunning = false
    }

    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self, self.isRunning else { return }
            self.elapsedSec += 1
        }
    }
}

struct MealView: View {
    @StateObject private var viewModel = MealViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                VStack {
                    Text("Chews")
                        .font(.caption)
                    Text("\(viewModel.chewCount)")
                        .font(.largeTitle)
                }
                VStack {
                    Text("Time")
                        .font(.caption)
                    Text(timeString(from: viewModel.elapsedSec))
                        .font(.title3)
                }
                VStack {
                    Text("Chews/min")
                        .font(.caption)
                    Text(String(format: "%.1f", viewModel.chewsPerMinute))
                        .font(.title3)
                }
                Button(action: {
                    viewModel.isRunning ? viewModel.stopMeal() : viewModel.startMeal()
                }) {
                    Text(viewModel.isRunning ? "Stop" : "Start Meal")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
            .navigationDestination(item: $viewModel.completedSession) { session in
                SummaryView(session: session) {
                    WatchConnectivityManager.shared.send(session: session)
                    viewModel.resetSession()
                } onDiscard: {
                    viewModel.resetSession()
                }
            }
            .navigationTitle("Meal")
        }
    }

    private func timeString(from seconds: Int) -> String {
        let minutes = seconds / 60
        let secs = seconds % 60
        return String(format: "%02d:%02d", minutes, secs)
    }
}

struct MealView_Previews: PreviewProvider {
    static var previews: some View {
        MealView()
    }
}
