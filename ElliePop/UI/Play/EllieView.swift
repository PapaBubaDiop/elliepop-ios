//
//  EllieView.swift
//  ElliePop
//
//  Created by Vadim Bashurov on 17.04.2026.
//


import UIKit

final class EllieView: UIImageView {
    
    let piece: ElliePiece
    
    init(piece: ElliePiece) {
        self.piece = piece
        super.init(frame: .zero)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        translatesAutoresizingMaskIntoConstraints = true
        isUserInteractionEnabled = true
        contentMode = .scaleAspectFit
        image = UIImage(named: piece.color.imageName)
    }
}