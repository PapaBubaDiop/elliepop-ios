//
//  ImageLabelView.swift
//  ElliePop
//
//  Created by Vadim Bashurov on 16.04.2026.
//


import UIKit

final class ImageLabelView: UIView {
    
    private let imageView = UIImageView()
    public let label = UILabel()
    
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
        // Image
        imageView.contentMode = .scaleToFill
        imageView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(imageView)
        
        // Label
        label.font = AppFont.title(22)
        label.textColor = .white
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        
        // text shadow (очень красиво)
        label.layer.shadowColor = UIColor.black.cgColor
        label.layer.shadowOpacity = 0.6
        label.layer.shadowOffset = CGSize(width: 0, height: 2)
        label.layer.shadowRadius = 2
        
        addSubview(label)
        
        // Constraints
        
        NSLayoutConstraint.activate([
            // Image centered
            imageView.centerXAnchor.constraint(equalTo: centerXAnchor),
            imageView.centerYAnchor.constraint(equalTo: centerYAnchor),
            
            // Image size (можешь менять)
            imageView.widthAnchor.constraint(equalTo: widthAnchor),
            imageView.heightAnchor.constraint(equalTo: heightAnchor),
            
            // Label centered OVER image
            label.centerXAnchor.constraint(equalTo: imageView.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: imageView.centerYAnchor)
        ])
    }
    
    // MARK: - Public
    
    func configure(image: UIImage?, text: String = "") {
        imageView.image = image
        label.text = text
    }
    
    func setFont(_ font: UIFont) {
        label.font = font
    }
    
    func setTextColor(_ color: UIColor) {
        label.textColor = color
    }
    
    func setImageSize(_ size: CGFloat) {
        imageView.constraints.forEach {
            if $0.firstAttribute == .width || $0.firstAttribute == .height {
                $0.constant = size
            }
        }
    }
    
    func animateAppear() {
        
        self.alpha = 0
        self.transform = CGAffineTransform(scaleX: 0.25, y: 0.25)
        
        UIView.animate(
            withDuration: 0.38,
            delay: 0.15,
            usingSpringWithDamping: 0.82,
            initialSpringVelocity: 0.6,
            options: [.curveEaseOut]
        ) {
            self.alpha = 1
            self.transform = .identity
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                SoundManager.shared.play(.out)
        }
    }
}
