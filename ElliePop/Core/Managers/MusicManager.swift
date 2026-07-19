//
//  MusicManager.swift
//  ElliePop
//
//  Created by Vadim Bashurov on 24.04.2026.
//


import AVFoundation

final class MusicManager {
    
    static let shared = MusicManager()
    
    private var player: AVAudioPlayer?
    private var currentTrackName: String?
    
    private init() {}
    
    func playMenuMusic() {
        playLoop(name: "zodiak", ext: "mp3")
    }
    
    func stop() {
        player?.stop()
        player = nil
        currentTrackName = nil
    }
    
    func refreshForSettings() {
        if SettingsStorage.shared.settings.soundOn {
            playMenuMusic()
        } else {
            stop()
        }
    }
    
    private func playLoop(name: String, ext: String) {
        guard SettingsStorage.shared.settings.soundOn else {
            stop()
            return
        }
        
        if currentTrackName == name, player?.isPlaying == true {
            return
        }
        
        guard let url = Bundle.main.url(forResource: name, withExtension: ext) else {
            print("Missing music file: \(name).\(ext)")
            return
        }
        
        do {
            let audio = try AVAudioPlayer(contentsOf: url)
            audio.numberOfLoops = -1
            audio.volume = 0.45
            audio.prepareToPlay()
            audio.play()
            
            player = audio
            currentTrackName = name
        } catch {
            print("Music error:", error.localizedDescription)
        }
    }
}