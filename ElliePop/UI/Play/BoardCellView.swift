import UIKit

final class BoardCellView: UIView {
    
    private let bgImageView = UIImageView()
    private let dottedLayer = CAShapeLayer()
    private var dottedAnimationAdded = false
    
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
        
        bgImageView.translatesAutoresizingMaskIntoConstraints = false
        bgImageView.contentMode = .scaleToFill
        addSubview(bgImageView)
        
        NSLayoutConstraint.activate([
            bgImageView.topAnchor.constraint(equalTo: topAnchor),
            bgImageView.bottomAnchor.constraint(equalTo: bottomAnchor),
            bgImageView.leadingAnchor.constraint(equalTo: leadingAnchor),
            bgImageView.trailingAnchor.constraint(equalTo: trailingAnchor)
        ])
        
        dottedLayer.fillColor = UIColor.clear.cgColor
        dottedLayer.strokeColor = UIColor.white.withAlphaComponent(0.95).cgColor
        
        
        dottedLayer.strokeColor = UIColor(red: 1.0, green: 0.87, blue: 0.35, alpha: 1.0).cgColor
        dottedLayer.lineWidth = 6.0
        dottedLayer.lineDashPattern = [4, 10]
        dottedLayer.lineCap = .round
        dottedLayer.opacity = 0.0
        layer.addSublayer(dottedLayer)
        
        setPossibleMove(false, false)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        let inset: CGFloat = 4
        let rect = bounds.insetBy(dx: inset, dy: inset)
        let path = UIBezierPath(roundedRect: rect, cornerRadius: 9)
        dottedLayer.frame = bounds
        dottedLayer.path = path.cgPath
    }
    
    func setPossibleMove(_ isPossible: Bool, _ empty: Bool) {
        bgImageView.image = UIImage(named: "cell")
        
        if isPossible {
            if empty {
                bgImageView.alpha = 0.7
            } else {
                if !dottedAnimationAdded {
                    addDottedAnimation()
                }
                self.dottedLayer.opacity = 1.0
                
                UIView.animate(
                    withDuration: 0.18,
                    delay: 0,
                    options: [.curveEaseOut, .beginFromCurrentState]
                ) {
                    self.bgImageView.transform = CGAffineTransform(scaleX: 0.85, y: 0.85)
                }
            }
        } else {
            stopDottedAnimation()
            bgImageView.alpha = 1
            UIView.animate(
                withDuration: 0.26,
                delay: 0,
                options: [.curveEaseOut, .beginFromCurrentState]
            ) {
                self.bgImageView.transform = .identity
                self.dottedLayer.opacity = 0.0
            }
        }
    }
    
    private func stopDottedAnimation() {
        dottedLayer.removeAllAnimations()
        dottedAnimationAdded = false
    }
    
    private func addDottedAnimation() {
        dottedAnimationAdded = true
        
        let dash = CABasicAnimation(keyPath: "lineDashPhase")
        dash.fromValue = 0
        dash.toValue = 28
        dash.duration = 0.7
        dash.repeatCount = .infinity
        dash.timingFunction = CAMediaTimingFunction(name: .linear)
        dottedLayer.add(dash, forKey: "dashPhase")
        
        let pulse = CABasicAnimation(keyPath: "opacity")
        pulse.fromValue = 0.65
        pulse.toValue = 1.0
        pulse.duration = 0.45
        pulse.autoreverses = true
        pulse.repeatCount = .infinity
        dottedLayer.add(pulse, forKey: "pulseOpacity")
    }
}
