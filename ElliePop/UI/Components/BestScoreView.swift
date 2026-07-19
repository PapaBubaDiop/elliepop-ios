//
//  BestScoreView.swift
//  ElliePop
//
//  Created by Vadim Bashurov on 21.04.2026.
//


import UIKit

final class BestScoreView: UIView {
    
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
        backgroundColor = UIColor(red: 0.22, green: 0.08, blue: 0.05, alpha: 0.9)
        layer.cornerRadius = 14
        layer.cornerCurve = .continuous
        
        layer.borderWidth = 1.5
        layer.borderColor = UIColor(red: 0.85, green: 0.35, blue: 0.22, alpha: 1).cgColor
        
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = AppFont.title(20)
        label.textColor = .white
        label.textAlignment = .center
        
        addSubview(label)
        
        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: topAnchor, constant: 6),
            label.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -6),
            label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
            label.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12)
        ])
    }
    
    func configure(current: Int, best: Int) {
        let text = "\(current) / \(best)"
        
        let attributed = NSMutableAttributedString(string: text)
        
        let currentRange = (text as NSString).range(of: "\(current)")
        let bestRange = (text as NSString).range(of: "\(best)")
        
        attributed.addAttribute(.foregroundColor, value: UIColor.white, range: currentRange)
        attributed.addAttribute(.foregroundColor, value: UIColor.systemYellow, range: bestRange)
        
        label.attributedText = attributed
    }
}