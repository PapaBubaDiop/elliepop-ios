//
//  TutorialViewController.swift
//  ElliePop
//
//  Created by Vadim Bashurov on 15.04.2026.
//


import UIKit

final class TutorialViewController: UIViewController {
    
    // MARK: - Public
    
    var onExit: (() -> Void)?
    
    // MARK: - UI
    
    private let backgroundImageView = UIImageView()
    private let overlayView = UIView()
    
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    
    private let boardAreaView = UIView()
    
    private let leftEllieView = UIImageView()
    private let rightEllieView = UIImageView()
    private let handView = UIImageView()
    
    private let exitButton = UIButton(type: .custom)
    
    // MARK: - State
    
    private var isAnimatingTutorial = false
    private var shouldContinueLoop = true
    
    private let ellieImageName = "e_6"
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        startTutorialLoopIfNeeded()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        shouldContinueLoop = false
        stopAllAnimations()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = .black
        
        backgroundImageView.translatesAutoresizingMaskIntoConstraints = false
        backgroundImageView.contentMode = .scaleAspectFill
        backgroundImageView.image = UIImage(named: "bg_1")
        
        overlayView.translatesAutoresizingMaskIntoConstraints = false
        overlayView.backgroundColor = UIColor.black.withAlphaComponent(0.18)
        
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "Tutorial"
        titleLabel.font = AppFont.title(30)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
        
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.text = "Drag one ellie onto another ellie of the same color"
        subtitleLabel.font = AppFont.title(18)
        subtitleLabel.textColor = .white
        subtitleLabel.textAlignment = .center
        subtitleLabel.numberOfLines = 2
        
        boardAreaView.translatesAutoresizingMaskIntoConstraints = false
        boardAreaView.backgroundColor = .clear
        
        leftEllieView.translatesAutoresizingMaskIntoConstraints = false
        leftEllieView.contentMode = .scaleAspectFit
        leftEllieView.image = UIImage(named: ellieImageName)
        
        rightEllieView.translatesAutoresizingMaskIntoConstraints = false
        rightEllieView.contentMode = .scaleAspectFit
        rightEllieView.image = UIImage(named: ellieImageName)
        
        handView.translatesAutoresizingMaskIntoConstraints = false
        handView.contentMode = .scaleAspectFit
        handView.image = UIImage(named: "hand")
        handView.alpha = 0.0
     
