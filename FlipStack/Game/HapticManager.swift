import CoreHaptics

@MainActor
final class HapticManager {
    static let shared = HapticManager()

    private var engine: CHHapticEngine?

    private init() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        do {
            engine = try CHHapticEngine()
            engine?.resetHandler = { [weak self] in
                try? self?.engine?.start()
            }
            try engine?.start()
        } catch {
            engine = nil
        }
    }

    // MARK: - Patterns

    /// Sharp transient tap when the stack splits apart.
    func playSplit() {
        let event = CHHapticEvent(
            eventType: .hapticTransient,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.8),
                CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.7)
            ],
            relativeTime: 0
        )
        playPattern(events: [event])
    }

    /// Rapid transient sequence simulating tiles flipping. Count/intensity scales with chunk size.
    func playFlip(tileCount: Int) {
        let count = min(tileCount, 8)
        let baseIntensity: Float = 0.3
        let perTile: Float = 0.05
        var events: [CHHapticEvent] = []
        for i in 0..<count {
            let intensity = min(1.0, baseIntensity + perTile * Float(i))
            let event = CHHapticEvent(
                eventType: .hapticTransient,
                parameters: [
                    CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.5),
                    CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity)
                ],
                relativeTime: TimeInterval(i) * 0.04
            )
            events.append(event)
        }
        playPattern(events: events)
    }

    /// Firm thud when chunk lands. Intensity scales with chunk size.
    func playLand(tileCount: Int) {
        let intensity = min(1.0, 0.5 + Float(tileCount) * 0.08)
        let event = CHHapticEvent(
            eventType: .hapticTransient,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.3),
                CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity)
            ],
            relativeTime: 0
        )
        playPattern(events: [event])
    }

    /// Triple buzz for invalid move rejection.
    func playRejection() {
        var events: [CHHapticEvent] = []
        for i in 0..<3 {
            let event = CHHapticEvent(
                eventType: .hapticTransient,
                parameters: [
                    CHHapticEventParameter(parameterID: .hapticSharpness, value: 1.0),
                    CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.8)
                ],
                relativeTime: TimeInterval(i) * 0.1
            )
            events.append(event)
        }
        playPattern(events: events)
    }

    // MARK: - Private

    private func playPattern(events: [CHHapticEvent]) {
        guard let engine else { return }
        do {
            let pattern = try CHHapticPattern(events: events, parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: CHHapticTimeImmediate)
        } catch {
            // Silently fail — haptics are non-critical
        }
    }
}
