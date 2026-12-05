import Foundation

/// The JieLi AC63 compatible batch (`HID 0x011B`, firmware `0.0.1`, issue #280)
/// announces a stream ~50 ms after the press but carries no audio for ~1.7 s:
/// 1.32 s of firmware-side microphone power-on wait, then ~390 ms of cold start.
/// Opening the dictation tool at press time therefore shows a listener that
/// cannot hear anything, and the first words spoken into it are lost.
enum FirstAudioGatePolicy {
    /// The batch whose press-to-audio delay is long enough to swallow words.
    static let jieLiHIDVersion: UInt16 = 0x011B

    /// On by default; `off` restores press-time triggering.
    static let gateKey = "REMOTE_BUDDY_VOICE_GATE"

    static func waitsForFirstAudio(
        environment: [String: String] = ProcessInfo.processInfo.environment
    ) -> Bool {
        environment[gateKey]?.lowercased() != "off"
    }

    /// How long the head of a deferred stream is buffered before it is played.
    /// The tool opens its input a few hundred milliseconds after the shortcut and
    /// the remote's own cold start is ~390 ms, so this covers both. `0` disables.
    static let holdKey = "REMOTE_BUDDY_VOICE_HOLD_MS"
    static let holdDefault: TimeInterval = 0.5

    static func hold(
        environment: [String: String] = ProcessInfo.processInfo.environment
    ) -> TimeInterval {
        guard let raw = environment[holdKey].flatMap({ Int($0) }) else {
            return holdDefault
        }
        return min(max(TimeInterval(raw) / 1_000, 0), 1.5)
    }
}
