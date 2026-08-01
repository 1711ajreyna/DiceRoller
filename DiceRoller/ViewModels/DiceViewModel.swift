import Foundation
import Combine

@MainActor
final class DiceViewModel: ObservableObject {
    @Published private(set) var isRunning = false
    @Published private(set) var currentValue: Int?
    @Published private(set) var accelerationMagnitude = 0.0
    @Published private(set) var statusText = "Motion updates are stopped"
    @Published private(set) var errorMessage: String?
    @Published private(set) var rollHistory: [DiceRoll] = []
    @Published private(set) var isDemoMode = false

    private let motionService: MotionService

    // A reading must cross this value before it counts as a shake.
    private let shakeThreshold = 1.25

    // Motion must settle below this value before another shake is accepted.
    private let resetThreshold = 0.45

    // Prevents one physical shake from producing several rolls.
    private let cooldown: TimeInterval = 1.0

    private var isReadyForShake = true
    private var lastRollDate = Date.distantPast

    init(motionService: MotionService = MotionService()) {
        self.motionService = motionService
    }

    var diceFace: String {
        guard let currentValue else {
            return "–"
        }

        return DiceRoll(
            value: currentValue,
            rolledAt: .now
        ).face
    }

    var resultText: String {
        guard let currentValue else {
            return "No roll yet"
        }

        return "You rolled \(currentValue)"
    }

    var magnitudeText: String {
        String(format: "%.2f g", accelerationMagnitude)
    }

    func start() {
        guard !isRunning else {
            return
        }

        errorMessage = nil
        isReadyForShake = true
        lastRollDate = .distantPast

        if isDemoMode {
            isRunning = true
            statusText = "Demo Mode is running"
            return
        }

        guard motionService.isMotionAvailable else {
            handleError(
                "Motion data is unavailable. Use a real iPhone or turn on Demo Mode."
            )
            return
        }

        isRunning = true
        statusText = "Shake your phone to roll"

        motionService.startUpdates(
            onUpdate: { [weak self] magnitude in
                self?.processMotion(magnitude)
            },
            onError: { [weak self] message in
                self?.handleError(message)
            }
        )
    }

    func stop() {
        motionService.stopUpdates()

        isRunning = false
        accelerationMagnitude = 0
        statusText = "Motion updates are stopped"
        isReadyForShake = true
    }

    func reset() {
        stop()

        currentValue = nil
        rollHistory.removeAll()
        errorMessage = nil
    }

    func setDemoMode(_ enabled: Bool) {
        stop()

        isDemoMode = enabled
        errorMessage = nil
        statusText = enabled
            ? "Demo Mode is ready"
            : "Motion updates are stopped"
    }

    func simulateShake() {
        guard isDemoMode else {
            errorMessage = "Turn on Demo Mode first."
            return
        }

        guard isRunning else {
            errorMessage = "Tap Start before simulating a shake."
            return
        }

        errorMessage = nil
        rollDice()
    }

    private func processMotion(_ magnitude: Double) {
        accelerationMagnitude = magnitude

        if magnitude < resetThreshold {
            isReadyForShake = true
        }

        let cooldownFinished =
            Date().timeIntervalSince(lastRollDate) >= cooldown

        guard magnitude >= shakeThreshold,
              isReadyForShake,
              cooldownFinished else {
            return
        }

        isReadyForShake = false
        rollDice()
    }

    private func rollDice() {
        let value = Int.random(in: 1...6)

        let roll = DiceRoll(
            value: value,
            rolledAt: .now
        )

        currentValue = value
        lastRollDate = roll.rolledAt
        statusText = "Shake again after the motion settles"

        rollHistory.insert(roll, at: 0)

        if rollHistory.count > 5 {
            rollHistory.removeLast()
        }
    }

    private func handleError(_ message: String) {
        motionService.stopUpdates()

        isRunning = false
        statusText = "Motion updates are unavailable"
        errorMessage = message
    }
}
