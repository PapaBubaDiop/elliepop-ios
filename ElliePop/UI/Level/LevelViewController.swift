import UIKit

final class LevelViewController: UIViewController {
    
    private let model: LevelModel
 
    var onStart: ((LevelInfo, GameSession) -> Void)?
    
    // MARK: - Background
    
    private let backgroundImageView = UIImageView()
    private let overlayView = UIView()
    
    // MARK: - Top HUD
    
  //  private let scoreLabel = UILabel()
    let scoreBar = IconLabelBarView()
    private let bonusesBar = IconLabelBarView()
    private let livesBar = IconLabelBarView()
    
    private let rowEllies = RowView()
    
    // MARK: - Center Panel
    
    private let centerPanelImageView = RedPanelView()
    private let contentPanel = MenuBackgroundView()
  
    private let modeIconView = SpriteImageView()
    
    
    private let levelNumberLabel = UILabel()
    private let levelSubtitleLabel = UILabel()
    private let movesRow = InfoRowView()
    private let colorsRow = InfoRowView()
    private let ellRow = InfoRowView()
    private let modRow = InfoRowView()
 
    // MARK: - Bottom Start
    
    private let startButton = LevelStartButton()
    
    // MARK: - Animation State
    
    private var didRunStatsAnimation = false
    
    init(levelInfo: LevelInfo, session: GameSession) {
        self.model = LevelModel(levelInfo: levelInfo, session: session)
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
  
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        renderStatic()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        guard !didRunStatsAnimation else { return }
        didRunStatsAnimation = true
        
        animateScreenIntro()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = .black
        
        setupBackground()
        setupTopHUD()
        setupCenterPanel()
        setupStartButton()
        setupLayout()
    }
    
    private func setupBackground() {
        backgroundImageView.translatesAutoresizingMaskIntoConstraints = false
        backgroundImageView.contentMode = .scaleAspectFill
        backgroundImageView.clipsToBounds = true
        
        overlayView.translatesAutoresizingMaskIntoConstraints = false
        overlayView.backgroundColor = UIColor.black.withAlphaComponent(0.22)
        
        view.addSubview(backgroundImageView)
        view.addSubview(overlayView)
    }
    
    private func setupTopHUD() {
        scoreBar.translatesAutoresizingMaskIntoConstraints = false
        bonusesBar.translatesAutoresizingMaskIntoConstraints = false
        livesBar.translatesAutoresizingMaskIntoConstraints = false
  
        scoreBar.configure(
            icon: UIImage(named: "star2"),
            text: "\(model.session.score)"
        )
        bonusesBar.configure(
            icon: UIImage(named: "a_5"),
            text: "\(model.session.bonuses)"
        )
        
   
        livesBar.configure(
            icon: UIImage(named: "bra"),
            text: "\(model.session.lives)"
        )

        
        view.addSubview(scoreBar)
        view.addSubview(bonusesBar)
        view.addSubview(livesBar)
     }
    
       
    private func setupCenterPanel() {
        centerPanelImageView.translatesAutoresizingMaskIntoConstraints = false
    
        contentPanel.translatesAutoresizingMaskIntoConstraints = false
        centerPanelImageView.alpha = 0.9
        
        modeIconView.translatesAutoresizingMaskIntoConstraints = false
        modeIconView.contentMode = .scaleAspectFit
        modeIconView.layer.shadowColor = UIColor.black.cgColor
        modeIconView.layer.shadowOpacity = 0.25
        modeIconView.layer.shadowRadius = 4
        modeIconView.layer.shadowOffset = CGSize(width: 0, height: 2)
        
        levelNumberLabel.translatesAutoresizingMaskIntoConstraints = false
        levelNumberLabel.font = AppFont.title(30)
        levelNumberLabel.textColor = .white
        levelNumberLabel.textAlignment = .center
        levelNumberLabel.layer.shadowColor = UIColor.black.cgColor
        levelNumberLabel.layer.shadowOpacity = 0.35
        levelNumberLabel.layer.shadowRadius = 3
        levelNumberLabel.layer.shadowOffset = CGSize(width: 0, height: 2)
        
        levelSubtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        levelSubtitleLabel.font = AppFont.title(18)
        levelSubtitleLabel.textColor = .white
        levelSubtitleLabel.textAlignment = .center
        levelSubtitleLabel.numberOfLines = 2
        levelSubtitleLabel.layer.shadowColor = UIColor.black.cgColor
        levelSubtitleLabel.layer.shadowOpacity = 0.35
        levelSubtitleLabel.layer.shadowRadius = 3
        levelSubtitleLabel.layer.shadowOffset = CGSize(width: 0, height: 2)
        
        movesRow.titleLabel.text = "Moves"
        colorsRow.titleLabel.text = "Colors"
        ellRow.titleLabel.text = "Ellies"
        modRow.titleLabel.text = "Mode"
   
        movesRow.titleLabel.font = AppFont.title(22)
        movesRow.valueLabel.font = AppFont.title(25)
        movesRow.imageName("clock.png")
        colorsRow.titleLabel.font = AppFont.title(22)
        colorsRow.valueLabel.font = AppFont.title(25)
  
        ellRow.titleLabel.font = AppFont.title(22)
        ellRow.valueLabel.font = AppFont.title(25)
        modRow.titleLabel.font = AppFont.title(22)
        modRow.valueLabel.font = AppFont.title(25)
  
        centerPanelImageView.addSubview(modeIconView)
  
        centerPanelImageView.addSubview(levelNumberLabel)
        centerPanelImageView.addSubview(levelSubtitleLabel)
        centerPanelImageView.addSubview(movesRow)
        centerPanelImageView.addSubview(colorsRow)
        centerPanelImageView.addSubview(ellRow)
        centerPanelImageView.addSubview(modRow)
    
        view.addSubview(centerPanelImageView)
        view.addSubview(contentPanel)
  
    }
    
