import UIKit

final class IconLabelBarView: UIView {
    
    private let stackView = UIStackView()
    private let iconImageView = UIImageView()
    public let textLabel = UILabel()
    
    private var iconWidthConstraint: NSLayoutConstraint!
    private var iconHeightConstraint: NSLayoutConstraint!
    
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
        backgroundColor = UIColor(red: 0.35, green: 0.12, blue: 0.10, alpha: 1)
        
        layer.cornerRadius = 18
         layer.borderWidth = 5
        layer.borderColor = UIColor(red: 0.75, green: 0.32, blue: 0.17, alpha: 1).cgColor
        
        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.spacing = 4
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        addSubview(stackView)
        
        NSLayoutConstraint.activate([
            stackView.centerXAnchor.constraint(equalTo: centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
        
        // 🔥 Icon
        iconImageView.contentMode = .scaleAspectFit
        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        
        iconWidthConstraint = iconImageView.widthAnchor.constraint(equalToConstant: 22)
        iconHeightConstraint = iconImageView.heightAnchor.constraint(equalToConstant: 22)
        
        NSLayoutConstraint.activate([
            iconWidthConstraint,
            iconHeightConstraint
        ])
        
        // 🔥 Label
        textLabel.font = AppFont.title(25)
        textLabel.textColor = .white
        
        // лёгкая тень текста
        textLabel.layer.shadowColor = UIColor.black.cgColor
        textLabel.layer.shadowOpacity = 0.5
        textLabel.layer.shadowOffset = CGSize(width: 0, height: 1)
        textLabel.layer.shadowRadius = 2
        
        stackView.addArrangedSubview(iconImageView)
        stackView.addArrangedSubview(textLabel)
    }
    
    // MARK: - Public
    
    func configure(icon: UIImage?, text: String) {
        iconImageView.image = icon
        iconImageView.isHidden = (icon == nil)
        textLabel.text = text
    }
    
    func setText(_ text: String) {
        textLabel.text = text
    }
    
    func setFont(_ font: UIFont) {
        textLabel.font = font
    }
 
    func setBackgroundColor(_ color: UIColor) {
        backgroundColor = color
    }
    
    func setBorderColor(_ color: UIColor) {
        layer.borderColor = color.cgColor
    }
    
    func setCornerRadius(_ radius: CGFloat) {
        layer.cornerRadius = radius
    }
    
    func setIconSize(_ size: CGFloat) {
        iconWidthConstraint.constant = size
        iconHeightConstraint.constant = size
    }
}
