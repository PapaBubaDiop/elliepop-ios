//
//  BrushButton.swift
//  ElliePop
//
//  Created by Vadim Bashurov on 15.04.2026.
//



import UIKit

final class BrushButton: UIControl {
    
    // MARK: - Public
    
    var backgroundImage: UIImage? {
        didSet { backgroundImageView.image = backgroundImage }
    }
    
    var text: String = "" {
        didSet { titleLabel.text = text }
    }
    
    var icon: UIImage? {
        didSet { iconView.image = icon }
    }
    
    var spacing: CGFloat = 0 {
        didSet { stack.spacing = spacing }
    }
    
    // MARK: - Views
    
    private let backgroundImageView = UIImageView()
    private let stack = UIStackView()
    private let iconView = UIImageView()
    private let titleLabel = UILabel()
    
    
    // MARK: - Init
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        translatesAutoresizingMaskIntoConstraints = false
        clipsToBounds = false
        backgroundColor = .clear
        
        backgroundImageView.translatesAutoresizingMaskIntoConstraints = false
        backgroundImageView.contentMode = .scaleToFill
        backgroundImageView.clipsToBounds = true
        backgroundImageView.isUserInteractionEnabled = false
        
        addSubview(backgroundImageView)
        
          
        NSLayoutConstraint.activate([
            backgroundImageView.topAnchor.constraint(equalTo: topAnchor),
            backgroundImageView.bottomAnchor.constraint(equalTo: bottomAnchor),
            backgroundImageView.leadingAnchor.constraint(equalTo: leadingAnchor),
            backgroundImageView.trailingAnchor.constraint(equalTo: trailingAnchor),
            
         ])
        
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .horizontal
        stack.alignment = .center
        stack.distribution = .fill
        stack.spacing = spacing
        stack.isUserInteractionEnabled = false
        
        addSubview(stack)
        
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
        
        iconView.translatesAutoresizingMaskIntoConstraints = false
        iconView.contentMode = .scaleAspectFit
        iconView.isUserInteractionEnabled = false
        
        NSLayoutConstraint.activate([
            iconView.widthAnchor.constraint(equalToConstant: 40),
            iconView.heightAnchor.constraint(equalToConstant: 40)
        ])
        
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = AppFont.title(29)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .left
        titleLabel.isUserInteractionEnabled = false
        
        titleLabel.layer.shadowColor = UIColor.black.cgColor
        titleLabel.layer.shadowOpacity = 0.35
        titleLabel.layer.shadowRadius = 3
        titleLabel.layer.shadowOffset = CGSize(width: 1, height: 3)
        
        stack.addArrangedSubview(iconView)
        stack.addArrangedSubview(titleLabel)
        
        addTarget(self, action: #selector(touchDown), for: [.touchDown, .touchDragEnter])
        addTarget(self, action: #selector(touchUpInsideAction), for: .touchUpInside)
        addTarget(self, action: #selector(touchUpOutsideAction), for: [.touchUpOutside, .touchCancel, .touchDragExit])
    }
    
     
    // MARK: - Touch
    
    @objc private func touchDown() {
        animateJellyPressDown()
     }
    
    @objc private func touchUpInsideAction() {
        animateJellyRelease()
        spawnSparkles()
    }
    
    @objc private func touchUpOutsideAction() {
        animateJellyRelease()
    }
    
    // MARK: - Jelly
    
    private func animateJellyPressDown() {
        UIView.animate(withDuration: 0.09) {
            self.transform = CGAffineTransform(a: 0.94, b: 0.00, c: 0.00, d: 0.90, tx: 0, ty: 0)
            self.alpha = 0.94
        }
    }
    
    private func animateJellyRelease() {
        UIView.animate(
            withDuration: 0.28,
            delay: 0,
            usingSpringWithDamping: 0.42,
            initialSpringVelocity: 5.0,
            options: [.curveEaseOut]
        ) {
            self.transform = .identity
            self.alpha = 1.0
        }
    }
       
    private func spawnSparkles() {
        let sparkleCount = 8
        
        for _ in 0..<sparkleCount {
            let size = CGFloat.random(in: 6...12)
            let sparkle = UIImageView(image: UIImage(named: "star"))
            sparkle.frame = CGRect(x: 0, y: 0, width: size, height: size)
            sparkle.center = CGPoint(
                x: bounds.midX + CGFloat.random(in: -40...40),
                y: bounds.midY + CGFloat.random(in: -18...18)
            )
            sparkle.alpha = 0.0
            sparkle.transform = CGAffineTransform(scaleX: 0.2, y: 0.2)
            sparkle.isUserInteractionEnabled = false
            
            addSubview(sparkle)
            
            let dx = CGFloat.random(in: -30...30)
            let dy = CGFloat.random(in: -30...(-8))
            let rotation = CGFloat.random(in: -1.5...1.5)
            
            UIView.animateKeyframes(withDuration: 0.55, delay: 0, options: [.calculationModeCubic]) {
                UIView.addKeyframe(withRelativeStartTime: 0.0, relativeDuration: 0.2) {
                    sparkle.alpha = 1.0
                    sparkle.transform = .identity
                }
                
                UIView.addKeyframe(withRelativeStartTime: 0.2, relativeDuration: 0.8) {
                    sparkle.center = CGPoint(
                        x: sparkle.center.x + dx,
                        y: sparkle.center.y + dy
                    )
                    sparkle.alpha = 0.0
                    sparkle.transform = CGAffineTransform(rotationAngle: rotation).scaledBy(x: 0.4, y: 0.4)
                }
            } completion: { _ in
                sparkle.removeFromSuperview()
            }
        }
    }
}
