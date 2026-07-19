//
//  MenuJellyButton.swift
//  ElliePop
//
//  Created by Vadim Bashurov on 27.03.2026.
//


import UIKit

final class MenuJellyButton: UIControl {
    
    private let bgImageView = UIImageView()
    private let iconImageView = UIImageView()
    private let titleLabelView = GameLabel()
    
    var title: String = "" {
        didSet { titleLabelView.text = title }
    }
    
    var image: UIImage? {
        didSet { bgImageView.image = image }
    }
    
    var icon: UIImage? {
        didSet { iconImageView.image = icon }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError()
    }
    
    func textSize(style: Style) {
        titleLabelView.style = style
    }
    
    private func setupUI() {
        translatesAutoresizingMaskIntoConstraints = false
        
        bgImageView.translatesAutoresizingMaskIntoConstraints = false
        bgImageView.contentMode = .scaleToFill
        
        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        iconImageView.contentMode = .scaleAspectFit
        
        titleLabelView.translatesAutoresizingMaskIntoConstraints = false
        titleLabelView.style = .button
        
         titleLabelView.textAlignment = .center
        
        addSubview(bgImageView)
        addSubview(iconImageView)
        addSubview(titleLabelView)
        
        NSLayoutConstraint.activate([
            bgImageView.topAnchor.constraint(equalTo: topAnchor),
            bgImageView.bottomAnchor.constraint(equalTo: bottomAnchor),
            bgImageView.leadingAnchor.constraint(equalTo: leadingAnchor),
            bgImageView.trailingAnchor.constraint(equalTo: trailingAnchor),
            
            iconImageView.centerYAnchor.constraint(equalTo: centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 48),
            iconImageView.heightAnchor.constraint(equalToConstant: 48),
            
            iconImageView.trailingAnchor.constraint(equalTo: titleLabelView.leadingAnchor, constant: -16),
            titleLabelView.centerXAnchor.constraint(equalTo: centerXAnchor, constant: 24),
            titleLabelView.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }
    
    override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: 0.12) {
                self.transform = self.isHighlighted
                    ? CGAffineTransform(scaleX: 1.26, y: 1.26)
                    : .identity
            }
        }
    }
}


extension UIView {
    func bounce() {
        transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        UIView.animate(withDuration: 0.3,
                       delay: 0,
                       usingSpringWithDamping: 0.4,
                       initialSpringVelocity: 3,
                       options: []) {
            self.transform = .identity
        }
    }
}
