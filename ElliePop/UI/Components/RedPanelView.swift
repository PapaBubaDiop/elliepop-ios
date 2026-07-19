//
//  RedPanelView.swift
//  ElliePop
//
//  Created by Vadim Bashurov on 13.04.2026.
//
import UIKit

final class RedPanelView: UIView {

    private let borderLayer = CAShapeLayer()
  
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }
    
    private func setup() {
        backgroundColor = .clear
        
        
         borderLayer.lineWidth = 20
        
        layer.addSublayer(borderLayer)
        
        layer.cornerRadius = 40
        layer.masksToBounds = true
    }
    
    
    func setColor(_ color: Int) {
        if color==3 {
            borderLayer.fillColor = UIColor.red.withAlphaComponent(0.02).cgColor
            borderLayer.strokeColor = UIColor.red.cgColor
        } else if color==1 {
            borderLayer.strokeColor = CGColor(red: 0.02, green: 0.48, blue: 0.96, alpha: 0.8)
             borderLayer.fillColor = CGColor(red: 0.02, green: 0.48, blue: 0.96, alpha: 0.05)
     
        } else {
            borderLayer.fillColor = UIColor.yellow.withAlphaComponent(0.05).cgColor
            borderLayer.strokeColor = UIColor.yellow.cgColor
 
        }
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        
         let path = UIBezierPath(
            roundedRect: bounds,
            cornerRadius: layer.cornerRadius
        )
        
        borderLayer.path = path.cgPath
        borderLayer.frame = bounds
    }
}
