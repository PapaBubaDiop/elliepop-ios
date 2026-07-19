//
//  SettingsPopupViewController.swift
//  ElliePop
//
//  Created by Vadim Bashurov on 24.03.2026.
//

import UIKit

struct Settings {
    var soundOn: Bool
    var shareOn: Bool
    var ellieThemeOn: Bool
}

final class SettingsStorage {
    
    static let shared = SettingsStorage()
    
    private enum Keys {
        static let sound = "sound_on"
        static let share = "share_on"
        static let ellie = "ellie_theme_on"
    }
    
    var settings: Settings {
        get {
            Settings(
                soundOn: UserDefaults.standard.object(forKey: Keys.sound) as? Bool ?? true,
                shareOn: UserDefaults.standard.object(forKey: Keys.share) as? Bool ?? true,
                ellieThemeOn: UserDefaults.standard.object(forKey: Keys.ellie) as? Bool ?? true
            )
        }
        set {
            UserDefaults.standard.set(newValue.soundOn, forKey: Keys.sound)
            UserDefaults.standard.set(newValue.shareOn, forKey: Keys.share)
            UserDefaults.standard.set(newValue.ellieThemeOn, forKey: Keys.ellie)
        }
    }
}

final class JellySettingsRowView: UIView {
    
    let iconView = UIImageView()
    let titleLabel = UILabel()
    let toggle = UISwitch()
    
    init(title: String, systemImage: String) {
        super.init(frame: .zero)
        
        translatesAutoresizingMaskIntoConstraints = false
        
        backgroundColor = UIColor.white.withAlphaComponent(0.08)
        layer.cornerRadius = 22
        layer.cornerCurve = .continuous
        layer.borderWidth = 1
        layer.borderColor = UIColor.white.withAlphaComponent(0.10).cgColor
        
        layer.shadowColor = UIColor.red.cgColor
        layer.shadowOpacity = 0.12
        layer.shadowRadius = 10
        layer.shadowOffset = CGSize(width: 0, height: 4)
        
        iconView.translatesAutoresizingMaskIntoConstraints = false
        iconView.image = UIImage(systemName: systemImage)
        iconView.tintColor = UIColor.white.withAlphaComponent(0.95)
        iconView.contentMode = .scaleAspectFit
        
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = title
        titleLabel.textColor = .white
        titleLabel.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        
        toggle.translatesAutoresizingMaskIntoConstraints = false
        toggle.onTintColor = UIColor.systemRed
        toggle.thumbTintColor = .white
        
        addSubview(iconView)
        addSubview(titleLabel)
        addSubview(toggle)
        
        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: 68),
            
            iconView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 18),
            iconView.centerYAnchor.constraint(equalTo: centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 22),
            iconView.heightAnchor.constraint(equalToConstant: 22),
            
            titleLabel.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: 14),
            titleLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
            
            toggle.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -18),
            toggle.centerYAnchor.constraint(equalTo: centerYAnchor),
            
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: toggle.leadingAnchor, constant: -12)
        ])
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

final class SettingsPopupViewController: UIViewController {
    
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    
    private let soundRow = JellySettingsRowView(title: "Sound", systemImage: "speaker.wave.2.fill")
    private let shareRow = JellySettingsRowView(title: "Share Result", systemImage: "square.and.arrow.up.fill")
    private let ellieRow = JellySettingsRowView(title: "Ellie Theme", systemImage: "sparkles")
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        addJellyGloss(to: soundRow)
        addJellyGloss(to: shareRow)
        addJellyGloss(to: ellieRow)
        loadSettings()
        bind()
    }
    
    
    private func addJellyGloss(to view: UIView) {
        let gloss = CAGradientLayer()
        gloss.colors = [
            UIColor.white.withAlphaComponent(0.18).cgColor,
            UIColor.white.withAlphaComponent(0.05).cgColor,
            UIColor.clear.cgColor
        ]
        gloss.locations = [0.0, 0.35, 1.0]
        gloss.startPoint = CGPoint(x: 0.5, y: 0.0)
        gloss.endPoint = CGPoint(x: 0.5, y: 1.0)
        gloss.frame = CGRect(x: 0, y: 0, width: view.bounds.width - 40, height: 34)
        gloss.cornerRadius = 22
        view.layer.insertSublayer(gloss, at: 0)
    }
    
    private func setupUI() {
        view.backgroundColor = UIColor(red: 0.20, green: 0.03, blue: 0.05, alpha: 1.0)
        view.layer.cornerRadius = 30
        view.layer.cornerCurve = .continuous
        view.layer.masksToBounds = true
        
        let glowView = UIView()
        glowView.translatesAutoresizingMaskIntoConstraints = false
        glowView.isUserInteractionEnabled = false
        glowView.backgroundColor = UIColor.white.withAlphaComponent(0.04)
        glowView.layer.cornerRadius = 30
        glowView.layer.cornerCurve = .continuous
        
        view.addSubview(glowView)
        
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "Settings"
        titleLabel.textColor = .white
        titleLabel.font = UIFont.systemFont(ofSize: 28, weight: .bold)
        titleLabel.textAlignment = .center
        
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.text = "Game preferences"
        subtitleLabel.textColor = UIColor.white.withAlphaComponent(0.70)
        subtitleLabel.font = UIFont.systemFont(ofSize: 15, weight: .medium)
        subtitleLabel.textAlignment = .center
        
        let stack = UIStackView(arrangedSubviews: [soundRow, shareRow, ellieRow])
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.spacing = 14
        
        view.addSubview(titleLabel)
        view.addSubview(subtitleLabel)
        view.addSubview(stack)
        
        NSLayoutConstraint.activate([
            glowView.topAnchor.constraint(equalTo: view.topAnchor),
            glowView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            glowView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            glowView.heightAnchor.constraint(equalToConstant: 120),
            
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 14),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 6),
            subtitleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            subtitleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            stack.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 22),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20)
        ])
    }
    
    private func loadSettings() {
        let settings = SettingsStorage.shared.settings
        soundRow.toggle.isOn = settings.soundOn
        shareRow.toggle.isOn = settings.shareOn
        ellieRow.toggle.isOn = settings.ellieThemeOn
    }
    
    private func bind() {
        soundRow.toggle.addTarget(self, action: #selector(valueChanged(_:)), for: .valueChanged)
        shareRow.toggle.addTarget(self, action: #selector(valueChanged(_:)), for: .valueChanged)
        ellieRow.toggle.addTarget(self, action: #selector(valueChanged(_:)), for: .valueChanged)
    }
    
    @objc private func valueChanged(_ sender: UISwitch) {
        SettingsStorage.shared.settings = Settings(
            soundOn: soundRow.toggle.isOn,
            shareOn: shareRow.toggle.isOn,
            ellieThemeOn: ellieRow.toggle.isOn
        )
        
        MusicManager.shared.refreshForSettings()
        
        UIView.animate(withDuration: 0.16,
                       animations: {
            sender.transform = CGAffineTransform(scaleX: 1.08, y: 1.08)
        }, completion: { _ in
            UIView.animate(withDuration: 0.16) {
                sender.transform = .identity
            }
        })
    }
}
