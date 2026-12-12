import AVFoundation

@MainActor
final class TickSoundPlayer {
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

    func play(_ sound: TickSound = .mala) {
        prepare()
        malaPlayer?.currentTime = 0
        malaPlayer?.play()
    }
}