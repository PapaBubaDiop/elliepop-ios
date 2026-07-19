//
//  FloatingBubbleView.swift
//  ElliePop
//
//  Created by Vadim Bashurov on 16.04.2026.
//


import UIKit

final class FloatingBubbleView: UIView {
    
    enum FlyStyle {
        case floatUp
        case flyTo(target: UIView, in: UIView)
    }
    
    // MARK: - UI
    
    private let colorView = UIView()              // ← цвет слона
    private let bubbleImageView = UIImageView()   // ← glass overlay
    private let textLabel = UILabel()
    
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
        isUserInteractionEnabled = false
  
        backgroundColor = .clear
        
        // 🔴 Color base
        colorView.translatesAutoresizingMaskIntoConstraints = false
        colorView.layer.cornerRadius = 30
        colorView.layer.cornerCurve = .continuous
        addSubview(colorView)
        colorView.isUserInteractionEnabled = false
        
        // ✨ Bubble overlay
        bubbleImageView.translatesAutoresizingMaskIntoConstraints = false
        bubbleImageView.contentMode = .scaleToFill
        addSubview(bubbleImageView)
        bubbleImageView.isUserInteractionEnabled = false
        // 🔤 Text
        textLabel.translatesAutoresizingMaskIntoConstraints = false
        textLabel.textAlignment = .center
        textLabel.textColor = .white
        textLabel.font = AppFont.title(25)
        textLabel.isUserInteractionEnabled = false
        // shadow (важно для читаемости)
        textLabel.layer.shadowColor = UIColor.black.cgColor
        textLabel.layer.shadowOpacity = 0.6
        textLabel.layer.shadowOffset = CGSize(width: 0, height: 1)
        textLabel.layer.shadowRadius = 2
        
        addSubview(textLabel)
        
        // Layout
        
        NSLayoutConstraint.activate([
            // base color
            colorView.leadingAnchor.constraint(equalTo: leadingAnchor),
            colorView.trailingAnchor.constraint(equalTo: trailingAnchor),
            colorView.topAnchor.constraint(equalTo: topAnchor),
            colorView.bottomAnchor.constraint(equalTo: bottomAnchor),
            
            // bubble overlay slightly bigger
            bubbleImageView.centerXAnchor.constraint(equalTo: centerXAnchor),
            bubbleImageView.centerYAnchor.constraint(equalTo: centerYAnchor),
            bubbleImageView.widthAnchor.constraint(equalToConstant: 70),
            bubbleImageView.heightAnchor.constraint(equalToConstant: 70),
            
            // text
            textLabel.leadingAnchor.constraint(equalTo: leadingAnchor),
            textLabel.trailingAnchor.constraint(equalTo: trailingAnchor),
            textLabel.topAnchor.constraint(equalTo: topAnchor),
            textLabel.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
    
    private func getColor(_ num: Int) -> UIColor {
        var color: UIColor = .darkGray.withAlphaComponent(0.7)
        switch num {
        case 2: color = UIColor(red: 0, green: 0.49, blue: 0.77, alpha: 0.7)
        case 3: color = .red.withAlphaComponent(0.7)
        case 4: color = .green.withAlphaComponent(0.7)
        case 5: color = .brown.withAlphaComponent(0.7)
        case 6: color = .magenta.withAlphaComponent(0.7)
  case _: break
        }
        return color
    }
    
    
    // MARK: - Public
    
    func configure(
        text: String,
        numColor: Int,
        bubbleImage: UIImage? = UIImage(named: "bubble"),
        font: UIFont = AppFont.title(25)
    ) {
        textLabel.text = text
        textLabel.font = font
        bubbleImageView.image = bubbleImage
         colorView.backgroundColor = getColor(numColor)
    }
    
    func show(
        in parent: UIView,
        from startPoint: CGPoint,
        style: FlyStyle
    ) {
        frame = CGRect(x: 0, y: 0, width: 60, height: 60)
        center = startPoint
        alpha = 0.25
        transform = CGAffineTransform(scaleX: 0.25, y: 0.25)
        
        parent.addSubview(self)
        SoundManager.shared.play(.click)

        // POP
        UIView.animate(withDuration: 0.24,
                       delay: 0,
                       options: [.curveEaseOut],
                     animations: {
            self.alpha = 1
            self.transform = .identity
            self.center.y -= 25
        }) { _ in
            
            switch style {
            case .floatUp:
                self.animateFloatUp(from: startPoint)
                
            case .flyTo(let target, let container):
                self.animateFly(to: target, in: container)
            }
        }
    }
    
    // MARK: - Animations
    
    private func animateFloatUp(from startPoint: CGPoint) {
        UIView.animate(
            withDuration: 0.45,
            delay: 0.35,
            animations: {
                self.center.y -= 140
                self.alpha = 0.1
                self.transform = CGAffineTransform(scaleX: 0.7, y: 0.7)
            },
            completion: { _ in
                self.removeFromSuperview()
            }
        )
    }
    
    private func animateFly(to targetView: UIView, in container: UIView) {
        container.layoutIfNeeded()
        
        let targetFrame = targetView.convert(targetView.bounds, to: superview)
        let targetPoint = CGPoint(x: targetFrame.midX, y: targetFrame.midY)
        
        UIView.animate(
            withDuration: 0.6,
            delay: 0.05,
            options: [.curveEaseIn],
            animations: {
                self.center = targetPoint
                self.alpha = 0.95
                
                self.transform = CGAffineTransformMakeRotation(1.5)
            },
            completion: { _ in
        
                self.removeFromSuperview()
            }
        )
    }
}
