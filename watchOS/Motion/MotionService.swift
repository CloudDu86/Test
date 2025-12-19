import Foundation
import CoreMotion

struct MotionSample {
    let timestamp: TimeInterval
    let gyroMagnitude: Double
    let accMagnitude: Double
}

final class MotionService {
    private let motionManager = CMMotionManager()
    private let queue = OperationQueue()
    var onSample: ((MotionSample) -> Void)?

    init() {
        queue.name = "MotionServiceQueue"
    }

    func start() {
        guard motionManager.isDeviceMotionAvailable else {
            print("Device motion not available")
            return
        }
        motionManager.deviceMotionUpdateInterval = 1.0 / 25.0
        motionManager.startDeviceMotionUpdates(to: queue) { [weak self] motion, error in
            guard let self, let motion else {
                if let error = error { print("Device motion error: \(error)") }
                return
            }
            let rotation = motion.rotationRate
            let accel = motion.userAcceleration
            let gyroMag = sqrt(rotation.x * rotation.x + rotation.y * rotation.y + rotation.z * rotation.z)
            let accMag = sqrt(accel.x * accel.x + accel.y * accel.y + accel.z * accel.z)
            let timestamp = Date().timeIntervalSinceReferenceDate
            let sample = MotionSample(timestamp: timestamp, gyroMagnitude: gyroMag, accMagnitude: accMag)
            self.onSample?(sample)
        }
    }

    func stop() {
        motionManager.stopDeviceMotionUpdates()
    }
}
