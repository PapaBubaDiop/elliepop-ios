//
//  JellyMenuButton.swift
//  ElliePop
//
//  Created by Vadim Bashurov on 23.03.2026.
//

import UIKit

final class JellyMenuButton: UIControl {

    private let panelView = JellyPanelView()
    private let titleLabel = UILabel()

    var onTap: (() -> Void)?

    override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: 0.10) {
                self.transform = self.isHighlighted
                    ? CGAffineTransform(scaleX: 0.97, y: 0.97)
                    : .identity
                self.alpha = self.isHighlighted ? 0.96 : 1.0
            }
        }
    }

    init(title: String) {
        super.init(frame: .zero)
        setup()
        setTitle(title)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        backgroundColor = .clear

        addSubview(panelView)
        panelView.translatesAutoresizingMaskIntoConstraints = false
        panelView.cornerRadius = 22

        addSubview(titleLabel)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        titleLabel.font = AppFont.button(24)
        titleLabel.textColor = JellyTheme.textMain
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 1
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.75
        
        titleLabel.layer.shadowColor = UIColor.black.cgColor
        titleLabel.layer.shadowOpacity = 0.22
        titleLabel.layer.shadowRadius = 1
        titleLabel.layer.shadowOffset = CGSize(width: 0, height: 1)

        NSLayoutConstraint.activate([
            panelView.leadingAnchor.constraint(equalTo: leadingAnchor),
            panelView.trailingAnchor.constraint(equalTo: trailingAnchor),
            panelView.topAnchor.constraint(equalTo: topAnchor),
            panelView.bottomAnchor.constraint(equalTo: bottomAnchor),

            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            titleLabel.topAnchor.constraint(equalTo: topAnchor, constant: 16),
            titleLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -16),

            heightAnchor.constraint(equalToConstant: 68)
        ])

        addTarget(self, action: #selector(handleTap), for: .touchUpInside)
    }

    func setTitle(_ text: String) {
        titleLabel.text = text
    }

    @objc private func handleTap() {
        onTap?()
    }
}

