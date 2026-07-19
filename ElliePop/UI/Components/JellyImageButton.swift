//
//  JellyImageButton.swift
//  ElliePop
//
//  Created by Vadim Bashurov on 24.03.2026.
//


import UIKit

final class JellyImageButton: UIControl {

    private let imageView = UIImageView()

    var onTap: (() -> Void)?

    override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: 0.08) {
                self.transform = self.isHighlighted
                    ? CGAffineTransform(scaleX: 0.94, y: 0.94)
                    : .identity
                self.alpha = self.isHighlighted ? 0.92 : 1.0
            }
        }
    }

    init(imageName: String) {
        super.init(frame: .zero)
        setup(imageName: imageName)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    private func setup(imageName: String) {
        backgroundColor = .clear

        imageView.image = UIImage(named: imageName)
        imageView.contentMode = .scaleAspectFit
        imageView.isUserInteractionEnabled = false

        addSubview(imageView)
        imageView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            imageView.leadingAnchor.constraint(equalTo: leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: trailingAnchor),
            imageView.topAnchor.constraint(equalTo: topAnchor),
            imageView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])

        addTarget(self, action: #selector(handleTap), for: .touchUpInside)
    }

    @objc private func handleTap() {
        onTap?()
    }
}