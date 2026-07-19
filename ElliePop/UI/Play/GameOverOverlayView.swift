//
//  GameOverOverlayView.swift
//  ElliePop
//
//  Created by Vadim Bashurov on 19.04.2026.
//


import UIKit

struct GameOverStats {
    let score: Int
    let bonuses: Int
    let levelsPassed: Int
    
    var starRate: Int {
        let raw = max(0,(levelsPassed / 5) - 2)
            + max(0,(bonuses / 20) - 2)
            + max(0,(score / 1000) - 2)
        
        return min(10, max(0, raw))
    }
}

final class GameOverOverlayView: UIView {
    
    private let blurView = UIVisualEffectView(effect: UIBlurEffect(style: .dark))
    private let dimView = UIView()
    private let panelView = UIView()
    
    private let iconImageView = UIImageView()
    private let titleLabel = UILabel()
    
    private let scoreRow = StatRowView()
    private let bonusesRow = StatRowView()
    private let levelsRow = StatRowView()
    private let rateLabel = UILabel()
    
    private let starsStack = UIStackView()
    private var starViews: [UIImageView] = []
    
    private let menuButton = IconTextButton()
    
    private weak var animatedBackgroundView: UIView?
    private var onClose: (() -> Void)?
    
    func show(
        in parent: UIView,
        stats: GameOverStats,
        animatedBackgroundView: UIView? = nil,
        completion: @escaping () -> Void
    ) {
        frame = parent.bounds
        alpha = 0
        
        self.animatedBackgroundView = animatedBackgroundView
        self.onClose = completion
        
        iconImageView.image = UIImage(named: "complete_lost")
        titleLabel.text = "GAME OVER"
        
        scoreRow.configure(icon: UIImage(named: "star"), title: "Score", value: "\(stats.score)/5000")
        bonusesRow.configure(icon: UIImage(named: "brush"), title: "Bonuses", value: "\(stats.bonuses)/100")
        levelsRow.configure(icon: UIImage(named: "bubble"), title: "Levels", value: "\(stats.levelsPassed)/25")
        
        rateLabel.text = "Star Rate: \(stats.starRate) / 10"
        updateStars(filled: stats.starRate)
        
        parent.addSubview(self)
        animateIn()
        
        if stats.starRate >= 10 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                self.spawnFullScreenStarSalute()
            }
            shake()
        }
     
    }
    
    
     
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    private func spawnFullScreenStarSalute() {
        let count = 80
        
        for i in 0..<count {
            let size = CGFloat.random(in: 14...34)
            let star = UIImageView(image: UIImage(named: "star"))
            star.frame = CGRect(x: 0, y: 0, width: size, height: size)
            
            let startX = CGFloat.random(in: 20...(bounds.width - 20))
            star.center = CGPoint(x: startX, y: bounds.height + CGFloat.random(in: 20...120))
            
            star.alpha = 0
            star.contentMode = .scaleAspectFit
            star.layer.zPosition = 9999
            
            addSubview(star)
            
            let endX = startX + CGFloat.random(in: -150...150)
            let endY = CGFloat.random(in: -100...(bounds.height * 0.75))
            let rotation = CGFloat.random(in: -4.0...4.0)
            let delay = Double(i) * 0.012
            
            UIView.animateKeyframes(
                withDuration: 1.35,
                delay: delay,
                options: [.calculationModeCubic]
            ) {
                UIView.addKeyframe(withRelativeStartTime: 0.0, relativeDuration: 0.18) {
                    star.alpha = 1
                    star.transform = CGAffineTransform(scaleX: 1.2, y: 1.2)
                }
                
                UIView.addKeyframe(withRelativeStartTime: 0.18, relativeDuration: 0.52) {
                    star.center = CGPoint(x: endX, y: endY)
                    star.transform = CGAffineTransform(rotationAngle: rotation)
                        .scaledBy(x: 1.0, y: 1.0)
                }
                
                UIView.addKeyframe(withRelativeStartTime: 0.70, relativeDuration: 0.30) {
                    star.center = CGPoint(
                        x: endX + CGFloat.random(in: -40...40),
                        y: endY + CGFloat.random(in: 120...260)
                    )
                    star.alpha = 0
                    star.transform = CGAffineTransform(rotationAngle: rotation * 1.5)
                        .scaledBy(x: 0.25, y: 0.25)
                }
            } completion: { _ in
                star.removeFromSuperview()
            }
        }
    }
    
    
    func shake() {
        UIView.animate(
            withDuration: 0.35,
            delay: 0.25,
            usingSpringWithDamping: 0.45,
            initialSpringVelocity: 4
        ) {
            self.panelView.transform = CGAffineTransform(scaleX: 1.06, y: 1.06)
        } completion: { _ in
            UIView.animate(withDuration: 0.18) {
                self.panelView.transform = .identity
            }
        }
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
        panelView.backgroundColor = UIColor.black.withAlphaComponent(0.50)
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
        
        rateLabel.translatesAutoresizingMaskIntoConstraints = false
        rateLabel.font = AppFont.title(20)
        rateLabel.textColor = .white
        rateLabel.textAlignment = .center
        
        starsStack.translatesAutoresizingMaskIntoConstraints = false
        starsStack.axis = .horizontal
        starsStack.alignment = .center
        starsStack.distribution = .fillEqually
        starsStack.spacing = 4
        
        for _ in 0..<10 {
            let starView = UIImageView()
            starView.contentMode = .scaleAspectFit
            starView.image = UIImage(named: "star")
            starView.alpha = 0.18
            starViews.append(starView)
            starsStack.addArrangedSubview(starView)
        }
        
        menuButton.backgroundImage = UIImage(named: "b_6")
        menuButton.icon = UIImage(named: "b_4")
        menuButton.text = "Menu"
        menuButton.addTarget(self, action: #selector(menuTapped), for: .touchUpInside)
        
        panelView.addSubview(iconImageView)
        panelView.addSubview(titleLabel)
        panelView.addSubview(scoreRow)
        panelView.addSubview(bonusesRow)
        panelView.addSubview(levelsRow)
        panelView.addSubview(rateLabel)
        panelView.addSubview(starsStack)
        panelView.addSubview(menuButton)
        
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
            panelView.heightAnchor.constraint(equalToConstant: 460),
            
            iconImageView.topAnchor.constraint(equalTo: panelView.topAnchor, constant: 18),
            iconImageView.centerXAnchor.constraint(equalTo: panelView.centerXAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 64),
            iconImageView.heightAnchor.constraint(equalToConstant: 64),
            
            titleLabel.topAnchor.constraint(equalTo: iconImageView.bottomAnchor, constant: 10),
            titleLabel.leadingAnchor.constraint(equalTo: panelView.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: panelView.trailingAnchor, constant: -20),
            
            scoreRow.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 18),
            scoreRow.leadingAnchor.constraint(equalTo: panelView.leadingAnchor, constant: 24),
            scoreRow.trailingAnchor.constraint(equalTo: panelView.trailingAnchor, constant: -24),
            scoreRow.heightAnchor.constraint(equalToConstant: 34),
            
            bonusesRow.topAnchor.constraint(equalTo: scoreRow.bottomAnchor, constant: 10),
            bonusesRow.leadingAnchor.constraint(equalTo: panelView.leadingAnchor, constant: 24),
            bonusesRow.trailingAnchor.constraint(equalTo: panelView.trailingAnchor, constant: -24),
            bonusesRow.heightAnchor.constraint(equalToConstant: 34),
            
            levelsRow.topAnchor.constraint(equalTo: bonusesRow.bottomAnchor, constant: 10),
            levelsRow.leadingAnchor.constraint(equalTo: panelView.leadingAnchor, constant: 24),
            levelsRow.trailingAnchor.constraint(equalTo: panelView.trailingAnchor, constant: -24),
            levelsRow.heightAnchor.constraint(equalToConstant: 34),
            
            rateLabel.topAnchor.constraint(equalTo: levelsRow.bottomAnchor, constant: 20),
            rateLabel.leadingAnchor.constraint(equalTo: panelView.leadingAnchor, constant: 20),
            rateLabel.trailingAnchor.constraint(equalTo: panelView.trailingAnchor, constant: -20),
            
            starsStack.topAnchor.constraint(equalTo: rateLabel.bottomAnchor, constant: 12),
            starsStack.leadingAnchor.constraint(equalTo: panelView.leadingAnchor, constant: 20),
            starsStack.trailingAnchor.constraint(equalTo: panelView.trailingAnchor, constant: -20),
            starsStack.heightAnchor.constraint(equalToConstant: 28),
            
            menuButton.centerXAnchor.constraint(equalTo: panelView.centerXAnchor),
            menuButton.bottomAnchor.constraint(equalTo: panelView.bottomAnchor, constant: -18),
            menuButton.widthAnchor.constraint(equalToConstant: 190),
            menuButton.heightAnchor.constraint(equalToConstant: 64)
        ])
    }
    
    private func updateStars(filled: Int) {
        for (index, starView) in starViews.enumerated() {
            starView.alpha = index < filled ? 1.0 : 0.18
        }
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
    
    @objc private func menuTapped() {
        UIView.animate(withDuration: 0.22, animations: {
            self.alpha = 0.0
            self.panelView.transform = CGAffineTransform(scaleX: 0.92, y: 0.92)
            self.animatedBackgroundView?.transform = .identity
            self.animatedBackgroundView?.alpha = 1.0
        }, completion: { _ in
            self.removeFromSuperview()
            self.onClose?()
        })
    }
}
