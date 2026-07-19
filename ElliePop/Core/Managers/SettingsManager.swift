//
//  SettingsManager.swift
//  ElliePop
//
//  Created by Vadim Bashurov on 23.03.2026.
//


import Foundation

final class SettingsManager {
    static let shared = SettingsManager()

    private init() {}

    private enum Keys {
        static let soundEnabled = "ElliePop.settings.soundEnabled"
        static let userName = "ElliePop.settings.userName"
        static let theme = "ElliePop.settings.theme"
    }

    var soundEnabled: Bool {
        get {
            if UserDefaults.standard.object(forKey: Keys.soundEnabled) == nil {
                return true
            }
            return UserDefaults.standard.bool(forKey: Keys.soundEnabled)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Keys.soundEnabled)
        }
    }

    var userName: String {
        get {
            let value = UserDefaults.standard.string(forKey: Keys.userName)?
                .trimmingCharacters(in: .whitespacesAndNewlines)
            return (value?.isEmpty == false) ? value! : "Player"
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Keys.userName)
        }
    }

    var theme: String {
        get { UserDefaults.standard.string(forKey: Keys.theme) ?? "Classic" }
        set { UserDefaults.standard.set(newValue, forKey: Keys.theme) }
    }
}