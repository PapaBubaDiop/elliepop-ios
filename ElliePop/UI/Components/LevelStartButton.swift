//
//  LevelStartButton.swift
//  ElliePop
//
//  Created by Vadim Bashurov on 02.04.2026.
//


import UIKit

final class LevelStartButton: UIControl {
    
    // MARK: - Public
    
    var title: String = "PLAY" {
        didSet {
            titleLabel.text = title
        }
    }
    
    var backgroundImage: UIImage? {
        didSet {
            backgroundImageView.image = backgroundImage
        }
    }
    
    // MARK: - Private
    
    private let backgroundImageView = UIImageView()
    private let titleLabel = UILabel()
    
    // MARK: - Init
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setupActions()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
        setupActions()
    }
    
  
    func setTitleStyle(size: CGFloat, color: UIColor = .white) {
        titleLabel.font = AppFont.title(size)
        titleLabel.textColor = color
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        translatesAutoresizingMaskIntoConstraints = false
        backgroundColor = .clear
        
        backgroundImageView.translatesAutoresizingMaskIntoConstraints = false
        backgroundImageView.contentMode = .scaleToFill
        backgroundImageView.clipsToBounds = false
        backgroundImageView.isUserInteractionEnabled = false
        
        titleLabel.font = AppFont.title(21)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
        
        // красивый shadow как в игре
        titleLabel.layer.shadowColor = UIColor.black.cgColor
        titleLabel.layer.shadowOpacity = 0.35
        titleLabel.layer.shadowRadius = 3
        titleLabel.layer.shadowOffset = CGSize(width: 0, height: 2)
      
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = title
        titleLabel.isUserInteractionEnabled = false
        
        
        addSubview(backgroundImageView)
        addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            backgroundImageView.topAnchor.constraint(equalTo: topAnchor),
            backgroundImageView.bottomAnchor.constraint(equalTo: bottomAnchor),
            backgroundImageView.leadingAnchor.constraint(equalTo: leadingAnchor),
            backgroundImageView.trailingAnchor.constraint(equalTo: trailingAnchor),
            
            titleLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: centerYAnchor, constant: -2),
            titleLabel.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -12),
            
         ])
    }
    
    private func setupActions() {
        addTarget(self, action: #selector(touchDown), for: [.touchDown, .touchDragEnter])
        addTarget(self, action: #selector(touchUp), for: [.touchUpInside, .touchUpOutside, .touchCancel, .touchDragExit])
    }
    
    // MARK: - Animations
    
    @objc private func touchDown() {
        UIView.animate(withDuration: 0.12) {
            self.transform = CGAffineTransform(scaleX: 0.96, y: 0.96)
            self.alpha = 0.94
        }
    }
    
    @objc private func touchUp() {
        UIView.animate(withDuration: 0.14) {
            self.transform = .identity
            self.alpha = 1.0
        }
    }
}
