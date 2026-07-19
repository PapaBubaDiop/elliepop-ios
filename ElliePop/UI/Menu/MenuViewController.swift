import UIKit

final class MenuViewController: UIViewController {

    private let viewModel = MenuViewModel()
    var coordinator: GameCoordinator?
    
    private let backgroundImageView = UIImageView()
 
    private let logoImageView = UIImageView()
    
    private let contentImage = RedPanelView()
    private let contentPanel = MenuBackgroundView()
    private let buttonsStack = UIStackView()

      
    private let newGameButton = IconTextButton()
    private let tutorialButton = IconTextButton()
    private let bestScoresButton = IconTextButton()
    private let continueButton = LevelStartButton()
  
    private let bestScoreView = BestScoreView()
    
    private let settingsButton = JellyImageButton(imageName: "b_settings")

    private var didRunIntroAnimation = false

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupActions()
        applyState()
        prepareInitialAnimationState()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        applyState()
        UserManager.shared.refreshFromServer { [weak self] success in
            self?.updateBestScoreView()
        }
  
    }
    
    private func updateBestScoreView() {
        let currentScore = UserManager.shared.localBestScore
        let serverBest = UserManager.shared.globalBestScore
        
        bestScoreView.configure(current: currentScore, best: serverBest)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        contentImage.setColor(3)
        if !didRunIntroAnimation {
            didRunIntroAnimation = true
            runIntroAnimation()
        }
    }
    
  
    private func setupUI() {
        view.backgroundColor = .clear
        setupBackground()
        setupHeader()
        setupContentPanel()
        setupButtons()
        setupConstraints()
    }

    private func setupBackground() {
        backgroundImageView.translatesAutoresizingMaskIntoConstraints = false
        backgroundImageView.contentMode = .scaleAspectFill
        backgroundImageView.clipsToBounds = true
        backgroundImageView.image = UIImage(named: "bg_0")
        
        contentImage.translatesAutoresizingMaskIntoConstraints = false
     
        contentImage.alpha = 0.9
        
        view.addSubview(backgroundImageView)
        
        NSLayoutConstraint.activate([
            backgroundImageView.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundImageView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            backgroundImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
          ])
    }

    private func setupHeader() {
        
        bestScoreView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(bestScoreView)

        NSLayoutConstraint.activate([
            bestScoreView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            bestScoreView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 0)
        ])
        
        logoImageView.image = UIImage(named: "logo")
        logoImageView.contentMode = .scaleAspectFit

        view.addSubview(logoImageView)
        view.addSubview(settingsButton)

        logoImageView.translatesAutoresizingMaskIntoConstraints = false
        settingsButton.translatesAutoresizingMaskIntoConstraints = false
    }

    private func setupContentPanel() {
       contentPanel.isUserInteractionEnabled = true

        view.addSubview(contentImage)
        view.addSubview(contentPanel)
   
        contentPanel.translatesAutoresizingMaskIntoConstraints = false
    
        buttonsStack.axis = .vertical
        buttonsStack.spacing = 4
        buttonsStack.alignment = .fill
        buttonsStack.distribution = .fill

        contentPanel.addSubview(buttonsStack)
        buttonsStack.translatesAutoresizingMaskIntoConstraints = false
    }

    private func setupButtons() {
        newGameButton.backgroundImage = UIImage(named: "a_9")
        newGameButton.icon = UIImage(named: "a_17.png")
        newGameButton.text = "NEW GAME"

        tutorialButton.backgroundImage = UIImage(named: "a_9")
        tutorialButton.icon = UIImage(named: "b_3.png")
        tutorialButton.text = "HELP"
    
        bestScoresButton.backgroundImage = UIImage(named: "a_9")
        bestScoresButton.icon = UIImage(named: "b_4.png")
        bestScoresButton.text = "TOP 100"
         
        continueButton.backgroundImage = UIImage(named: "a_10")
        continueButton.title = "SAVED GAME"
     
        rebuildButtons(showContinue: ContinueGameStorage.shared.hasSavedGame)
 }

    private func rebuildButtons(showContinue: Bool) {
        buttonsStack.arrangedSubviews.forEach {
            buttonsStack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }

        buttonsStack.addArrangedSubview(newGameButton)
        buttonsStack.addArrangedSubview(tutorialButton)
        buttonsStack.addArrangedSubview(bestScoresButton)

        if showContinue {
            buttonsStack.addArrangedSubview(continueButton)
        }

        [newGameButton, tutorialButton, bestScoresButton, continueButton].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            $0.widthAnchor.constraint(equalToConstant: 160).isActive = true
            $0.heightAnchor.constraint(equalToConstant: 90).isActive = true
  }

        settingsButton.heightAnchor.constraint(equalToConstant: 56).isActive = true
        settingsButton.widthAnchor.constraint(equalToConstant: 56).isActive = true
    }

    private func setupActions() {
        newGameButton.addTarget(self, action: #selector(newGameTapped), for: .touchUpInside)
        tutorialButton.addTarget(self, action: #selector(tutorialTapped), for: .touchUpInside)
        bestScoresButton.addTarget(self, action: #selector(bestTapped), for: .touchUpInside)
        continueButton.addTarget(self, action: #selector(continueTapped), for: .touchUpInside)
  
        settingsButton.onTap = { [weak self] in
            self?.openSettingsPopup()
        }
    }

    private func setupConstraints() {
        NSLayoutConstraint.activate([
            settingsButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            settingsButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -14),

            logoImageView.topAnchor.constraint(equalTo: bestScoreView.bottomAnchor, constant: 10),
            logoImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            logoImageView.widthAnchor.constraint(lessThanOrEqualTo: view.widthAnchor, multiplier: 0.70),
            logoImageView.heightAnchor.constraint(equalToConstant: 80),

            contentPanel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 25),
            contentPanel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -25),
            contentPanel.topAnchor.constraint(equalTo: logoImageView.bottomAnchor, constant: 30),
            contentPanel.bottomAnchor.constraint(lessThanOrEqualTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -50),
            
            contentImage.leadingAnchor.constraint(equalTo: contentPanel.leadingAnchor),
            contentImage.trailingAnchor.constraint(equalTo: contentPanel.trailingAnchor),
            contentImage.topAnchor.constraint(equalTo: contentPanel.topAnchor),
            contentImage.bottomAnchor.constraint(lessThanOrEqualTo: contentPanel.bottomAnchor),
     

            buttonsStack.leadingAnchor.constraint(equalTo: contentPanel.leadingAnchor, constant: 75),
            buttonsStack.trailingAnchor.constraint(equalTo: contentPanel.trailingAnchor, constant: -75),
            buttonsStack.topAnchor.constraint(equalTo: contentPanel.topAnchor, constant: 58),
            buttonsStack.bottomAnchor.constraint(equalTo: contentPanel.bottomAnchor, constant: -44)
        ])
    }

    private func applyState() {
  
        let currentCount = buttonsStack.arrangedSubviews.count
        let neededCount = ContinueGameStorage.shared.hasSavedGame ? 4 : 3

        if currentCount != neededCount {
            rebuildButtons(showContinue: ContinueGameStorage.shared.hasSavedGame)
       
            if didRunIntroAnimation {
                buttonsStack.arrangedSubviews.forEach {
                    $0.alpha = 1.0
                    $0.transform = .identity
                }
            }
        }
    }

    private func prepareInitialAnimationState() {
        logoImageView.alpha = 0.0
        logoImageView.transform = CGAffineTransform(translationX: 0, y: -24).scaledBy(x: 0.92, y: 0.92)

        settingsButton.alpha = 0.0
        settingsButton.transform = CGAffineTransform(scaleX: 0.7, y: 0.7)

        contentPanel.alpha = 0.0
        contentPanel.transform = CGAffineTransform(scaleX: 0.96, y: 0.96)

        buttonsStack.arrangedSubviews.forEach { button in
            button.alpha = 0.0
            button.transform = CGAffineTransform(translationX: 0, y: 26).scaledBy(x: 0.94, y: 0.94)
        }
    }

    private func runIntroAnimation() {
        UIView.animate(
            withDuration: 0.55,
            delay: 0.05,
            usingSpringWithDamping: 0.82,
            initialSpringVelocity: 0.40,
            options: [.curveEaseOut]
        ) {
            SoundManager.shared.play(.bonus)
      
            self.logoImageView.alpha = 1.0
            self.logoImageView.transform = .identity
        }

        UIView.animate(
            withDuration: 0.35,
            delay: 0.14,
            usingSpringWithDamping: 0.80,
            initialSpringVelocity: 0.4,
            options: [.curveEaseOut]
        ) {
       
            self.settingsButton.alpha = 1.0
            self.settingsButton.transform = .identity
        }

        UIView.animate(
            withDuration: 0.40,
            delay: 0.22,
            options: [.curveEaseOut]
        ) {
            self.contentPanel.alpha = 1
            self.contentPanel.transform = .identity
        }

        let buttons = buttonsStack.arrangedSubviews
        for (index, button) in buttons.enumerated() {
            UIView.animate(
                withDuration: 0.52,
                delay: 0.30 + Double(index) * 0.08,
                usingSpringWithDamping: 0.78,
                initialSpringVelocity: 0.25,
                options: [.curveEaseOut]
            ) {
          
                button.alpha = 1.0
                button.transform = .identity
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.95) {
            self.addLogoIdleAnimation()
        }
    }

    private func addLogoIdleAnimation() {
        if logoImageView.layer.animation(forKey: "idleSwing") != nil { return }

        let anim = CABasicAnimation(keyPath: "transform.rotation.z")
        anim.fromValue = -0.03
        anim.toValue = 0.03
        anim.duration = 1.8
        anim.autoreverses = true
        anim.repeatCount = .infinity
        anim.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        logoImageView.layer.add(anim, forKey: "idleSwing")
    }

      
    @objc private func newGameTapped() {
        newGameButton.bounce()
        SoundManager.shared.play(.click)
         ContinueGameStorage.shared.clear()
        coordinator?.startGame()
     
    }

    
    @objc private func tutorialTapped() {
        SoundManager.shared.play(.click)
         coordinator?.showTutorial()
    }

 
        @objc private func bestTapped() {
            SoundManager.shared.play(.click)
            coordinator?.showBest()
        }
  
   
    @objc private func continueTapped() {
        continueButton.bounce()
        SoundManager.shared.play(.click)
        coordinator?.continueGame()
     
    }

    private func openSettingsPopup() {
        SoundManager.shared.play(.click)
  
        let vc = SettingsPopupViewController()
        vc.modalPresentationStyle = .pageSheet

        if let sheet = vc.sheetPresentationController {
                let smallDetent = UISheetPresentationController.Detent.custom(identifier: .init("small")) { _ in
                    return 360
                }
                sheet.detents = [smallDetent, .medium()]
            
            sheet.prefersGrabberVisible = true
            sheet.preferredCornerRadius = 28
            sheet.prefersScrollingExpandsWhenScrolledToEdge = false
            sheet.largestUndimmedDetentIdentifier = nil
        }

        present(vc, animated: true)   }
}
