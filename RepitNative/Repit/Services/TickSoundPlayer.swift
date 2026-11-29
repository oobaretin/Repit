import AVFoundation

/// Mala sample + synthesized tones (parity with web `audioService`).
@MainActor
final class TickSoundPlayer {
    private var engine: AVAudioEngine?
    private var malaPlayer: AVAudioPlayer?

    func prepare() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true)

        if malaPlayer == nil, let url = Bundle.main.url(forResource: "mala", withExtension: "mp3") {
            malaPlayer = try? AVAudioPlayer(contentsOf: url)
            malaPlayer?.prepareToPlay()
        }
    }

    func play(_ sound: TickSound) {
        guard sound.isAudible else { return }
        prepare()

        switch sound {
        case .mala:
            malaPlayer?.currentTime = 0
            malaPlayer?.play()
        case .gong:
            playClassicTone(frequency: 120, duration: 1.8, peak: 0.5)
        case .crystal:
            playClassicTone(frequency: 2200, duration: 1.2, peak: 0.35)
        case .bowl:
            playClassicTone(frequency: 440, duration: 2.0, peak: 0.35)
            playClassicTone(frequency: 443, duration: 2.0, peak: 0.28)
            playClassicTone(frequency: 880, duration: 1.55, peak: 0.07)
        case .none:
            break
        }
    }

    private func playClassicTone(frequency: Double, duration: Double, peak: Float) {
        let engine = engine ?? {
            let e = AVAudioEngine()
            self.engine = e
            return e
        }()

        let sampleRate = engine.outputNode.outputFormat(forBus: 0).sampleRate
        let frameCount = AVAudioFrameCount(duration * sampleRate)
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount)
        else { return }

        buffer.frameLength = frameCount
        let theta = 2 * Double.pi * frequency / sampleRate
        if let channel = buffer.floatChannelData?[0] {
            for frame in 0..<Int(frameCount) {
                let t = Double(frame) / sampleRate
                let envelope = peak * Float(exp(-3.5 * t))
                channel[frame] = sin(Float(theta * Double(frame))) * envelope
            }
        }

        let player = AVAudioPlayerNode()
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: format)
        if !engine.isRunning {
            try? engine.start()
        }
        player.scheduleBuffer(buffer, at: nil, options: .interrupts, completionHandler: nil)
        player.play()
    }
}