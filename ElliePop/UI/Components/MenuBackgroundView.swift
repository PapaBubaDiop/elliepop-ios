//
//  MenuBackgroundView.swift
//  ElliePop
//
//  Created by Vadim Bashurov on 24.03.2026.
//


import UIKit

final class MenuBackgroundView: UIView {
    
    private let targetBorderLayer = CAShapeLayer()
    let overlay = UIView()
 
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        
        overlay.backgroundColor = UIColor.clear
        overlay.layer.cornerRadius = 30
        overlay.layer.cornerCurve = .continuous
   
        addSubview(overlay)
        overlay.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            overlay.topAnchor.constraint(equalTo: topAnchor),
            overlay.bottomAnchor.constraint(equalTo: bottomAnchor),
            overlay.leadingAnchor.constraint(equalTo: leadingAnchor),
            overlay.trailingAnchor.constraint(equalTo: trailingAnchor)
        ])
    }
    
    
    
    func setDashedBorderColor(_ color: UIColor) {
        targetBorderLayer.strokeColor = color.cgColor
    }
    
    private func setupUI() {
        backgroundColor = .clear
        
        layer.cornerRadius = 30
        layer.cornerCurve = .continuous
        
        targetBorderLayer.fillColor = UIColor.clear.cgColor
        targetBorderLayer.strokeColor = UIColor.red.cgColor
        targetBorderLayer.lineWidth = 11
        targetBorderLayer.opacity = 0.75
        targetBorderLayer.lineDashPattern = [10, 20]
        
        layer.addSublayer(targetBorderLayer)
    }
    
    private func startBorderAnimation() {
        let dash = CABasicAnimation(keyPath: "lineDashPhase")
        dash.fromValue = 30
        dash.toValue = 0
        dash.duration = 0.6
        dash.repeatCount = .infinity
        
        targetBorderLayer.add(dash, forKey: "dash")
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window != nil {
            startBorderAnimation()
        } else {
            stopBorderAnimation()
        }
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        let path = UIBezierPath(
            roundedRect: bounds.insetBy(dx: -8, dy: -8),
            cornerRadius: 45
        )
        targetBorderLayer.path = path.cgPath
    }
    
    func stopBorderAnimation() {
        targetBorderLayer.removeAllAnimations()
    }
    
     
    required init?(coder: NSCoder) {
        fatalError()
    }
}





