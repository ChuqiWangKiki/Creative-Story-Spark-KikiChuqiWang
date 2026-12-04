@preconcurrency import Speech
@preconcurrency import AVFoundation
import Observation

@MainActor
@Observable
final class SpeechRecognizer {
    var transcript = ""
    var isRecording = false
    var errorMessage = ""

    @ObservationIgnored private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    @ObservationIgnored private let audioEngine = AVAudioEngine()
    @ObservationIgnored private var request: SFSpeechAudioBufferRecognitionRequest?
    @ObservationIgnored private var task: SFSpeechRecognitionTask?

    func requestPermissions() async -> Bool {
        let speechAllowed = await Self.requestSpeechAuthorization()
        let micAllowed = await AVAudioApplication.requestRecordPermission()
        print("🎙️ Speech allowed: \(speechAllowed), Mic allowed: \(micAllowed)")
        if !speechAllowed || !micAllowed {
            errorMessage = "Please allow the microphone and speech recognition in Settings."
        }
        return speechAllowed && micAllowed
    }

    func start() {
        guard !isRecording else { return }
        guard let recognizer, recognizer.isAvailable else {
            errorMessage = "Speech recognition is not available right now."
            return
        }
        transcript = ""
        errorMessage = ""
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.record, mode: .measurement, options: .duckOthers)
            try session.setActive(true, options: .notifyOthersOnDeactivation)

            let request = SFSpeechAudioBufferRecognitionRequest()
            request.shouldReportPartialResults = true
            request.addsPunctuation = true
            self.request = request

            let input = audioEngine.inputNode
            input.removeTap(onBus: 0)
            input.installTap(onBus: 0, bufferSize: 1024, format: input.outputFormat(forBus: 0), block: Self.makeTapBlock(for: request))
            audioEngine.prepare()
            try audioEngine.start()

            task = recognizer.recognitionTask(with: request, resultHandler: Self.makeResultHandler(onText: { [weak self] text in
                Task { @MainActor in
                    self?.transcript = text
                }
            }, onError: { [weak self] message in
                Task { @MainActor in
                    print("😡 ERROR speech: \(message)")
                    if self?.transcript.isEmpty ?? true {
                        self?.errorMessage = "I couldn’t hear you. Please try again."
                    }
                }
            }))
            print("🎙️ Recording started, format: \(input.outputFormat(forBus: 0))")
            isRecording = true
        } catch {
            errorMessage = error.localizedDescription
            print("😡 ERROR starting recording: \(error)")
            stop()
        }
    }

    func stop() {
        if audioEngine.isRunning {
            audioEngine.stop()
        }
        audioEngine.inputNode.removeTap(onBus: 0)
        request?.endAudio()
        isRecording = false
    }

    func finish() {
        task?.cancel()
        task = nil
        request = nil
        transcript = ""
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    nonisolated static func requestSpeechAuthorization() async -> Bool {
        await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status == .authorized)
            }
        }
    }

    nonisolated static func makeTapBlock(for request: SFSpeechAudioBufferRecognitionRequest) -> AVAudioNodeTapBlock {
        return { buffer, _ in
            request.append(buffer)
        }
    }

    nonisolated static func makeResultHandler(onText: @escaping @Sendable (String) -> Void, onError: @escaping @Sendable (String) -> Void) -> (SFSpeechRecognitionResult?, (any Error)?) -> Void {
        return { result, error in
            if let result {
                onText(result.bestTranscription.formattedString)
            }
            if let error {
                onError("\(error)")
            }
        }
    }
}

