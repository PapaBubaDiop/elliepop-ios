//
//  RowView.swift
//  ElliePop
//
//  Created by Vadim Bashurov on 15.04.2026.
//

import UIKit

final class RowView: UIView {
    let overlay = UIView()
    private let elliesStackView = UIStackView()
    private let ellieSize: CGFloat = 22
    private let barSize: CGFloat = 30
 
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    
 

    func configureEllies(count: Int, isGolden: Bool = false) {
        let safeCount = max(0, min(count, 4))
        
        elliesStackView.arrangedSubviews.forEach {
            elliesStackView.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }
        
        guard safeCount > 0 else { return }
        
        for index in 1...safeCount {
            let imageView = UIImageView()
            imageView.translatesAutoresizingMaskIntoConstraints = false
            imageView.image = isGolden ? UIImage(named: "crown") : UIImage(named: "e_\(index)")
            imageView.contentMode = .scaleAspectFit
            
            NSLayoutConstraint.activate([
                imageView.widthAnchor.constraint(equalToConstant: ellieSize),
                imageView.heightAnchor.constraint(equalToConstant: ellieSize)
            ])
            
            elliesStackView.addArrangedSubview(imageView)
        }
    }
    
    
    
    // MARK: - Setup
    
    private func setupUI() {
        translatesAutoresizingMaskIntoConstraints = false
        backgroundColor = .clear
        
        overlay.backgroundColor = UIColor.white.withAlphaComponent(0.45)
        overlay.layer.cornerRadius = 12
        overlay.layer.cornerCurve = .continuous
   
        addSubview(overlay)
        overlay.translatesAutoresizingMaskIntoConstraints = false
        
    
        
   
        elliesStackView.translatesAutoresizingMaskIntoConstraints = false
        elliesStackView.axis = .horizontal
        elliesStackView.alignment = .center
        elliesStackView.distribution = .equalCentering
        elliesStackView.spacing = 2
        elliesStackView.isUserInteractionEnabled = false
        
        addSubview(elliesStackView)
        
        NSLayoutConstraint.activate([
            overlay.centerYAnchor.constraint(equalTo: centerYAnchor),
            overlay.heightAnchor.constraint(equalToConstant: barSize),
            overlay.leadingAnchor.constraint(equalTo: elliesStackView.leadingAnchor, constant: -7),
            overlay.trailingAnchor.constraint(equalTo: elliesStackView.trailingAnchor, constant: 7),
   
            elliesStackView.centerXAnchor.constraint(equalTo: centerXAnchor),
            elliesStackView.centerYAnchor.constraint(equalTo: centerYAnchor),
           elliesStackView.heightAnchor.constraint(equalToConstant: ellieSize)
        ])
    }
    
  }
