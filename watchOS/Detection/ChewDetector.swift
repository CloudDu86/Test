import Foundation
import Combine

final class ChewDetector: ObservableObject {
    @Published private(set) var chewCount: Int = 0

    private struct SamplePoint {
        let timestamp: TimeInterval
        let gyroMag: Double
    }

    private var buffer: [SamplePoint] = []
    private let bufferDuration: TimeInterval = 10.0

    // Detection parameters
    private let threshold = 1.2
    private let refractoryPeriod: TimeInterval = 0.25
    private let handToMouthThreshold = 3.5
    private let handToMouthSuppressDuration: TimeInterval = 0.6
    private let windowSize: TimeInterval = 1.2
    private let stride: TimeInterval = 0.2

    private var lastEvaluationTime: TimeInterval = 0
    private var lastAcceptedTime: TimeInterval = -10
    private var suppressedUntil: TimeInterval = 0

    func reset() {
        DispatchQueue.main.async {
            self.chewCount = 0
        }
        buffer.removeAll()
        lastEvaluationTime = 0
        lastAcceptedTime = -10
        suppressedUntil = 0
    }

    func process(sample: MotionSample) {
        // Maintain ring buffer
        buffer.append(SamplePoint(timestamp: sample.timestamp, gyroMag: sample.gyroMagnitude))
        trimBuffer(currentTime: sample.timestamp)

        if sample.gyroMagnitude > handToMouthThreshold {
            suppressedUntil = sample.timestamp + handToMouthSuppressDuration
        }

        guard sample.timestamp - lastEvaluationTime >= stride else { return }
        lastEvaluationTime = sample.timestamp
        evaluateWindow(endingAt: sample.timestamp)
    }

    private func trimBuffer(currentTime: TimeInterval) {
        buffer = buffer.filter { currentTime - $0.timestamp <= bufferDuration }
    }

    private func evaluateWindow(endingAt time: TimeInterval) {
        let windowStart = time - windowSize
        let window = buffer.filter { $0.timestamp >= windowStart && $0.timestamp <= time }
        guard window.count >= 3 else { return }

        for index in 1..<(window.count - 1) {
            let prev = window[index - 1]
            let current = window[index]
            let next = window[index + 1]
            guard current.gyroMag > threshold else { continue }
            guard current.gyroMag > prev.gyroMag && current.gyroMag > next.gyroMag else { continue }
            let peakTime = current.timestamp
            if peakTime <= suppressedUntil { continue }
            if peakTime - lastAcceptedTime < refractoryPeriod { continue }
            acceptChew(at: peakTime)
        }
    }

    private func acceptChew(at time: TimeInterval) {
        lastAcceptedTime = time
        DispatchQueue.main.async {
            self.chewCount += 1
        }
    }
}
