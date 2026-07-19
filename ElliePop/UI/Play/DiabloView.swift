//
//  DiabloView.swift
//  ElliePop
//
//  Created by Vadim Bashurov on 13.04.2026.
//



import UIKit

final class DiabloView: UIView {
    
    private let targetBorderLayer = CAShapeLayer()
    let overlay = UIView()
 
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        
        overlay.backgroundColor = UIColor.red.withAlphaComponent(0.25)
        overlay.layer.cornerRadius = 18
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
    
    
    private func setupUI() {
        backgroundColor = .clear
        
        layer.cornerRadius = 7
        layer.cornerCurve = .continuous
        
        targetBorderLayer.fillColor = UIColor.clear.cgColor
        targetBorderLayer.strokeColor = UIColor.red.cgColor
        targetBorderLayer.lineWidth = 7
        targetBorderLayer.opacity = 0.95
        targetBorderLayer.lineDashPattern = [9, 21]
        
        layer.addSublayer(targetBorderLayer)
    }
    
    private func startBorderAnimation() {
        let dash = CABasicAnimation(keyPath: "lineDashPhase")
        dash.fromValue = 30
        dash.toValue = 0
        dash.duration = 1.0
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
            roundedRect: bounds.insetBy(dx: -6, dy: -6),
            cornerRadius: 10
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
