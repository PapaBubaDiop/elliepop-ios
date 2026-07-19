import AVFoundation

enum SFX: String, CaseIterable {
    case click = "sfx_score"
    case sling = "sfx_sling"
    case shift = "sfx_shift"
    case drop  = "sfx_drop"
    case merge_1 = "sfx_merge_1"
    case merge_2 = "sfx_merge_2"
    case pot_2 = "sfx_pot"
    case merge_3 = "sfx_merge_3"
    case level = "sfx_level"
    case bonus = "sfx_yes"
    case end = "sfx_end"
    case oops = "sfx_alarm"
    case good = "sfx_pink"
    case bad = "sfx_final"
    case pot = "sfx_pot2"
    case out = "sfx_out"
    case counter = "sfx_counter"
    case clear = "sfx_clear"
}

final class SoundManager {
    
    static let shared = SoundManager()
    
    private var players: [SFX: AVAudioPlayer] = [:]
    private var overlapPlayers: [AVAudioPlayer] = []
    
    private var didWarmUpAudioSession = false
    
    private init() {}
    
    // MARK: - Public
    
    func configure() {
        warmUpAudioSessionIfNeeded()
        preloadAll()
    }
    
     
    func play(_ sound: SFX, overlap: Bool = true) {
        guard SettingsStorage.shared.settings.soundOn else { return }
                
        warmUpAudioSessionIfNeeded()
        
        if overlap {
            playOverlapping(sound)
        } else {
            guard let player = players[sound] else {
                return
            }
            player.currentTime = 0
            player.play()
        }
    }
    
    // MARK: - Private
    
    private func warmUpAudioSessionIfNeeded() {
        guard !didWarmUpAudioSession else { return }
        didWarmUpAudioSession = true
        
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
        } catch {
            print("SoundManager audio session error: \(error)")
        }
    }
    
    private func preloadAll() {
        for sound in SFX.allCases {
            preload(sound)
        }
    }
    
    private func preload(_ sound: SFX) {
        guard players[sound] == nil else { return }
        guard let url = Bundle.main.url(forResource: sound.rawValue, withExtension: "caf") else {
            print("Missing sound file: \(sound.rawValue).caf")
            return
        }
        
        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.prepareToPlay()
            player.volume = 1.0
            players[sound] = player
        } catch {
            print("Failed to preload sound \(sound.rawValue): \(error)")
        }
    }
    
    private func playOverlapping(_ sound: SFX) {
        guard let url = Bundle.main.url(forResource: sound.rawValue, withExtension: "caf") else {
            return
        }
        
        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.volume = 1.0
            player.prepareToPlay()
            player.play()
      //      print("play sound \(sound.rawValue)")
            overlapPlayers.append(player)
            cleanupFinishedOverlapPlayers()
        } catch {
            print("Failed to play overlapping sound \(sound.rawValue): \(error)")
        }
    }
    
    private func cleanupFinishedOverlapPlayers() {
        overlapPlayers.removeAll { !$0.isPlaying }
    }
}