        exitButton.translatesAutoresizingMaskIntoConstraints = false
        exitButton.setImage(UIImage(named: "a_digital_illustration_of_a_glossy_circular_exit"), for: .normal)
        exitButton.imageView?.contentMode = .scaleAspectFit
        exitButton.addTarget(self, action: #selector(exitTapped), for: .touchUpInside)
        
        view.addSubview(backgroundImageView)
        view.addSubview(overlayView)
        view.addSubview(titleLabel)
        view.addSubview(subtitleLabel)
        view.addSubview(boardAreaView)
        view.addSubview(exitButton)
        
        boardAreaView.addSubview(rightEllieView)
      boardAreaView.addSubview(leftEllieView)
        boardAreaView.addSubview(handView)
        
        NSLayoutConstraint.activate([
            backgroundImageView.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundImageView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            backgroundImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            overlayView.topAnchor.constraint(equalTo: view.topAnchor),
            overlayView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            overlayView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            overlayView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            exitButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            exitButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            exitButton.widthAnchor.constraint(equalToConstant: 44),
            exitButton.heightAnchor.constraint(equalToConstant: 44),
            
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 12),
            subtitleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            subtitleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            
            boardAreaView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            boardAreaView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: 20),
            boardAreaView.widthAnchor.constraint(equalToConstant: 320),
            boardAreaView.heightAnchor.constraint(equalToConstant: 360),
            
            leftEllieView.widthAnchor.constraint(equalToConstant: 88),
            leftEllieView.heightAnchor.constraint(equalToConstant: 88),
            leftEllieView.centerYAnchor.constraint(equalTo: boardAreaView.centerYAnchor, constant: -10),
            leftEllieView.leadingAnchor.constraint(equalTo: boardAreaView.leadingAnchor, constant: 42),
            
            rightEllieView.widthAnchor.constraint(equalToConstant: 88),
            rightEllieView.heightAnchor.constraint(equalToConstant: 88),
            rightEllieView.centerYAnchor.constraint(equalTo: boardAreaView.centerYAnchor, constant: -10),
            rightEllieView.trailingAnchor.constraint(equalTo: boardAreaView.trailingAnchor, constant: -42),
            
            handView.widthAnchor.constraint(equalToConstant: 128),
            handView.heightAnchor.constraint(equalToConstant: 128)
        ])
    }
    
    // MARK: - Actions
    
    @objc private func exitTapped() {
        UIView.animate(withDuration: 0.08, animations: {
            self.exitButton.transform = CGAffineTransform(scaleX: 0.85, y: 0.85)
        }) { _ in
            UIView.animate(withDuration: 0.12) {
                self.exitButton.transform = .identity
            }
        }
        SoundManager.shared.play(.click)

        onExit?()
    }
    
    // MARK: - Tutorial Loop
    
    private func startTutorialLoopIfNeeded() {
        guard !isAnimatingTutorial else { return }
        shouldContinueLoop = true
        runTutorialCycle()
    }
    
    private func runTutorialCycle() {
        guard shouldContinueLoop else { return }
        isAnimatingTutorial = true
        
        resetTutorialViews()
        view.layoutIfNeeded()
        
        let leftFrame = leftEllieView.convert(leftEllieView.bounds, to: boardAreaView)
        let rightFrame = rightEllieView.convert(rightEllieView.bounds, to: boardAreaView)
        
        handView.center = CGPoint(
            x: boardAreaView.bounds.midX,
            y: boardAreaView.bounds.maxY + 60
        )
        handView.alpha = 0.0
        handView.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        
        // 1. hand rises from bottom center
        UIView.animate(
            withDuration: 0.45,
            delay: 0.10,
            options: [.curveEaseOut]
        ) {
      
            self.handView.alpha = 1.0
            self.handView.center = CGPoint(
                x: self.boardAreaView.bounds.midX,
                y: self.boardAreaView.bounds.maxY - 45
            )
        } completion: { _ in
            
            // 2. hand moves to left ellie
            UIView.animate(
                withDuration: 0.45,
                delay: 0.08,
                options: [.curveEaseInOut]
            ) {
                self.handView.center = CGPoint(
                    x: leftFrame.midX + 22,
                    y: leftFrame.maxY - 22
                )
            } completion: { _ in
                SoundManager.shared.play(.click)
      
                // 3. hand grabs left ellie
                UIView.animate(withDuration: 0.15) {
                    self.leftEllieView.transform = CGAffineTransform(scaleX: 1.10, y: 1.10)
                    self.handView.transform = CGAffineTransform(scaleX: 1.04, y: 1.04)
                } completion: { _ in
                    
                    SoundManager.shared.play(.shift)
               // 4. drag to right ellie
                    UIView.animate(
                        withDuration: 0.70,
                        delay: 0.08,
                        options: [.curveEaseInOut]
                    ) {
                        self.handView.center = CGPoint(
                            x: rightFrame.midX + 22,
                            y: rightFrame.maxY - 22
                        )
                        self.leftEllieView.center = CGPoint(
                            x: rightFrame.midX,
                            y: rightFrame.midY
                        )
                    } completion: { _ in
                        SoundManager.shared.play(.out)
              
                        self.playMergeEffect(at: CGPoint(x: rightFrame.midX, y: rightFrame.midY))
                    }
                }
            }
        }
    }
    
    private func playMergeEffect(at point: CGPoint) {
        UIView.animate(withDuration: 0.32, animations: {
            self.leftEllieView.alpha = 0.0
            self.rightEllieView.transform = CGAffineTransform(scaleX: 1.22, y: 1.22)
            self.handView.alpha = 0.0
        }) { _ in
            
            self.spawnTutorialFragments(at: point)
            self.boardAreaView.bringSubviewToFront(self.rightEllieView)
            self.boardAreaView.bringSubviewToFront(self.leftEllieView)
            self.boardAreaView.bringSubviewToFront(self.handView)
    UIView.animate(withDuration: 0.68, animations: {
                self.leftEllieView.alpha = 0.0
                self.rightEllieView.alpha = 0.0
                self.leftEllieView.transform = CGAffineTransform(scaleX: 0.55, y: 0.55)
                self.rightEllieView.transform = CGAffineTransform(scaleX: 0.55, y: 0.55)
            }) { _ in
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    self.isAnimatingTutorial = false
                    self.runTutorialCycle()
                }
            }
        }
    }
    
    private func resetTutorialViews() {
        leftEllieView.image = UIImage(named: ellieImageName)
        rightEllieView.image = UIImage(named: ellieImageName)
        
        leftEllieView.alpha = 1.0
        rightEllieView.alpha = 1.0
        handView.alpha = 0.0
        
        leftEllieView.transform = .identity
        rightEllieView.transform = .identity
        handView.transform = .identity
        
        leftEllieView.layer.removeAllAnimations()
        rightEllieView.layer.removeAllAnimations()
        handView.layer.removeAllAnimations()
    }
    
    private func stopAllAnimations() {
        view.layer.removeAllAnimations()
        boardAreaView.layer.removeAllAnimations()
        leftEllieView.layer.removeAllAnimations()
        rightEllieView.layer.removeAllAnimations()
        handView.layer.removeAllAnimations()
    }
    
    // MARK: - Merge Effect
    
    private func spawnTutorialFragments(at point: CGPoint) {
        for _ in 0..<15 {
            let size = CGFloat.random(in: 20...30)
            let x = CGFloat.random(in: -30...30)
            let y = CGFloat.random(in: -28...28)
         
            let fragment = UIImageView(image: UIImage(named: "star4"))
            fragment.frame = CGRect(x: 0, y: 0, width: size, height: size)
            fragment.center = CGPointMake(point.x + x, point.y + y)
            fragment.alpha = 1.0
            fragment.contentMode = .scaleAspectFit
            
            boardAreaView.addSubview(fragment)
            
            let dx = CGFloat.random(in: -255...155)
            let dy = CGFloat.random(in: -245...245)
            let rotation = CGFloat.random(in: -2.0...2.0)
            
            UIView.animateKeyframes(withDuration: 0.95, delay: 0, options: [.calculationModeCubic]) {
                UIView.addKeyframe(withRelativeStartTime: 0.0, relativeDuration: 0.35) {
                    fragment.transform = CGAffineTransform(scaleX: 1.1, y: 1.1)
                }
                UIView.addKeyframe(withRelativeStartTime: 0.25, relativeDuration: 0.95) {
                    fragment.center = CGPoint(x: point.x + dx, y: point.y + dy)
                    fragment.alpha = 0.1
                    fragment.transform = CGAffineTransform(rotationAngle: rotation).scaledBy(x: 0.75, y: 0.75)
                }
            } completion: { _ in
                fragment.removeFromSuperview()
            }
        }
    }
}
