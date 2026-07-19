//
//  InfoRowView.swift
//  ElliePop
//
//  Created by Vadim Bashurov on 10.04.2026.
//
import UIKit

final class InfoRowView: UIView {
    
    let titleLabel = UILabel()
    let valueLabel = UILabel()
    let image = UIImageView()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    private func setupUI() {
        translatesAutoresizingMaskIntoConstraints = false
        
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = AppFont.title(17)
        titleLabel.textColor = UIColor.white.withAlphaComponent(0.9)
        
        valueLabel.translatesAutoresizingMaskIntoConstraints = false
        valueLabel.font = AppFont.title(20)
        valueLabel.textColor = .white
        valueLabel.textAlignment = .right
        
        image.translatesAutoresizingMaskIntoConstraints = false
        image.contentMode = .scaleAspectFit
         
        addSubview(titleLabel)
        addSubview(valueLabel)
        addSubview(image)
      
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
            
            valueLabel.trailingAnchor.constraint(equalTo: trailingAnchor),
            valueLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
            valueLabel.leadingAnchor.constraint(greaterThanOrEqualTo: titleLabel.trailingAnchor, constant: 10),
            image.widthAnchor.constraint(equalToConstant: 28),
            image.heightAnchor.constraint(equalToConstant: 28),
            image.trailingAnchor.constraint(equalTo: valueLabel.leadingAnchor, constant: -3),
            heightAnchor.constraint(equalToConstant: 28)
        ])
    }
    
    func imageName(_ name: String) {
        image.image = UIImage(named: name)
    }
    
}
