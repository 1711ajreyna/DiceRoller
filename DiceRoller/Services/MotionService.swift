import Foundation
@preconcurrency import CoreMotion

/// Owns Core Motion and reports UI-ready acceleration magnitudes.
/// Shake decisions are intentionally handled by the ViewModel.
final class MotionService {
    typealias UpdateHandler = @MainActor (Double) -> Void
    typealias ErrorHandler = @MainActor (String) -> Void

    private let motionManager = CMMotionManager()

    private let motionQueue: OperationQueue = {
        let queue = OperationQueue()
        queue.name = "DiceRoller.MotionQueue"
        queue.qualityOfService = .userInitiated
        queue.maxConcurrentOperationCount = 1
        return queue
    }()

    var isMotionAvailable: Bool {
        motionManager.isDeviceMotionAvailable
    }

    var isActive: Bool {
        motionManager.isDeviceMotionActive
    }

    func startUpdates(
        onUpdate: @escaping UpdateHandler,
        onError: @escaping ErrorHandler
    ) {
        guard motionManager.isDeviceMotionAvailable else {
            Task { @MainActor in
                onError("Motion data is unavailable. Use a real iPhone or turn on Demo Mode.")
            }
            return
        }

        guard !motionManager.isDeviceMotionActive else {
            return
        }

        // About 30 readings each second provides a responsive shake gesture
        // without requesting updates more often than this app needs.
        motionManager.deviceMotionUpdateInterval = 1.0 / 30.0

        motionManager.startDeviceMotionUpdates(to: motionQueue) { motion, error in
            if let error {
                Task { @MainActor in
                    onError("Motion update failed: \(error.localizedDescription)")
                }
                return
            }

            guard let acceleration = motion?.userAcceleration else {
                return
            }

            let magnitude = sqrt(
                acceleration.x * acceleration.x
                + acceleration.y * acceleration.y
                + acceleration.z * acceleration.z
            )

            Task { @MainActor in
                onUpdate(magnitude)
            }
        }
    }

    func stopUpdates() {
        guard motionManager.isDeviceMotionActive else {
            return
        }

        motionManager.stopDeviceMotionUpdates()
    }

    deinit {
        motionManager.stopDeviceMotionUpdates()
    }
}
