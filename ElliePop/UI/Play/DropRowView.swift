import UIKit

final class DropRowView: UIView {
    
    private let gradientLayer = CAGradientLayer()
    private let stackView = UIStackView()
    private var imageViews: [UIImageView] = []
    
    private let baseSize: CGFloat = 28
    private let itemCount = 5
    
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
        backgroundColor = .clear
        
        layer.cornerRadius = 24
        layer.cornerCurve = .continuous
        
        gradientLayer.colors = [
            UIColor(red: 0.95, green: 0.90, blue: 0.78, alpha: 1).cgColor,
            UIColor(red: 0.88, green: 0.80, blue: 0.65, alpha: 1).cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0.0)
        gradientLayer.endPoint = CGPoint(x: 0.5, y: 1.0)
        gradientLayer.cornerRadius = layer.cornerRadius
        layer.insertSublayer(gradientLayer, at: 0)
        
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.distribution = .fill
        stackView.spacing = 3
        
        addSubview(stackView)
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: topAnchor, constant: 2),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -2),
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12)
        ])
        
        for index in 0..<itemCount {
            let imageView = UIImageView()
            imageView.translatesAutoresizingMaskIntoConstraints = false
            imageView.contentMode = .scaleAspectFit
            
            let size = sizeForItem(at: index)
            NSLayoutConstraint.activate([
                imageView.widthAnchor.constraint(equalToConstant: size),
                imageView.heightAnchor.constraint(equalToConstant: size)
            ])
            
            imageViews.append(imageView)
            stackView.addArrangedSubview(imageView)
        }
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bounds
    }
    
    private func sizeForItem(at index: Int) -> CGFloat {
        index == 0 ? baseSize + 10.0 : baseSize + 4
    }
    
    func configure(with pieces: [ElliePiece]) {
        for (index, imageView) in imageViews.enumerated() {
            if index < pieces.count {
                imageView.image = UIImage(named: pieces[index].color.imageName)
                imageView.isHidden = false
                imageView.alpha = 1.0
                imageView.transform = .identity
            } else {
                imageView.image = nil
                imageView.isHidden = true
            }
        }
    }
    
    func frameForItem(at index: Int, in targetView: UIView) -> CGRect? {
        guard index >= 0, index < imageViews.count else { return nil }
        return imageViews[index].convert(imageViews[index].bounds, to: targetView)
    }
    
    func imageForItem(at index: Int) -> UIImage? {
        guard index >= 0, index < imageViews.count else { return nil }
        return imageViews[index].image
    }
    
    func hideAllItems() {
        imageViews.forEach { $0.isHidden = true }
    }
    
    func showAllItems() {
        imageViews.forEach { imageView in
            imageView.isHidden = (imageView.image == nil)
        }
    }
    
    func startPeekAnimation() {
        guard let first = imageViews.first else { return }
        first.layer.removeAnimation(forKey: "peek")
        
        let animation = CABasicAnimation(keyPath: "transform.translation.y")
        animation.fromValue = 0
        animation.toValue = -4
        animation.duration = 0.55
        animation.autoreverses = true
        animation.repeatCount = .infinity
        animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        first.layer.add(animation, forKey: "peek")
    }
    
    func stopPeekAnimation() {
        imageViews.first?.layer.removeAnimation(forKey: "peek")
    }
}


