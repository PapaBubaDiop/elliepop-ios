//
//  GameLabel.swift
//  ElliePop
//
//  Created by Vadim Bashurov on 28.03.2026.
//


import UIKit

enum Style {
    case title
    case button
    case score
    case small
}


final class GameLabel: UILabel {
    
    
    var style: Style = .title {
        didSet { applyStyle() }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }
    
    private func setup() {
        textAlignment = .center
        numberOfLines = 1
        layer.masksToBounds = false
        applyStyle()
    }
    
    private func applyStyle() {
        guard let text = text else { return }
        
        let font: UIFont
        let strokeWidth: CGFloat
        let strokeColor: UIColor
        let textColor: UIColor
        
        switch style {
        case .title:
            font = AppFont.title(31)
            strokeWidth = -3
            strokeColor = .brown
            textColor = .white
            
        case .button:
            font = AppFont.title(37)
            strokeWidth = -4
            strokeColor = .brown
            textColor = .white
            
        case .score:
            font = AppFont.title(33)
            strokeWidth = -3
            strokeColor = .black
            textColor = .white
     
        case .small:
            font = AppFont.title(29)
            strokeWidth = -2
            strokeColor = .black
            textColor = .white
        }
        
        let attr: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: textColor,
            .strokeColor: strokeColor,
            .strokeWidth: strokeWidth
        ]
        
        attributedText = NSAttributedString(string: text, attributes: attr)
        
        // 🔥 Jelly shadow
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.6
        layer.shadowRadius = 3
        layer.shadowOffset = CGSize(width: 0, height: 2)
    }
    
    override var text: String? {
        didSet { applyStyle() }
    }
}
