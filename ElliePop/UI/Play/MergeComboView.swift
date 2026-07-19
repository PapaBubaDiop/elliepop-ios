import UIKit

final class MergeComboView: UIView {
    
    private let backgroundBlurView = UIVisualEffectView(effect: UIBlurEffect(style: .light))
    private let backgroundFillView = UIView()
    
    private let stackView = UIStackView()
    private let ellieImageView = UIImageView()
    private let countLabel = UILabel()
    
    private var imageSizeConstraint: NSLayoutConstraint!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    private func setupUI() {
        backgroundColor = .clear
        
        backgroundBlurView.translatesAutoresizingMaskIntoConstraints = false
        backgroundBlurView.alpha = 0.6
        backgroundBlurView.layer.cornerRadius = 16
        backgroundBlurView.layer.cornerCurve = .continuous
        backgroundBlurView.clipsToBounds = true
        addSubview(backgroundBlurView)
        
        backgroundFillView.translatesAutoresizingMaskIntoConstraints = false
        backgroundFillView.backgroundColor = UIColor.white.withAlphaComponent(0.32)
        backgroundFillView.layer.cornerRadius = 16
        backgroundFillView.layer.cornerCurve = .continuous
        addSubview(backgroundFillView)
        
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.spacing = 5
        addSubview(stackView)
        
        ellieImageView.translatesAutoresizingMaskIntoConstraints = false
        ellieImageView.contentMode = .scaleAspectFit
        imageSizeConstraint = ellieImageView.widthAnchor.constraint(equalToConstant: 25)
        NSLayoutConstraint.activate([
            imageSizeConstraint,
            ellieImageView.heightAnchor.constraint(equalTo: ellieImageView.widthAnchor)
        ])
        
        countLabel.translatesAutoresizingMaskIntoConstraints = false
        countLabel.font = AppFont.title(19)
        countLabel.textColor = .white
        countLabel.textAlignment = .center
        
        countLabel.layer.shadowColor = UIColor.black.cgColor
        countLabel.layer.shadowOpacity = 0.45
        countLabel.layer.shadowOffset = CGSize(width: 0, height: 1)
        countLabel.layer.shadowRadius = 2
        
        stackView.addArrangedSubview(ellieImageView)
        stackView.addArrangedSubview(countLabel)
        
        NSLayoutConstraint.activate([
            backgroundBlurView.topAnchor.constraint(equalTo: topAnchor),
            backgroundBlurView.bottomAnchor.constraint(equalTo: bottomAnchor),
            backgroundBlurView.leadingAnchor.constraint(equalTo: leadingAnchor),
            backgroundBlurView.trailingAnchor.constraint(equalTo: trailingAnchor),
            
            backgroundFillView.topAnchor.constraint(equalTo: topAnchor),
            backgroundFillView.bottomAnchor.constraint(equalTo: bottomAnchor),
            backgroundFillView.leadingAnchor.constraint(equalTo: leadingAnchor),
            backgroundFillView.trailingAnchor.constraint(equalTo: trailingAnchor),
            
            stackView.topAnchor.constraint(equalTo: topAnchor, constant: 6),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -6),
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 10),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -10)
        ])
        
        isHidden = true
    }
    
    func configure(color: EllieColor?, count: Int) {
        guard let color, count > 0 else {
            isHidden = true
            return
        }
        
        ellieImageView.image = UIImage(named: color.imageName)
        countLabel.text = "\(count)"
        isHidden = false
    }
    
    func setImageSize(_ size: CGFloat) {
        imageSizeConstraint.constant = size
        layoutIfNeeded()
    }
    
    func setCornerRadius(_ radius: CGFloat) {
        backgroundBlurView.layer.cornerRadius = radius
        backgroundFillView.layer.cornerRadius = radius
    }
    
    func setBackgroundTint(_ color: UIColor) {
        backgroundFillView.backgroundColor = color
    }
    
    func animateUpdate() {
        transform = CGAffineTransform(scaleX: 0.92, y: 0.92)
        
        UIView.animate(
            withDuration: 0.22,
            delay: 0,
            usingSpringWithDamping: 0.52,
            initialSpringVelocity: 4.0,
            options: [.curveEaseOut]
        ) {
            self.transform = .identity
        }
    }
}
