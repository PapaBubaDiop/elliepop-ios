//
//  LastMoveView.swift
//  ElliePop
//
//  Created by Vadim Bashurov on 21.04.2026.
//


import UIKit

final class LastMoveView: UIView {
    
    private let label = UILabel()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    private func setupUI() {
        backgroundColor = UIColor(red: 0.35, green: 0.05, blue: 0.05, alpha: 0.95)
        layer.cornerRadius = 22
        layer.cornerCurve = .continuous
        
        layer.borderWidth = 4
        layer.borderColor = UIColor.red.cgColor
        
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "⚠️ LAST MOVE"
        label.font = AppFont.title(22)
        label.textColor = .systemYellow
        label.textAlignment = .center
        
        addSubview(label)
        
        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: topAnchor, constant: 6),
            label.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -6),
            label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
            label.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12)
        ])
    }
    
    
    func text(_ text: String ) {
        label.text = text
    }
    
    func startAnimation() {
        layer.removeAllAnimations()
        
        let anim = CABasicAnimation(keyPath: "transform.scale")
        anim.fromValue = 1.0
        anim.toValue = 1.06
        anim.duration = 0.5
        anim.autoreverses = true
        anim.repeatCount = .infinity
        
        layer.add(anim, forKey: "pulse")
    }
    
    func stopAnimation() {
        layer.removeAllAnimations()
    }
}
