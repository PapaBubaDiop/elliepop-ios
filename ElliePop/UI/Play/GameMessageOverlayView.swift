//
//  GameMessageOverlayView.swift
//  ElliePop
//
//  Created by Vadim Bashurov on 13.04.2026.
//


import UIKit

final class GameMessageOverlayView: UIView {
    
    private let blurView = UIVisualEffectView(effect: UIBlurEffect(style: .dark))
    private let dimView = UIView()
    private let panelView = UIView()
    
    private let iconImageView = UIImageView()
    private let titleLabel = UILabel()
    private let messageLabel = UILabel()
    private let okButton = IconTextButton()
    
    private weak var animatedBackgroundView: UIView?
    private var onClose: (() -> Void)?
    
    func show(
        in parent: UIView,
        iconName: String,
        title: String,
        message: String,
        buttonTitle: String = "OK",
        good: Bool,
        animatedBackgroundView: UIView? = nil,
        completion: @escaping () -> Void
    ) {
        frame = parent.bounds
        alpha = 0
        onClose = completion
        self.animatedBackgroundView = animatedBackgroundView
        
        iconImageView.image = UIImage(named: iconName)
        titleLabel.text = title
        messageLabel.text = message
        okButton.text = buttonTitle
        
        parent.addSubview(self)
        animateIn(good)
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    private func setupUI() {
        backgroundColor = .clear
        
        blurView.translatesAutoresizingMaskIntoConstraints = false
        blurView.alpha = 0.0
        addSubview(blurView)
        
        dimView.translatesAutoresizingMaskIntoConstraints = false
        dimView.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        addSubview(dimView)
        
        panelView.translatesAutoresizingMaskIntoConstraints = false
        panelView.backgroundColor = UIColor.black.withAlphaComponent(0.2)
        panelView.layer.cornerRadius = 28
        panelView.layer.cornerCurve = .continuous
         addSubview(panelView)
        
        panelView.layer.shadowColor = UIColor.black.cgColor
        panelView.layer.shadowOpacity = 0.35
        panelView.layer.shadowRadius = 18
        panelView.layer.shadowOffset = CGSize(width: 0, height: 8)
        
        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        iconImageView.contentMode = .scaleAspectFit
        
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = AppFont.title(28)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 2
        titleLabel.layer.shadowColor = UIColor.black.cgColor
        titleLabel.layer.shadowOpacity = 0.3
        titleLabel.layer.shadowRadius = 4
        titleLabel.layer.shadowOffset = CGSize(width: 0, height: 2)
        
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        messageLabel.font = AppFont.title(18)
        messageLabel.textColor = UIColor.white.withAlphaComponent(0.96)
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 4
        
        okButton.backgroundImage = UIImage(named: "b_6")
        okButton.icon = UIImage(named: "star")
        okButton.text = "OK"
        okButton.addTarget(self, action: #selector(okTapped), for: .touchUpInside)
        
        panelView.addSubview(iconImageView)
        panelView.addSubview(titleLabel)
        panelView.addSubview(messageLabel)
        panelView.addSubview(okButton)
        
        NSLayoutConstraint.activate([
            blurView.topAnchor.constraint(equalTo: topAnchor),
            blurView.bottomAnchor.constraint(equalTo: bottomAnchor),
            blurView.leadingAnchor.constraint(equalTo: leadingAnchor),
            blurView.trailingAnchor.constraint(equalTo: trailingAnchor),
            
            dimView.topAnchor.constraint(equalTo: topAnchor),
            dimView.bottomAnchor.constraint(equalTo: bottomAnchor),
            dimView.leadingAnchor.constraint(equalTo: leadingAnchor),
            dimView.trailingAnchor.constraint(equalTo: trailingAnchor),
            
            panelView.centerXAnchor.constraint(equalTo: centerXAnchor),
            panelView.centerYAnchor.constraint(equalTo: centerYAnchor,constant: 40),
            panelView.widthAnchor.constraint(equalToConstant: 320),
            panelView.heightAnchor.constraint(equalToConstant: 380),
            
            iconImageView.topAnchor.constraint(equalTo: panelView.topAnchor, constant: 40),
            iconImageView.centerXAnchor.constraint(equalTo: panelView.centerXAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 68),
            iconImageView.heightAnchor.constraint(equalToConstant: 68),
            
            titleLabel.topAnchor.constraint(equalTo: iconImageView.bottomAnchor, constant: 14),
            titleLabel.leadingAnchor.constraint(equalTo: panelView.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: panelView.trailingAnchor, constant: -20),
            
            messageLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 14),
            messageLabel.leadingAnchor.constraint(equalTo: panelView.leadingAnchor, constant: 24),
            messageLabel.trailingAnchor.constraint(equalTo: panelView.trailingAnchor, constant: -24),
            
            okButton.centerXAnchor.constraint(equalTo: panelView.centerXAnchor),
            okButton.bottomAnchor.constraint(equalTo: panelView.bottomAnchor, constant: -40),
            okButton.widthAnchor.constraint(equalToConstant: 180),
            okButton.heightAnchor.constraint(equalToConstant: 64)
        ])
    }
    
    private func animateIn(_ good: Bool) {
        panelView.transform = CGAffineTransform(scaleX: 0.72, y: 0.72)
        panelView.alpha = 0.0
        iconImageView.transform = CGAffineTransform(scaleX: 0.6, y: 0.6)
        iconImageView.alpha = 0.0
        
        UIView.animate(withDuration: 0.22) {
            self.alpha = 1.0
            self.blurView.alpha = 0.2
            self.dimView.backgroundColor = UIColor.black.withAlphaComponent(0.5)
            self.animatedBackgroundView?.transform = CGAffineTransform(scaleX: 0.965, y: 0.965)
            self.animatedBackgroundView?.alpha = 0.5
        }
        
        UIView.animate(
            withDuration: 0.42,
            delay: 0.02,
            usingSpringWithDamping: 0.62,
            initialSpringVelocity: 5.0,
            options: [.curveEaseOut]
        ) {
            self.panelView.transform = .identity
            self.panelView.alpha = 1
        }
        
        UIView.animate(
            withDuration: 0.34,
            delay: 0.08,
            usingSpringWithDamping: 0.55,
            initialSpringVelocity: 5.5,
            options: [.curveEaseOut]
        ) {
            self.iconImageView.transform = .identity
            self.iconImageView.alpha = 1.0
            
            SoundManager.shared.play(good ? .good : . bad)
      
        }
        
        spawnSparklesAroundIcon()
    }
    
    @objc private func okTapped() {
        UIView.animate(withDuration: 0.22, animations: {
            self.alpha = 0.0
            self.panelView.transform = CGAffineTransform(scaleX: 0.92, y: 0.92)
            self.animatedBackgroundView?.transform = .identity
            self.animatedBackgroundView?.alpha = 0.85
        }, completion: { _ in
            self.removeFromSuperview()
            self.onClose?()
        })
    }
    
    private func spawnSparklesAroundIcon() {
        layoutIfNeeded()
        
        let iconFrame = iconImageView.convert(iconImageView.bounds, to: self)
        let center = CGPoint(x: iconFrame.midX, y: iconFrame.midY)
        
        for _ in 0..<10 {
            let size = CGFloat.random(in: 8...14)
            let sparkle = UIImageView(image: UIImage(named: "star"))
            sparkle.frame = CGRect(x: 0, y: 0, width: size, height: size)
            sparkle.center = CGPoint(
                x: center.x + CGFloat.random(in: -38...38),
                y: center.y + CGFloat.random(in: -26...26)
            )
            sparkle.alpha = 0.0
            sparkle.transform = CGAffineTransform(scaleX: 0.2, y: 0.2)
            sparkle.isUserInteractionEnabled = false
            
            addSubview(sparkle)
            
            let dx = CGFloat.random(in: -22...22)
            let dy = CGFloat.random(in: -22...22)
            let rotation = CGFloat.random(in: -1.6...1.6)
            
            UIView.animateKeyframes(withDuration: 0.55, delay: Double.random(in: 0...0.08), options: [.calculationModeCubic]) {
                UIView.addKeyframe(withRelativeStartTime: 0.0, relativeDuration: 0.25) {
                    sparkle.alpha = 1.0
                    sparkle.transform = .identity
                }
                UIView.addKeyframe(withRelativeStartTime: 0.25, relativeDuration: 0.75) {
                    sparkle.center = CGPoint(x: sparkle.center.x + dx, y: sparkle.center.y + dy)
                    sparkle.alpha = 0.0
                    sparkle.transform = CGAffineTransform(rotationAngle: rotation).scaledBy(x: 0.35, y: 0.35)
                }
            } completion: { _ in
                sparkle.removeFromSuperview()
            }
        }
    }
}
