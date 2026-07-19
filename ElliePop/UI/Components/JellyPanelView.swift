//
//  JellyPanelView.swift
//  ElliePop
//
//  Created by Vadim Bashurov on 23.03.2026.
//


import UIKit

final class JellyPanelView: UIView {

    var cornerRadius: CGFloat = 24 {
        didSet { setNeedsLayout() }
    }

    private let baseGradient = CAGradientLayer()
    private let glossGradient = CAGradientLayer()
    private let bottomShade = CAGradientLayer()
    private let borderLayer = CAShapeLayer()
    private let innerLightLayer = CAShapeLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupLayers()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupLayers()
    }

    private func setupLayers() {
        backgroundColor = .clear
        layer.masksToBounds = false

        baseGradient.colors = [
            JellyTheme.brownLight.cgColor,
            JellyTheme.brownMid.cgColor,
            JellyTheme.brownDark.cgColor
        ]
        baseGradient.locations = [0.0, 0.45, 1.0]
        baseGradient.startPoint = CGPoint(x: 0.2, y: 0.0)
        baseGradient.endPoint = CGPoint(x: 0.8, y: 1.0)
        layer.addSublayer(baseGradient)

        glossGradient.colors = [
            JellyTheme.goldBright.withAlphaComponent(0.60).cgColor,
            JellyTheme.goldSoft.withAlphaComponent(0.18).cgColor,
            UIColor.clear.cgColor
        ]
        glossGradient.locations = [0.0, 0.35, 1.0]
        glossGradient.startPoint = CGPoint(x: 0.5, y: 0.0)
        glossGradient.endPoint = CGPoint(x: 0.5, y: 1.0)
        layer.addSublayer(glossGradient)

        bottomShade.colors = [
            UIColor.clear.cgColor,
            JellyTheme.goldDark.withAlphaComponent(0.10).cgColor,
            UIColor.black.withAlphaComponent(0.15).cgColor
        ]
        bottomShade.locations = [0.0, 0.7, 1.0]
        bottomShade.startPoint = CGPoint(x: 0.5, y: 0.0)
        bottomShade.endPoint = CGPoint(x: 0.5, y: 1.0)
        layer.addSublayer(bottomShade)

        borderLayer.fillColor = UIColor.clear.cgColor
        borderLayer.strokeColor = JellyTheme.goldSoft.withAlphaComponent(0.95).cgColor
        borderLayer.lineWidth = 1.6
        layer.addSublayer(borderLayer)

        innerLightLayer.fillColor = UIColor.clear.cgColor
        innerLightLayer.strokeColor = UIColor.white.withAlphaComponent(0.45).cgColor
        innerLightLayer.lineWidth = 1.0
        layer.addSublayer(innerLightLayer)
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        let r = bounds
        let cr = cornerRadius

        baseGradient.frame = r
        baseGradient.cornerRadius = cr

        glossGradient.frame = r
        glossGradient.cornerRadius = cr

        bottomShade.frame = r
        bottomShade.cornerRadius = cr

        borderLayer.frame = r
        borderLayer.path = UIBezierPath(
            roundedRect: r.insetBy(dx: 0.8, dy: 0.8),
            cornerRadius: cr
        ).cgPath

        innerLightLayer.frame = r
        innerLightLayer.path = UIBezierPath(
            roundedRect: r.insetBy(dx: 2.0, dy: 2.0),
            cornerRadius: max(0, cr - 2)
        ).cgPath

        layer.cornerRadius = cr
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.22
        layer.shadowRadius = 10
        layer.shadowOffset = CGSize(width: 0, height: 6)
        layer.shadowPath = UIBezierPath(roundedRect: bounds, cornerRadius: cr).cgPath
    }
}