    private func setupStartButton() {
        contentPanel.isUserInteractionEnabled = false
        centerPanelImageView.isUserInteractionEnabled = true

        startButton.backgroundImage =  UIImage(named: "a_10")
        startButton.title = "PLAY"
        startButton.addTarget(self, action: #selector(startTapped), for: .touchUpInside)
        
        startButton.setTitleStyle(size: 25)
       
        
        startButton.translatesAutoresizingMaskIntoConstraints = false
        rowEllies.translatesAutoresizingMaskIntoConstraints = false
   
        centerPanelImageView.addSubview(startButton)
        centerPanelImageView.addSubview(rowEllies)
   
    }
    
    private func setupLayout() {
        NSLayoutConstraint.activate([
            backgroundImageView.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundImageView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            backgroundImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            overlayView.topAnchor.constraint(equalTo: view.topAnchor),
            overlayView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            overlayView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            overlayView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            // Top HUD
            scoreBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: -10),
            scoreBar.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            scoreBar.heightAnchor.constraint(equalToConstant: 50),
     
             
            bonusesBar.centerYAnchor.constraint(equalTo: scoreBar.centerYAnchor),
            bonusesBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 18),
            bonusesBar.widthAnchor.constraint(equalToConstant: 70),
     
            livesBar.centerYAnchor.constraint(equalTo: scoreBar.centerYAnchor),
            livesBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -18),
            livesBar.widthAnchor.constraint(equalToConstant: 70),
     
            // Center panel
            centerPanelImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            centerPanelImageView.topAnchor.constraint(equalTo: scoreBar.bottomAnchor, constant: 40),
            centerPanelImageView.widthAnchor.constraint(equalToConstant: 320),
            centerPanelImageView.heightAnchor.constraint(equalToConstant: 550),
            
            
            contentPanel.topAnchor.constraint(equalTo: centerPanelImageView.topAnchor),
            contentPanel.bottomAnchor.constraint(equalTo: centerPanelImageView.bottomAnchor),
            contentPanel.leadingAnchor.constraint(equalTo: centerPanelImageView.leadingAnchor),
            contentPanel.trailingAnchor.constraint(equalTo: centerPanelImageView.trailingAnchor),
          
            modeIconView.topAnchor.constraint(equalTo: centerPanelImageView.topAnchor, constant: 28),
            modeIconView.centerXAnchor.constraint(equalTo: centerPanelImageView.centerXAnchor),
            modeIconView.widthAnchor.constraint(equalToConstant: 60),
            modeIconView.heightAnchor.constraint(equalToConstant: 60),
            
            levelNumberLabel.topAnchor.constraint(equalTo: modeIconView.bottomAnchor, constant: 10),
            levelNumberLabel.leadingAnchor.constraint(equalTo: centerPanelImageView.leadingAnchor, constant: 20),
            levelNumberLabel.trailingAnchor.constraint(equalTo: centerPanelImageView.trailingAnchor, constant: -20),
            
            levelSubtitleLabel.topAnchor.constraint(equalTo: levelNumberLabel.bottomAnchor, constant: 6),
            levelSubtitleLabel.leadingAnchor.constraint(equalTo: centerPanelImageView.leadingAnchor, constant: 20),
            levelSubtitleLabel.trailingAnchor.constraint(equalTo: centerPanelImageView.trailingAnchor, constant: -20),
            
            movesRow.topAnchor.constraint(equalTo: levelSubtitleLabel.bottomAnchor, constant: 24),
            movesRow.leadingAnchor.constraint(equalTo: centerPanelImageView.leadingAnchor, constant: 28),
            movesRow.trailingAnchor.constraint(equalTo: centerPanelImageView.trailingAnchor, constant: -28),
            
            colorsRow.topAnchor.constraint(equalTo: movesRow.bottomAnchor, constant: 12),
            colorsRow.leadingAnchor.constraint(equalTo: centerPanelImageView.leadingAnchor, constant: 28),
            colorsRow.trailingAnchor.constraint(equalTo: centerPanelImageView.trailingAnchor, constant: -28),
            
            ellRow.topAnchor.constraint(equalTo: colorsRow.bottomAnchor, constant: 12),
            ellRow.leadingAnchor.constraint(equalTo: centerPanelImageView.leadingAnchor, constant: 28),
            ellRow.trailingAnchor.constraint(equalTo: centerPanelImageView.trailingAnchor, constant: -28),
            
            modRow.topAnchor.constraint(equalTo: ellRow.bottomAnchor, constant: 12),
            modRow.leadingAnchor.constraint(equalTo: centerPanelImageView.leadingAnchor, constant: 28),
            modRow.trailingAnchor.constraint(equalTo: centerPanelImageView.trailingAnchor, constant: -28),
   
            rowEllies.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            rowEllies.topAnchor.constraint(equalTo: modRow.bottomAnchor, constant: 35),
            rowEllies.heightAnchor.constraint(equalToConstant: 44),
   
         // Start button
            startButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            startButton.topAnchor.constraint(equalTo: rowEllies.bottomAnchor, constant: 24),
            startButton.widthAnchor.constraint(equalToConstant: 160),
            startButton.heightAnchor.constraint(equalToConstant: 80)
        ])
    }
    
    // MARK: - Render
    
    private func renderStatic() {
        let session = model.session
        let levelInfo = model.levelInfo
        
        backgroundImageView.image = UIImage(named: levelInfo.backgroundImageName)
        
        var numElle = session.getNumberOfEllies()
        if case .single = levelInfo.mode {
            numElle = 1
            movesRow.titleLabel.text = "Coins"
        }
        
        levelNumberLabel.text = "Level \(levelInfo.number)"
        levelSubtitleLabel.text = levelInfo.title
        
        movesRow.valueLabel.text = "\(levelInfo.moves)"
        colorsRow.valueLabel.text = "\(levelInfo.colorsCount)"
        ellRow.valueLabel.text = "\(numElle)"
        
        switch levelInfo.mode {
            case .normal:
            modRow.valueLabel.text = "UNIFORM"
            centerPanelImageView.setColor(1)
            contentPanel.setDashedBorderColor(UIColor(red: 0.1, green: 0.42, blue: 0.95, alpha: 1))
            modeIconView.play(prefix: "w", frameCount: 4, duration: 0.5)
    
 
            case .single:
            modRow.valueLabel.text = "GOLDEN"
            colorsRow.valueLabel.text = "Coin"
            movesRow.imageName("crown")
            contentPanel.setDashedBorderColor(UIColor.yellow)
            startButton.backgroundImage =  UIImage(named: "a_9")
            modeIconView.play(prefix: "g", frameCount: 4, duration: 0.5)
            centerPanelImageView.setColor(2)
        
   
     
            default:
            modeIconView.play(prefix: "d", frameCount: 4, duration: 0.4)
            modRow.valueLabel.text = "DIABLO"
            startButton.backgroundImage =  UIImage(named: "a_7")
            centerPanelImageView.setColor(3)
            contentPanel.setDashedBorderColor(UIColor(red: 1.0, green: 0.02, blue: 0.05, alpha: 1))
        }
    
        
        if case .single = levelInfo.mode {
            rowEllies.configureEllies(count: 3, isGolden: true)
        } else {
            rowEllies.configureEllies(count: levelInfo.colorsCount)
        }
        
         // initial hidden state for intro animation
        centerPanelImageView.alpha = 0
        centerPanelImageView.transform = CGAffineTransform(translationX: 0, y: 14).scaledBy(x: 0.96, y: 0.96)
        
        startButton.alpha = 0
        startButton.transform = CGAffineTransform(translationX: 0, y: 16)
    }
    
    
    private func renderHUDFinal() {
        let session = model.session
        scoreBar.setText("\(session.score)")
        bonusesBar.setText("\(session.bonuses)")
        livesBar.setText("\(session.lives)")
    }
    
    // MARK: - Animations
    
    private func animateScreenIntro() {
        UIView.animate(
            withDuration: 0.18,
            delay: 0.0,
            usingSpringWithDamping: 0.82,
            initialSpringVelocity: 0.6,
            options: [.curveEaseOut]
        ) {
            self.centerPanelImageView.alpha = 1
            self.centerPanelImageView.transform = .identity
        }
        
        UIView.animate(
            withDuration: 0.3,
            delay: 0,
            usingSpringWithDamping: 0.82,
            initialSpringVelocity: 0.6,
            options: [.curveEaseOut]
        ) {
            self.startButton.alpha = 1
            self.startButton.transform = .identity
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
            SoundManager.shared.play(.out)
            self.animateHUDStats()
        }
    }
    
    private func animateHUDStats() {
        let session = model.session
  
        animateBarNum(
            bar: scoreBar,
            from: 0,
            to: session.score,
            duration: 0.7
        )
        
        animateBarNum(
            bar:  bonusesBar,
            from: 0,
            to: session.bonuses,
            duration: 0.65
        )
        
        animateBarNum(
            bar: livesBar,
            from: 0,
            to: session.lives,
            duration: 0.6
        )
        
      }
    
    
    
    
    
    private func animateBarNum(
        bar: IconLabelBarView,
        from: Int,
        to: Int,
        duration: TimeInterval
    ) {
        let startTime = CACurrentMediaTime()
        
        func tick() {
            let elapsed = CACurrentMediaTime() - startTime
            let progress = min(1.0, elapsed / duration)
            
            let eased = 1.0 - pow(1.0 - progress, 3.0)
            let value = from + Int(round(Double(to - from) * eased))
            //      label.text = "\(prefix)\(value)"
            bar.setText("\(value)")
            
            let scale = 1.0 + 0.06 * sin(progress * .pi)
            bar.transform = CGAffineTransform(scaleX: scale, y: scale)
            
            if progress < 1.0 {
                DispatchQueue.main.async {
                    tick()
                }
            } else {
                bar.setText("\(to)")
                
                UIView.animate(withDuration: 0.12) {
                    bar.transform = .identity
                }
            }
        }
        
        tick()
    }
    
    private func animateLabelNumber(
        label: UILabel,
        prefix: String,
        from: Int,
        to: Int,
        duration: TimeInterval
    ) {
        let startTime = CACurrentMediaTime()
        
        func tick() {
            let elapsed = CACurrentMediaTime() - startTime
            let progress = min(1.0, elapsed / duration)
            
            let eased = 1.0 - pow(1.0 - progress, 3.0)
            let value = from + Int(round(Double(to - from) * eased))
            label.text = "\(prefix)\(value)"
            
            let scale = 1.0 + 0.06 * sin(progress * .pi)
            label.transform = CGAffineTransform(scaleX: scale, y: scale)
            
            if progress < 1.0 {
                DispatchQueue.main.async {
                    tick()
                }
            } else {
                label.text = "\(prefix)\(to)"
                UIView.animate(withDuration: 0.12) {
                    label.transform = .identity
                }
            }
        }
        
        tick()
    }
    
    
    // MARK: - Actions
    
    @objc private func startTapped() {
        modeIconView.stop()
        SoundManager.shared.play(.click)
        
    //    var count = model.countOnBoard()
        
    //    print("golden coin is ------------- \(count)")
        
        onStart?(model.levelInfo, model.session)
    }
}
