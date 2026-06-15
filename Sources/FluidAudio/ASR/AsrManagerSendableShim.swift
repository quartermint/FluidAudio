// quartermint/FluidAudio fork patch (branch: sfr-swift63-sendable-fix).
//
// FluidAudio 0.12.5 fails to compile under Swift 6.3.2 because
// StreamingAsrManager (an actor) holds a `nonisolated(unsafe)` AsrManager and
// awaits its `nonisolated` async methods. The region-based isolation checker
// reports these as `#SendingRisksDataRace` errors (StreamingAsrManager.swift
// 258 / 379 / 622) because the actor-isolated value is "sent" across the
// suspension point.
//
// The upstream author already accepts manual safety here (the property is
// `nonisolated(unsafe)` precisely because AsrManager wraps non-Sendable CoreML
// models accessed only from within the actor). Making AsrManager
// `@unchecked Sendable` plus routing the cross-isolation calls through these
// free `nonisolated` functions disconnects the value from the actor's region,
// restoring a clean build without changing runtime behaviour.
//
// Paired with `.swiftLanguageMode(.v5)` on the FluidAudio target in Package.swift.
// Consumed by Sovereign Flight Recorder.

extension AsrManager: @unchecked Sendable {}

@inline(__always)
func sfrSpikeResetDecoderState(_ manager: AsrManager, for source: AudioSource) async throws {
    try await manager.resetDecoderState(for: source)
}

@inline(__always)
func sfrSpikeTranscribeStreamingChunk(
    _ manager: AsrManager,
    _ chunkSamples: [Float],
    source: AudioSource,
    previousTokens: [Int],
    isLastChunk: Bool
) async throws -> (tokens: [Int], timestamps: [Int], confidences: [Float], encoderSequenceLength: Int) {
    try await manager.transcribeStreamingChunk(
        chunkSamples,
        source: source,
        previousTokens: previousTokens,
        isLastChunk: isLastChunk
    )
}
