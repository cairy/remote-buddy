import Foundation

/// Main-queue voice state. Ending an owner also discards audio waiting for it.
@MainActor
final class VoiceSessionRuntime {
    var commandAudio = CommandVoiceActivationAudioBuffer()
    var voiceSessionID: UUID?
    var voiceAudioDeliveryGeneration = 0
    var voiceAudioDeliveryDiagnostic = VoiceAudioDeliveryDiagnostic()
    var isActive = false
    var loggedBluetoothVoiceAudioDeviceIdentifier: UUID?
    let pendingStart = BluetoothPendingAudioStart()
    var stopRequested = false
    var pendingKeyRelease: (id: UUID, deviceIdentifier: UUID)?
    /// G9N9N: the dictation shortcut held back until the stream carries audio.
    /// The remote is silent for ~1.7 s after a press, and opening the input
    /// method before that is what swallows the first words.
    var deferredVoiceKeyPressMode: VoiceKeyMode?
    var activeDeviceIdentifier: UUID?
    var bluetoothVoiceTraceCounter: UInt64 = 0
    var activeBluetoothVoiceTraceID: UInt64?
    var bluetoothVoiceTraceStartedAt: Date?
    var bluetoothVoiceTraceModel: RemoteModel = .unknown
    var bluetoothVoiceDecodedBatchCount = 0
    var bluetoothVoiceDecodedSampleCount = 0
    var bluetoothVoiceEnqueueFailureCount = 0
    var bluetoothVoiceTraceRoute = "none"
    var bluetoothVoiceTailDiagnostics = BluetoothVoiceTailDiagnostics()

    func begin(deviceIdentifier: UUID) {
        commandAudio.cancel()
        activeDeviceIdentifier = deviceIdentifier
        loggedBluetoothVoiceAudioDeviceIdentifier = nil
        bluetoothVoiceDecodedBatchCount = 0
        bluetoothVoiceDecodedSampleCount = 0
        isActive = true
    }

    func end() {
        activeDeviceIdentifier = nil
        loggedBluetoothVoiceAudioDeviceIdentifier = nil
        isActive = false
        pendingStart.cancel()
        stopRequested = false
        deferredVoiceKeyPressMode = nil
        commandAudio.cancel()
    }
}
