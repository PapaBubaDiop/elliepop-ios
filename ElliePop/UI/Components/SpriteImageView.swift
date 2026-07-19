//
//  SpriteImageView.swift
//  ElliePop
//
//  Created by Vadim Bashurov on 16.04.2026.
//

import UIKit

final class SpriteImageView: UIImageView {

    func play(prefix: String, frameCount: Int, duration: TimeInterval, repeatCount: Int = 0) {
        let frames = (1...frameCount).compactMap { UIImage(named: "\(prefix)_\($0)") }
        animationImages = frames
        animationDuration = duration
        animationRepeatCount = repeatCount
        startAnimating()
    }

    func stop() {
        stopAnimating()
        animationImages = nil
    }
}
