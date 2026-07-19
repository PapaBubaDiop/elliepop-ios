//
//  GameConfirmOverlayView.swift
//  ElliePop
//
//  Created by Vadim Bashurov on 13.04.2026.
//


import UIKit

final class GameConfirmOverlayView: UIView {
    
    private let blurView = UIVisualEffectView(effect: UIBlurEffect(style: .dark))
    private let dimView = UIView()
    private let panelView = UIView()
    
    private let iconImageView = UIImageView()
    private let titleLabel = UILabel()
    private let messageLabel = UILabel()
    
    private let leftButton = IconTextButton()
    private let rightButton = IconTextButton()
    
    private weak var animatedBackgroundView: UIView?
    
    private var onLeft: (() -> Void)?
    private var onRight: (() -> Void)?
    
    func show(
        in parent: UIView,
        iconName: String,
        title: String,
        message: String,
        leftButtonTitle: String,
        rightButtonTitle: String,
        animatedBackgroundView: UIView? = nil,
        onLeft: @escaping () -> Void,
        onRight: @escaping () -> Void
    ) {
        frame = parent.bounds
        
        self.animatedBackgroundView = animatedBackgroundView
        self.onLeft = onLeft
        self.onRight = onRight
        
        iconImageView.image = UIImage(named: iconName)
        titleLabel.text = title
        messageLabel.text = message
        
        leftButton.text = leftButtonTitle
        rightButton.text = rightButtonTitle
        
        alpha = 0
        parent.addSubview(self)
        animateIn()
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
        dimView.backgroundColor = UIColor.black.withAlphaComponent(0.0)
        addSubview(dimView)
        
        panelView.translatesAutoresizingMaskIntoConstraints = false
        panelView.backgroundColor = UIColor.black.withAlphaComponent(0.48)
        panelView.layer.cornerRadius = 28
        panelView.layer.cornerCurve = .continuous
        panelView.layer.borderWidth = 1
        panelView.layer.borderColor = UIColor.white.withAlphaComponent(0.10).cgColor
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
        
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        messageLabel.font = AppFont.title(18)
        messageLabel.textColor = UIColor.white.withAlphaComponent(0.96)
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 3
        
        leftButton.backgroundImage = UIImage(named: "b_6")
        leftButton.icon = UIImage(named: "butt_4")
        leftButton.addTarget(self, action: #selector(leftTapped), for: .touchUpInside)
        
        rightButton.backgroundImage = UIImage(named: "b_6")
        rightButton.icon = UIImage(named: "diablo") // можно заменить на play/continue icon
        rightButton.addTarget(self, action: #selector(rightTapped), for: .touchUpInside)
        
        panelView.addSubview(iconImageView)
        panelView.addSubview(titleLabel)
        panelView.addSubview(messageLabel)
        panelView.addSubview(leftButton)
        panelView.addSubview(rightButton)
        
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
            panelView.centerYAnchor.constraint(equalTo: centerYAnchor),
            panelView.widthAnchor.constraint(equalToConstant: 340),
            panelView.heightAnchor.constraint(equalToConstant: 330),
            
            iconImageView.topAnchor.constraint(equalTo: panelView.topAnchor, constant: 20),
            iconImageView.centerXAnchor.constraint(equalTo: panelView.centerXAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 68),
            iconImageView.heightAnchor.constraint(equalToConstant: 68),
            
            titleLabel.topAnchor.constraint(equalTo: iconImageView.bottomAnchor, constant: 14),
            titleLabel.leadingAnchor.constraint(equalTo: panelView.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: panelView.trailingAnchor, constant: -20),
            
            messageLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 14),
            messageLabel.leadingAnchor.constraint(equalTo: panelView.leadingAnchor, constant: 24),
            messageLabel.trailingAnchor.constraint(equalTo: panelView.trailingAnchor, constant: -24),
            
            leftButton.leadingAnchor.constraint(equalTo: panelView.leadingAnchor, constant: 18),
            leftButton.bottomAnchor.constraint(equalTo: panelView.bottomAnchor, constant: -20),
            leftButton.widthAnchor.constraint(equalToConstant: 140),
            leftButton.heightAnchor.constraint(equalToConstant: 64),
            
            rightButton.trailingAnchor.constraint(equalTo: panelView.trailingAnchor, constant: -18),
            rightButton.bottomAnchor.constraint(equalTo: panelView.bottomAnchor, constant: -20),
            rightButton.widthAnchor.constraint(equalToConstant: 140),
            rightButton.heightAnchor.constraint(equalToConstant: 64)
        ])
    }
    
    private func animateIn() {
        panelView.transform = CGAffineTransform(scaleX: 0.72, y: 0.72)
        panelView.alpha = 0.0
        
        UIView.animate(withDuration: 0.22) {
            self.alpha = 1.0
            self.blurView.alpha = 1.0
            self.dimView.backgroundColor = UIColor.black.withAlphaComponent(0.24)
            self.animatedBackgroundView?.transform = CGAffineTransform(scaleX: 0.965, y: 0.965)
            self.animatedBackgroundView?.alpha = 0.92
        }
        
        UIView.animate(
            withDuration: 0.42,
            delay: 0.02,
            usingSpringWithDamping: 0.62,
            initialSpringVelocity: 5.0,
            options: [.curveEaseOut]
        ) {
            self.panelView.transform = .identity
            self.panelView.alpha = 1.0
        }
    }
    
    private func close(completion: (() -> Void)? = nil) {
        UIView.animate(withDuration: 0.22, animations: {
            self.alpha = 0.0
            self.panelView.transform = CGAffineTransform(scaleX: 0.92, y: 0.92)
            self.animatedBackgroundView?.transform = .identity
            self.animatedBackgroundView?.alpha = 1.0
        }, completion: { _ in
            self.removeFromSuperview()
            completion?()
        })
    }
    
    @objc private func leftTapped() {
        close { [weak self] in
            self?.onLeft?()
        }
    }
    
    @objc private func rightTapped() {
        close { [weak self] in
            self?.onRight?()
        }
    }
}
