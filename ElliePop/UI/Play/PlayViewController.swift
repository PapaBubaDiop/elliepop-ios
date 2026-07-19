import UIKit
import GoogleMobileAds


final class PlayViewController: UIViewController, UIGestureRecognizerDelegate {
    var onLevelCompleted: ((Int, GameSession) -> Void)?
    var onExit: (() -> Void)?
    
    private let model: PlayModel
    private var bannerView: BannerView?
    
    private let backgroundImageView = UIImageView()
    var topView = UIImageView()
    
    private let mergeCombo = MergeComboView()
    let scoreBar = IconLabelBarView()
    let starsBar = IconLabelBarView()
    private let rowEllies = RowView()
    private let movesBadge = ImageLabelView()
    private let levelBadge = ImageLabelView()
    private let brushButton = BrushButton()
    
    var diabloView = DiabloView()
    private let boardContainer = UIView()
    private let boardGrid = UIStackView()
    private let lastMoveView = LastMoveView()
    
    private var cellViews: [[BoardCellView]] = []
    private var ellieViews: [[EllieView?]] = Array(
        repeating: Array(repeating: nil, count: PlayModel.size),
        count: PlayModel.size
    )
    
    private var dragSourcePosition: BoardPosition?
    private var draggedImageView: UIImageView?
    private var draggedPiece: ElliePiece?
    
    private var possibleMovePositions: [BoardPosition] = []
    private var pendingDropPositions: Set<BoardPosition> = []
    private var dragTouchOffset: CGPoint = .zero
    
    private let dropRowView = DropRowView()
    
    private let exitButton = UIButton(type: .custom)
    private var dragStartFrameInView: CGRect = .zero
    
    init(levelInfo: LevelInfo, session: GameSession) {
        self.model = PlayModel(levelInfo: levelInfo, session: session)
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        buildBoardGrid()
        renderBoard()
        renderTexts()
        renderCombo()
        renderDropRow()
        setupAdBanner()
    }
   
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        dropRowView.startPeekAnimation()
        movesBadge.animateAppear()
        animateBrushButtonOnStartIfNeeded()
    }
     
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        renderDiabloRowsOverlay()
    }
    
    // MARK: - Setup UI
    private func setupUI() {
        view.backgroundColor = .black
        backgroundImageView.translatesAutoresizingMaskIntoConstraints = false
        backgroundImageView.image = UIImage(named: model.levelInfo.backgroundImageName)
        backgroundImageView.contentMode = .scaleAspectFill
        backgroundImageView.clipsToBounds = true
        
        setupTopLabels()
        
        exitButton.translatesAutoresizingMaskIntoConstraints = false
        exitButton.setImage(UIImage(named: "exit"), for: .normal)
        exitButton.imageView?.contentMode = .scaleAspectFit
        exitButton.addTarget(self, action: #selector(exitTapped), for: .touchUpInside)
         
        boardContainer.translatesAutoresizingMaskIntoConstraints = false
        boardContainer.backgroundColor = UIColor.black.withAlphaComponent(0.4)
        boardContainer.layer.cornerRadius = 28
        boardContainer.layer.cornerCurve = .continuous
        boardContainer.layer.borderWidth = 1
        boardContainer.layer.borderColor = UIColor.white.withAlphaComponent(0.10).cgColor
        
        boardGrid.translatesAutoresizingMaskIntoConstraints = false
        boardGrid.axis = .vertical
        boardGrid.spacing = 4
        boardGrid.distribution = .fillEqually
        
        topView.translatesAutoresizingMaskIntoConstraints = false
        
        topView.image = UIImage(named: "a_8.png")
        topView.contentMode = .scaleToFill
        topView.clipsToBounds = true
        
        view.addSubview(backgroundImageView)
        view.addSubview(topView)
        view.addSubview(scoreBar)
        view.addSubview(starsBar)
        view.addSubview(exitButton)
        
        view.addSubview(movesBadge)
        view.addSubview(levelBadge)
        movesBadge.configure(image: UIImage(named: "clock_2.png"))
        levelBadge.configure(image: UIImage(named: "a_20.png"))
        movesBadge.setFont(AppFont.title(27))
        movesBadge.alpha = 0
        movesBadge.transform = CGAffineTransform(scaleX: 0.25, y: 0.25)
        
        view.addSubview(mergeCombo)
        mergeCombo.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(boardContainer)
        boardContainer.addSubview(boardGrid)
        
        lastMoveView.translatesAutoresizingMaskIntoConstraints = false
        lastMoveView.isHidden = true
        view.addSubview(lastMoveView)

        view.addSubview(dropRowView)
        setupBrushButton()
        
        NSLayoutConstraint.activate([
            backgroundImageView.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundImageView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            backgroundImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            topView.topAnchor.constraint(equalTo: view.topAnchor),
            topView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            
            topView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            topView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            exitButton.bottomAnchor.constraint(equalTo: topView.bottomAnchor, constant: -8),
            exitButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 4),
            exitButton.widthAnchor.constraint(equalToConstant: 53),
            exitButton.heightAnchor.constraint(equalToConstant: 53),
            
            scoreBar.centerYAnchor.constraint(equalTo: exitButton.centerYAnchor),
            scoreBar.centerXAnchor.constraint(equalTo: view.centerXAnchor, constant: -56),
            scoreBar.widthAnchor.constraint(equalToConstant: 130),
            scoreBar.heightAnchor.constraint(equalToConstant: 41),
            
            starsBar.centerYAnchor.constraint(equalTo: scoreBar.centerYAnchor),
            starsBar.centerXAnchor.constraint(equalTo: view.centerXAnchor, constant: 71),
            starsBar.widthAnchor.constraint(equalToConstant: 100),
            starsBar.heightAnchor.constraint(equalToConstant: 41),
            
            levelBadge.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -4),
            levelBadge.centerYAnchor.constraint(equalTo: exitButton.centerYAnchor),
            levelBadge.widthAnchor.constraint(equalToConstant: 55),
            levelBadge.heightAnchor.constraint(equalToConstant: 50),
            
            movesBadge.centerYAnchor.constraint(equalTo: dropRowView.centerYAnchor),
            movesBadge.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 10),
            movesBadge.widthAnchor.constraint(equalToConstant: 64),
            movesBadge.heightAnchor.constraint(equalToConstant: 60),
            
            lastMoveView.centerXAnchor.constraint(equalTo: dropRowView.centerXAnchor),
            lastMoveView.centerYAnchor.constraint(equalTo: dropRowView.centerYAnchor),
            lastMoveView.widthAnchor.constraint(equalTo: dropRowView.widthAnchor, multiplier: 0.8 ),
            lastMoveView.heightAnchor.constraint(equalToConstant: 46),
        
            dropRowView.topAnchor.constraint(equalTo: scoreBar.bottomAnchor, constant: 55),
            dropRowView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            dropRowView.heightAnchor.constraint(equalToConstant: 57),
            dropRowView.widthAnchor.constraint(equalToConstant: 220),
            
            boardContainer.topAnchor.constraint(equalTo: dropRowView.bottomAnchor, constant: 40),
            boardContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            boardContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            boardContainer.heightAnchor.constraint(equalTo: boardContainer.widthAnchor),
            
            boardGrid.topAnchor.constraint(equalTo: boardContainer.topAnchor, constant: 12),
            boardGrid.bottomAnchor.constraint(equalTo: boardContainer.bottomAnchor, constant: -12),
            boardGrid.leadingAnchor.constraint(equalTo: boardContainer.leadingAnchor, constant: 12),
            boardGrid.trailingAnchor.constraint(equalTo: boardContainer.trailingAnchor, constant: -12),
            
            rowEllies.topAnchor.constraint(equalTo: brushButton.bottomAnchor, constant: 8),
            rowEllies.centerXAnchor.constraint(equalTo: view.centerXAnchor),
  rowEllies.heightAnchor.constraint(equalToConstant: 30),
        
            brushButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            brushButton.widthAnchor.constraint(equalToConstant: 150),
            brushButton.heightAnchor.constraint(equalToConstant: 80),
            
            brushButton.topAnchor.constraint(equalTo: boardContainer.bottomAnchor, constant: 15),
            
            mergeCombo.centerYAnchor.constraint(equalTo: dropRowView.centerYAnchor),
            mergeCombo.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -6),
        ])
    }
    
    private func renderBrushButton() {
        let shouldShow = model.lives > 0
        brushButton.isHidden = !shouldShow
        brushButton.alpha = shouldShow ? 1.0 : 0.0
    }
    
    private func setupBrushButton() {
        brushButton.translatesAutoresizingMaskIntoConstraints = false
        brushButton.backgroundImage = UIImage(named: "a_7.png")
        brushButton.icon = UIImage(named: "bra")
        brushButton.text = model.lives>1 ? "\(model.lives)" : ""
        brushButton.isHidden = true

        rowEllies.translatesAutoresizingMaskIntoConstraints = false
        if case .single = model.levelInfo.mode {
            rowEllies.configureEllies(count: 3, isGolden: true)
        } else {
            rowEllies.configureEllies(count: model.levelInfo.colorsCount)
        }
        brushButton.addTarget(self, action: #selector(brushTapped), for: .touchUpInside)
        
        view.addSubview(rowEllies)
        view.addSubview(brushButton)
    }
    
    @objc private func exitTapped() {
        UIView.animate(withDuration: 0.08, animations: {
            self.exitButton.transform = CGAffineTransform(scaleX: 0.85, y: 0.85)
        }) { _ in
            UIView.animate(withDuration: 0.12) {
                self.exitButton.transform = .identity
            }
        }
        
        let overlay = GameConfirmOverlayView()
        overlay.show(
            in: view,
            iconName: "warning",
            title: "Exit Game?",
            message: "Do you really want to leave this game?",
            leftButtonTitle: "Exit",
            rightButtonTitle: "Keep",
            animatedBackgroundView: boardContainer,
            onLeft: { [weak self] in
                self?.onExit?()
            },
            onRight: {
                // nothing, just close popup
            }
        )
    }
    
    
    private func setupAdBanner() {
        let banner = AdsManager.shared.makeBanner(rootViewController: self)
        view.addSubview(banner)
        
        NSLayoutConstraint.activate([
            banner.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            banner.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
        
        bannerView = banner
    }
    
    
    private func renderDiabloRowsOverlay() {
        diabloView.isHidden = true
        guard case .diablo(let rows) = model.levelInfo.mode else { return }
        guard rows > 0 else { return }
        guard !cellViews.isEmpty else { return }
        
        let rowUp = rows / 10
        let rowDown = rows % 10
 
        view.layoutIfNeeded()
        boardContainer.layoutIfNeeded()
        
        diabloView.isHidden = false
        
        let boardFrame = boardGrid.frame
        let xSize = boardFrame.width
        let ySize = boardFrame.height / 5 * CGFloat(rowDown - rowUp)
        let yStart = boardFrame.height / 5 * CGFloat(rowUp)
        diabloView.frame = CGRect(
            x: boardFrame.minX,
            y: boardFrame.minY + yStart,
            width: xSize,
            height: ySize
        )
        
    }
    
    
    private func setupTopLabels() {
        [movesBadge, levelBadge].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        scoreBar.translatesAutoresizingMaskIntoConstraints = false
        starsBar.translatesAutoresizingMaskIntoConstraints = false
        
        scoreBar.configure(
            icon: UIImage(named: "star2"),
            text: String(format: "%04d", model.score)
        )
        starsBar.configure(
            icon: UIImage(named: "a_5"),
            text: String(format: "%03d", model.bonuses)
        )
    }
    
    private func buildBoardGrid() {
        
        diabloView.translatesAutoresizingMaskIntoConstraints = true
        diabloView.isHidden = true
        diabloView.isUserInteractionEnabled = false
        
        for row in cellViews {
            for cell in row {
                cell.removeFromSuperview()
            }
        }
        
        cellViews.removeAll()
        
        let size = PlayModel.size
        let cellSize = ( view.bounds.width - 32 ) / CGFloat(size)
        
        for row in 0..<size {
            var rowViews: [BoardCellView] = []
            
            for col in 0..<size {
                let cell = BoardCellView()
                boardContainer.addSubview(cell)
                
                cell.frame = CGRect(
                    x: CGFloat(col) * cellSize,
                    y: CGFloat(row) * cellSize,
                    width: cellSize,
                    height: cellSize
                )
                rowViews.append(cell)
            }
            cellViews.append(rowViews)
        }
        boardContainer.addSubview(diabloView)
    }
    
    
    // MARK: - Render
    private func renderMoves() {
        let ml = String(format: ":%02d", model.movesLeft)
        movesBadge.label.text = ml
    }
    
 
    private func renderTexts() {
        renderMoves()
        levelBadge.label.text = "\(model.levelInfo.number)"
        brushButton.text = model.lives>1 ? "\(model.lives)" : ""
        starsBar.textLabel.text = String(format: "%03d", model.bonuses)
    }
    
    
    private func renderCombo() {
        mergeCombo.configure(
            color: model.lastMergedColor,
            count: model.mergeChainCount
        )
   }
    
    
    @objc private func brushTapped() {
        guard model.lives > 0 else { return }
        
        model.consumeLifeForBrush()
        renderTexts()
        renderBrushButton()
        
        let (previewBoard, _) = model.makeBrushResultBoard()
        SoundManager.shared.play(.sling)
        
        animateBrushSweepWithLivePaint(previewBoard: previewBoard) { [weak self] in
            guard let self else { return }
            
            self.model.applyBrushResultBoard(previewBoard)
            self.renderBoard()
            self.renderCombo()
            self.checkGameStateAfterMove()
        }
    }
    
    
    private func animateBrushRow(
        _ row: Int,
        previewBoard: [[ElliePiece?]]
    ) {
        guard row >= 0, row < PlayModel.size else { return }
        
        for col in 0..<PlayModel.size {
            let newPiece = previewBoard[row][col]
            let currentEllie = ellieViews[row][col]
            
            if let currentEllie {
                 if let newPiece {
                    currentEllie.image = UIImage(named: newPiece.color.imageName)
                    currentEllie.alpha = 0.85
                    currentEllie.transform = CGAffineTransform(translationX: 0, y: -12)
                        .scaledBy(x: 1.06, y: 1.06)
                    
                    UIView.animate(
                        withDuration: 0.30,
                        delay: 0.02 * Double(col),
                        usingSpringWithDamping: 0.50,
                        initialSpringVelocity: 3.0,
                        options: [.curveEaseOut]
                    ) {
                        currentEllie.transform = .identity
                        currentEllie.alpha = 1.0
                    }
                } else {
                    UIView.animate(
                        withDuration: 0.22,
                        delay: 0.01 * Double(col),
                        options: [.curveEaseOut]
                    ) {
                        currentEllie.alpha = 0.0
                        currentEllie.transform = CGAffineTransform(scaleX: 0.2, y: 0.2)
                    } completion: { _ in
                        currentEllie.removeFromSuperview()
                        self.ellieViews[row][col] = nil
                    }
                }
            } else {
                guard let newPiece else { continue }
                
                let cell = cellViews[row][col]
                let frame = cell.frame.insetBy(dx: 4, dy: 4)
                
                let newEllie = EllieView(piece: newPiece)
                newEllie.frame = frame
                newEllie.alpha = 0.0
                newEllie.transform = CGAffineTransform(translationX: 0, y: -16)
                    .scaledBy(x: 0.6, y: 0.6)
                newEllie.tag = row * 100 + col
                if newPiece.color.rawValue < 5 {
                    let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
                    pan.delegate = self
                    
                    let press = UILongPressGestureRecognizer(target: self, action: #selector(handlePress(_:)))
                    press.minimumPressDuration = 0.02
                    press.allowableMovement = 12
                    press.delegate = self
                    
                    newEllie.addGestureRecognizer(press)
                    newEllie.addGestureRecognizer(pan)
                }
                
                boardContainer.addSubview(newEllie)
                ellieViews[row][col] = newEllie
                
                UIView.animate(
                    withDuration: 0.30,
                    delay: 0.02 * Double(col),
                    usingSpringWithDamping: 0.52,
                    initialSpringVelocity: 3.2,
                    options: [.curveEaseOut]
                ) {
                    newEllie.alpha = 1.0
                    newEllie.transform = .identity
                }
            }
        }
    }
     
    
    private func animateBrushSweepWithLivePaint(
        previewBoard: [[ElliePiece?]],
        completion: @escaping () -> Void
    ) {
        boardContainer.layoutIfNeeded()
        view.layoutIfNeeded()
        
        let boardFrameInView = boardContainer.convert(boardContainer.bounds, to: view)
        
        let penSize = boardFrameInView.width
        let duration: TimeInterval = 1.75
        
        let penView = UIImageView(image: UIImage(named: "pen"))
        penView.contentMode = .scaleAspectFit
        penView.frame = CGRect(
            x: boardFrameInView.minX,
            y: boardFrameInView.minY - penSize,
            width: penSize,
            height: penSize
        )
        penView.layer.zPosition = 8000
        penView.transform = CGAffineTransform(rotationAngle: -0.08)
        view.addSubview(penView)
        
        let rowDuration = duration / Double(PlayModel.size + 1)
        for row in 0..<PlayModel.size {
            DispatchQueue.main.asyncAfter(deadline: .now() + rowDuration * Double(row + 2)) {
                self.animateBrushRow(row, previewBoard: previewBoard)
                if row==2 {
                    SoundManager.shared.play(.shift)
                }
            }
        }
        
        UIView.animate(
            withDuration: duration,
            delay: 0,
            options: [.curveEaseInOut]
        ) {
            penView.frame.origin.y = boardFrameInView.maxY - penSize * 0.35
        }
        
        let wiggle = CAKeyframeAnimation(keyPath: "position.x")
        let midX = penView.layer.position.x
        wiggle.values = [
            midX,
            midX - 10,
            midX + 8,
            midX - 6,
            midX + 5,
            midX
        ]
        wiggle.keyTimes = [0.0, 0.18, 0.38, 0.60, 0.82, 1.0]
        wiggle.duration = duration
        wiggle.isAdditive = false
        wiggle.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        penView.layer.add(wiggle, forKey: "brushWiggleX")
        
        // И маленькое покачивание угла
        let rotate = CAKeyframeAnimation(keyPath: "transform.rotation.z")
        rotate.values = [-0.08, -0.02, 0.04, -0.015, 0.02, 0.0]
        rotate.keyTimes = [0.0, 0.18, 0.38, 0.60, 0.82, 1.0]
        rotate.duration = duration
        rotate.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        penView.layer.add(rotate, forKey: "brushRotate")
        
     
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            UIView.animate(withDuration: 0.18, animations: {
                penView.alpha = 0.0
            }, completion: { _ in
                penView.removeFromSuperview()
                completion()
            })
        }
    }
    
    
    
    private func renderCellsOnly() {
        for row in 0..<PlayModel.size {
            for col in 0..<PlayModel.size {
                let position = BoardPosition(row: row, col: col)
                let cell = cellViews[row][col]
                let noEllie = ellieViews[row][col] == nil
                
                let isPossible = possibleMovePositions.contains(position)
                cell.setPossibleMove(isPossible, noEllie)
            }
        }
    }
    
    private func renderDropped(_ droppedPosition: BoardPosition?) {
        for row in 0..<PlayModel.size {
            for col in 0..<PlayModel.size {
                let position = BoardPosition(row: row, col: col)
                
                if droppedPosition == position {
                    let cell = cellViews[row][col]
                    let frameInBoard = cell.frame.insetBy(dx: 8, dy: 8)
                    let piece = model.piece(at: position)!
                    
                    let ellie = EllieView(piece: piece)
                    ellie.frame = frameInBoard
                    ellie.tag = row * 100 + col
                   
                    let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
                    pan.delegate = self
                    let press = UILongPressGestureRecognizer(target: self, action: #selector(handlePress(_:)))
                    press.minimumPressDuration = 0.02
                    press.allowableMovement = 12
                    press.delegate = self
                    
                    ellie.addGestureRecognizer(press)
                    ellie.addGestureRecognizer(pan)
                    boardContainer.addSubview(ellie)
                    ellieViews[row][col] = ellie
                }
            }
        }
     }
    
    private func renderBoard() {
        for row in 0..<PlayModel.size {
            for col in 0..<PlayModel.size {
                let position = BoardPosition(row: row, col: col)
                let cell = cellViews[row][col]
                let noEllie = ellieViews[row][col] == nil
                let isPossible = possibleMovePositions.contains(position)
                cell.setPossibleMove(isPossible, noEllie)
            }
        }
        
        for row in 0..<PlayModel.size {
            for col in 0..<PlayModel.size {
                ellieViews[row][col]?.removeFromSuperview()
                ellieViews[row][col] = nil
            }
        }
        
        for row in 0..<PlayModel.size {
            for col in 0..<PlayModel.size {
                let position = BoardPosition(row: row, col: col)
                
                guard let piece = model.piece(at: position) else { continue }
                if pendingDropPositions.contains(position) { continue }
                
                let cell = cellViews[row][col]
                let frameInBoard = cell.frame.insetBy(dx: 8, dy: 8)
                
                let ellie = EllieView(piece: piece)
                ellie.frame = frameInBoard
                ellie.tag = row * 100 + col
                
                
                if piece.color.rawValue < 5 {
                    let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
                    pan.delegate = self
                    let press = UILongPressGestureRecognizer(target: self, action: #selector(handlePress(_:)))
                    press.minimumPressDuration = 0.02
                    press.allowableMovement = 12
                    press.delegate = self
                    
                    ellie.addGestureRecognizer(press)
                    ellie.addGestureRecognizer(pan)
                }
                
                if dragSourcePosition == position {
                    ellie.isHidden = true
                }
                
                boardContainer.addSubview(ellie)
                ellieViews[row][col] = ellie
            }
        }
    }
    
    private func animateBrushButtonOnStartIfNeeded() {
        guard model.lives > 0 else {
            brushButton.isHidden = true
            brushButton.alpha = 0.0
            return
        }
        
        brushButton.isHidden = false
        brushButton.alpha = 0.0
        brushButton.transform = CGAffineTransform(translationX: 0, y: 18).scaledBy(x: 0.85, y: 0.85)
        
        UIView.animate(
            withDuration: 0.32,
            delay: 0.45,
            usingSpringWithDamping: 0.62,
            initialSpringVelocity: 4.0,
            options: [.curveEaseOut]
        ) {
            self.brushButton.alpha = 1.0
            self.brushButton.transform = .identity
        }
    }
    
    private func boardPosition(for ellieView: UIView) -> BoardPosition? {
        let tag = ellieView.tag
        let row = tag / 100
        let col = tag % 100
        
        guard row >= 0, row < PlayModel.size, col >= 0, col < PlayModel.size else {
            return nil
        }
        
        return BoardPosition(row: row, col: col)
    }
    
    private func boardPosition(at point: CGPoint) -> BoardPosition? {
        for row in 0..<PlayModel.size {
            for col in 0..<PlayModel.size {
                let cell = cellViews[row][col]
                if cell.frame.contains(point) {
                    return BoardPosition(row: row, col: col)
                }
            }
        }
        return nil
    }
    
    
    @objc private func handlePress(_ gesture: UILongPressGestureRecognizer) {
        guard let ellieView = gesture.view as? EllieView,
              let position = boardPosition(for: ellieView)
        else { return }
        
        switch gesture.state {
        case .began:
            showPossibleMoves(for: position)
            
        case .ended, .cancelled, .failed:
            if draggedImageView == nil {
                hidePossibleMoves()
            }
            
        default:
            break
        }
    }
    
    private func showPossibleMoves(for position: BoardPosition) {
        possibleMovePositions = model.possibleMoves(from: position)
        renderCellsOnly()
    }
    
    private func hidePossibleMoves() {
        possibleMovePositions.removeAll()
        renderCellsOnly()
    }
    
    
    func gestureRecognizer(
        _ gestureRecognizer: UIGestureRecognizer,
        shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer
    ) -> Bool {
        true
    }
    
    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        guard let sourceEllieView = gesture.view as? EllieView,
              let sourcePosition = boardPosition(for: sourceEllieView)
        else { return }
        
        let location = gesture.location(in: boardContainer)
         
        switch gesture.state {
        case .began:
            beginDrag(from: sourcePosition, sourceEllieView: sourceEllieView, touchPoint: location)
        case .changed:
            updateDrag(to: location)
            
        case .ended, .cancelled, .failed:
            if draggedImageView != nil {
                endDrag(at: location)
            } else {
                hidePossibleMoves()
            }
            
        default:
            break
        }
    }
    
    private func beginDrag(from position: BoardPosition, sourceEllieView: EllieView, touchPoint: CGPoint) {
        guard draggedImageView == nil else { return }
        
        dragSourcePosition = position
        draggedPiece = sourceEllieView.piece
        
        let frame = sourceEllieView.frame
        dragTouchOffset = CGPoint(
            x: touchPoint.x - frame.midX,
            y: touchPoint.y - frame.midY
        )
        
        let dragView = UIImageView(frame: frame)
        dragView.image = sourceEllieView.image
        dragView.contentMode = .scaleAspectFit
        dragView.layer.zPosition = 5000
        
        boardContainer.addSubview(dragView)
        draggedImageView = dragView
        
        sourceEllieView.isHidden = true
        
        showPossibleMoves(for: position)
        
        UIView.animate(withDuration: 0.12) {
            dragView.transform = CGAffineTransform(scaleX: 1.4, y: 1.4)
        }
    }
    
    private func updateDrag(to point: CGPoint) {
         
        draggedImageView?.center = CGPoint(
            x: point.x - dragTouchOffset.x,
            y: point.y - dragTouchOffset.y
        )
    }
    
    private func endDrag(at point: CGPoint) {
        guard
            let from = dragSourcePosition,
            let piece = draggedPiece,
            let draggedImageView = draggedImageView
        else {
            resetDragState()
            return
        }
        
        guard let to = boardPosition(at: point),
              possibleMovePositions.contains(to)
        else {
            cancelDrag(draggedImageView: draggedImageView, sourcePosition: from)
            return
        }
        
        completeDragMove(
            draggedImageView: draggedImageView,
            from: from,
            to: to,
            piece: piece
        )
    }
    
    
    private func cancelDrag(draggedImageView: UIImageView, sourcePosition: BoardPosition) {
        let sourceCell = cellViews[sourcePosition.row][sourcePosition.col]
        let targetFrame = sourceCell.frame.insetBy(dx: 4, dy: 4)
        
        UIView.animate(withDuration: 0.18, animations: {
            draggedImageView.transform = .identity
            draggedImageView.frame = targetFrame
        }, completion: { _ in
            draggedImageView.removeFromSuperview()
            self.resetDragState()
            self.renderBoard()
        })
    }
    
    
    private func renderDropRowVisibility() {
        let shouldShow = model.movesLeft > 1 && !model.isSingle()
        lastMoveView.text(model.isSingle() ? "Golden Level" : "⚠️ LAST MOVE")
        if shouldShow {
            dropRowView.isHidden = false
            UIView.animate(withDuration: 0.2) {
                self.dropRowView.alpha = 1.0
                self.lastMoveView.isHidden = true
            }
        } else {
            if !model.isSingle() {
                SoundManager.shared.play(.clear)
            }
            UIView.animate(withDuration: 0.2, animations: {
                self.dropRowView.alpha = 0.0
            }, completion: { _ in
                self.dropRowView.isHidden = true
                self.lastMoveView.isHidden = false
             })
        }
    }
    
    private func renderDropRow() {
        dropRowView.isHidden = model.isSingle()
        if !model.isSingle() {
            dropRowView.configure(with: model.dropRow)
        }
    }
    
    private func makeScoreSound(_ d:Int) {
        if d==1 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                SoundManager.shared.play(.click)
            }
        }
        if d==2 {
            SoundManager.shared.play(.click)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                SoundManager.shared.play(.click)
            }
        }
        if d==3 || d==4 {
            SoundManager.shared.play(.click)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                SoundManager.shared.play(.click)
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                SoundManager.shared.play(.click)
            }
        }
        if d>=5 {
            for i in 0..<5 {
                let del = Double(i) * 0.15
                DispatchQueue.main.asyncAfter(deadline: .now() + del) {
                    SoundManager.shared.play(.click)
                }
            }
        }
    }
    
    private func animateScoreChange(from oldValue: Int, to newValue: Int) {
        let duration: TimeInterval = 0.5
        let startTime = CACurrentMediaTime()
        makeScoreSound(newValue-oldValue)
        
        func update() {
            let elapsed = CACurrentMediaTime() - startTime
            let progress = min(1.0, elapsed / duration)
            
            let current = oldValue + Int(Double(newValue - oldValue) * progress)
            scoreBar.textLabel.text = String(format: "%04d", current)
            
            let scale = 1.0 + 0.08 * sin(progress * .pi)
            scoreBar.transform = CGAffineTransform(scaleX: scale, y: scale)
            
            if progress < 1.0 {
                DispatchQueue.main.async {
                    update()
                 }
            } else {
                scoreBar.textLabel.text = String(format: "%04d", current)
                UIView.animate(withDuration: 0.12) {
                    self.scoreBar.transform = .identity
                }
            }
        }
        update()
    }
    
    private func animateDiabloRowClear(
        positionsToClear: [BoardPosition],
        completion: @escaping () -> Void
    ) {
        guard !positionsToClear.isEmpty else {
            completion()
            return
        }
        
        boardContainer.layoutIfNeeded()
        view.layoutIfNeeded()
        
        var snapshots: [UIImageView] = []
        
        for position in positionsToClear {
            guard let ellieView = ellieViews[position.row][position.col] else { continue }
            
            let snapshot = UIImageView(frame: ellieView.frame)
            snapshot.image = ellieView.image
            snapshot.contentMode = .scaleAspectFit
            snapshot.layer.zPosition = 7000
            
            boardContainer.addSubview(snapshot)
            snapshots.append(snapshot)
            
            ellieView.isHidden = true
        }
         flashDiabloRows()
        UIView.animate(withDuration: 0.10, animations: {
            snapshots.forEach {
                $0.transform = CGAffineTransform(scaleX: 1.15, y: 1.15)
            }
        }) { _ in
            
            for (index, snapshot) in snapshots.enumerated() {
                let dx = CGFloat.random(in: -70...70)
                let dy = CGFloat.random(in: -70 ... 20)
                let rotation = CGFloat.random(in: -2.2...2.2)
                
                UIView.animateKeyframes(
                    withDuration: 0.75,
                    delay: 0.025 * Double(index),
                    options: [.calculationModeCubic]
                ) {
                    UIView.addKeyframe(withRelativeStartTime: 0.0, relativeDuration: 0.32) {
                        snapshot.transform = CGAffineTransform(scaleX: 1.28, y: 1.28)
                        snapshot.alpha = 1.0
                    }
                    
                    UIView.addKeyframe(withRelativeStartTime: 0.32, relativeDuration: 0.78) {
                        snapshot.center = CGPoint(
                            x: snapshot.center.x + dx,
                            y: snapshot.center.y + dy
                        )
                        snapshot.transform = CGAffineTransform(rotationAngle: rotation)
                            .scaledBy(x: 0.15, y: 0.15)
                        snapshot.alpha = 0.0
                    }
                } completion: { _ in
                    if let image = snapshot.image {
                        self.spawnDiabloFragments(from: snapshot.frame, image: image)
                    }
                    snapshot.removeFromSuperview()
                }
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.58) {
                completion()
            }
        }
    }
    
    private func flashDiabloRows() {
        guard case .diablo(let rows) = model.levelInfo.mode else { return }
        
        let rowUp = rows / 10
        let rowDown = rows % 10
 
        for row in rowUp..<rowDown {
            let firstCell = cellViews[row].first!
            let lastCell = cellViews[row].last!
            
            let rowRect = firstCell.frame.union(lastCell.frame).insetBy(dx: -2, dy: -2)
            
            let flashView = UIView(frame: rowRect)
            flashView.backgroundColor = UIColor.red.withAlphaComponent(0.22)
            flashView.layer.cornerRadius = 14
            flashView.layer.cornerCurve = .continuous
            flashView.alpha = 0.0
            flashView.layer.zPosition = 6500
            
            boardContainer.addSubview(flashView)
            
            UIView.animate(withDuration: 0.12, animations: {
                flashView.alpha = 1.0
            }) { _ in
                UIView.animate(withDuration: 0.22, animations: {
                    flashView.alpha = 0.0
                }, completion: { _ in
                    flashView.removeFromSuperview()
                })
            }
        }
    }
    
    private func spawnDiabloFragments(from frame: CGRect, image: UIImage) {
        let center = CGPoint(x: frame.midX, y: frame.midY)
        
        for _ in 0..<8 {
            let size = CGFloat.random(in: 8...16)
            let fragment = UIImageView(image: image)
            fragment.frame = CGRect(x: 0, y: 0, width: size, height: size)
            fragment.center = center
            fragment.contentMode = .scaleAspectFit
            fragment.layer.zPosition = 6990
            boardContainer.addSubview(fragment)
            
            let dx = CGFloat.random(in: -55...55)
            let dy = CGFloat.random(in: -80 ... -20)
            let rotation = CGFloat.random(in: -2.2...2.2)
            
            UIView.animateKeyframes(withDuration: 0.5, delay: 0, options: [.calculationModeCubic]) {
                UIView.addKeyframe(withRelativeStartTime: 0.0, relativeDuration: 0.2) {
                    fragment.alpha = 1.0
                    fragment.transform = .identity
                }
                
                UIView.addKeyframe(withRelativeStartTime: 0.2, relativeDuration: 0.8) {
                    fragment.center = CGPoint(x: center.x + dx, y: center.y + dy)
                    fragment.alpha = 0.0
                    fragment.transform = CGAffineTransform(rotationAngle: rotation)
                        .scaledBy(x: 0.2, y: 0.2)
                }
            } completion: { _ in
                fragment.removeFromSuperview()
            }
        }
    }
    
    private func spawnEllieFragments(from sourceView: UIImageView, color: EllieColor, in hostView: UIView) {
        let count = 14
        let baseColor = UIColor.systemRed
        
        let sourceFrame = sourceView.frame
        
        for i in 0..<count {
            let size = CGFloat.random(in: 6...12)
            let fragment = UIView(frame: CGRect(x: 0, y: 0, width: size, height: size))
            fragment.center = CGPoint(
                x: sourceFrame.midX + CGFloat.random(in: -10...10),
                y: sourceFrame.midY + CGFloat.random(in: -10...10)
            )
            fragment.backgroundColor = baseColor
            fragment.layer.cornerRadius = size * 0.28
            fragment.layer.shadowColor = baseColor.cgColor
            fragment.layer.shadowOpacity = 0.35
            fragment.layer.shadowRadius = 3
            fragment.layer.shadowOffset = .zero
            fragment.isUserInteractionEnabled = false
            
            hostView.addSubview(fragment)
            
            let angle = (CGFloat(i) / CGFloat(count)) * (.pi * 2) + CGFloat.random(in: -0.2...0.2)
            let distance = CGFloat.random(in: 25...65)
            let dx = cos(angle) * distance
            let dy = sin(angle) * distance
            
            let gravityDrop = CGFloat.random(in: 28...60)
            let rotate = CGFloat.random(in: -1.8...1.8)
            
            UIView.animateKeyframes(withDuration: 0.52, delay: 0, options: [.calculationModeCubic]) {
                UIView.addKeyframe(withRelativeStartTime: 0.0, relativeDuration: 0.55) {
                    fragment.center = CGPoint(
                        x: fragment.center.x + dx,
                        y: fragment.center.y + dy * 0.45
                    )
                    fragment.transform = CGAffineTransform(rotationAngle: rotate).scaledBy(x: 0.92, y: 0.92)
                }
                
                UIView.addKeyframe(withRelativeStartTime: 0.55, relativeDuration: 0.45) {
                    fragment.center = CGPoint(
                        x: fragment.center.x,
                        y: fragment.center.y + gravityDrop
                    )
                    fragment.transform = CGAffineTransform(rotationAngle: rotate * 1.4).scaledBy(x: 0.18, y: 0.18)
                    fragment.alpha = 0.0
                }
            } completion: { _ in
                fragment.removeFromSuperview()
            }
        }
    }
    
    
    private func playMergeSound() {
        let c = model.mergeChainCount
        if c>2 {
            SoundManager.shared.play(.merge_3)
        } else if c==2 {
            SoundManager.shared.play(.merge_2)
        } else {
            SoundManager.shared.play(.merge_1)
        }
        if model.isSingle() && c>=7 {
            SoundManager.shared.play(.pot_2)
        }
    }
    
    
    private func completeDragMove(
        draggedImageView: UIImageView,
        from: BoardPosition,
        to: BoardPosition,
        piece: ElliePiece
    ) {
        let targetCell = cellViews[to.row][to.col]
        let targetCellFrame = targetCell.frame.insetBy(dx: 4, dy: 4)
        
        let targetEllieView = ellieViews[to.row][to.col]
        
        var targetSnapshot: UIImageView?
        if let targetEllieView {
            let snapshot = UIImageView(frame: targetEllieView.frame)
            snapshot.image = targetEllieView.image
            snapshot.contentMode = .scaleAspectFit
            snapshot.layer.zPosition = 4900
            boardContainer.addSubview(snapshot)
            targetSnapshot = snapshot
            
            targetEllieView.isHidden = true
        }
        
        UIView.animate(withDuration: 0.20, animations: {
            draggedImageView.frame = targetCellFrame
            draggedImageView.transform = CGAffineTransform(scaleX: 1.08, y: 1.08)
            targetSnapshot?.transform = CGAffineTransform(scaleX: 1.10, y: 1.10)
        }, completion: { _ in
            
            let oldScore = self.model.score
            let oldDropRow = self.model.dropRow
            let wasLastMove = self.model.isLastMove
            
            let result = self.model.performMove(from: from, to: to)
            
            switch result {
            case .invalid:
                targetSnapshot?.removeFromSuperview()
                targetEllieView?.isHidden = false
                self.cancelDrag(draggedImageView: draggedImageView, sourcePosition: from)
                
            case .movedToEmpty:
                targetSnapshot?.removeFromSuperview()
                SoundManager.shared.play(.drop)
                if wasLastMove {
                    // Last move: ellie must disappear, no drop, no render of target ellie
                    UIView.animate(withDuration: 0.14, animations: {
                        draggedImageView.frame = targetCellFrame
                        draggedImageView.transform = CGAffineTransform(scaleX: 0.82, y: 0.82)
                    }, completion: { _ in
                        self.spawnEllieFragments(
                            from: draggedImageView,
                            color: piece.color,
                            in: self.boardContainer
                        )
                        draggedImageView.removeFromSuperview()
                        
                        self.resetDragState()
                        self.renderBoard()
                        self.renderTexts()
                        self.renderCombo()
                        self.renderDropRowVisibility()
                        self.renderBrushButton()
                        self.checkGameStateAfterMove()
                    })
                } else {
                    draggedImageView.removeFromSuperview()
                    
                    self.resetDragState()
                    self.renderBoard()
                    self.renderTexts()
                    self.renderCombo()
                    self.renderDropRowVisibility()
                    self.renderBrushButton()
                    
                    self.maybeShowDiabloWarning()
                    self.checkGameStateAfterMove()
                }
            case .merged(
                let scoreDelta,
                let droppedPiece,
                let droppedPosition,
                let bonusLifeAwarded,
                let removedSinglePosition,
                let extraDroppedPiece,
                let extraDroppedPosition,
                let superBonusLivesAwarded,
                let superBonusHunterPosition,
                let dropRowAfterFirstDrop
            ):
                let newScore = oldScore + scoreDelta
                
                self.playMergeAnimation(
                    movingView: draggedImageView,
                    targetView: targetSnapshot,
                    targetPosition: to,
                    pieceColor: piece.color,
                    scoreDelta: scoreDelta,
                    oldScore: oldScore,
                    newScore: newScore,
                    oldDropRow: oldDropRow,
                    droppedPiece: droppedPiece,
                    droppedPosition: droppedPosition,
                    bonusLifeAwarded: bonusLifeAwarded,
                    removedSinglePosition: removedSinglePosition,
                    extraDroppedPiece: extraDroppedPiece,
                    extraDroppedPosition: extraDroppedPosition,
                    superBonusLivesAwarded: superBonusLivesAwarded,
                    superBonusHunterPosition: superBonusHunterPosition,
                    dropRowAfterFirstDrop: dropRowAfterFirstDrop
                )
            }
        })
    }
    
    private func flashWholeScreen() {
        let flash = UIView(frame: view.bounds)
        flash.backgroundColor = UIColor.white.withAlphaComponent(0.0)
        flash.isUserInteractionEnabled = false
        flash.layer.zPosition = 1100
        
        view.addSubview(flash)
        
        UIView.animate(withDuration: 0.08, animations: {
            flash.backgroundColor = UIColor.white.withAlphaComponent(0.22)
        }, completion: { _ in
            UIView.animate(withDuration: 0.16, animations: {
                flash.alpha = 0.0
            }, completion: { _ in
                flash.removeFromSuperview()
            })
        })
    }
    
    private func spawnScreenStarCelebration() {
        let starCount = 24
        
        for _ in 0..<starCount {
            let size = CGFloat.random(in: 18...34)
            let star = UIImageView(image: UIImage(named: "star"))
            star.frame = CGRect(x: 0, y: 0, width: size, height: size)
            
            let startX = CGFloat.random(in: 20...(view.bounds.width - 20))
            let startY = CGFloat.random(in: 40...180)
            star.center = CGPoint(x: startX, y: startY)
            
            star.alpha = 0.0
            star.transform = CGAffineTransform(scaleX: 0.2, y: 0.2)
            star.layer.zPosition = 1200
            
            view.addSubview(star)
            
            let dx = CGFloat.random(in: -120...120)
            let up = CGFloat.random(in: -80 ... -20)
            let gravityDrop = CGFloat.random(in: 160...280)
            let rotate = CGFloat.random(in: -2.4...2.4)
            
            UIView.animateKeyframes(withDuration: 1.0, delay: 0, options: [.calculationModeCubic]) {
                UIView.addKeyframe(withRelativeStartTime: 0.0, relativeDuration: 0.18) {
                    star.alpha = 1.0
                    star.transform = CGAffineTransform(scaleX: 1.0, y: 1.0)
                }
                
                UIView.addKeyframe(withRelativeStartTime: 0.18, relativeDuration: 0.32) {
                    star.center = CGPoint(x: startX + dx * 0.55, y: startY + up)
                    star.transform = CGAffineTransform(rotationAngle: rotate * 0.5).scaledBy(x: 1.15, y: 1.15)
                }
                
                UIView.addKeyframe(withRelativeStartTime: 0.50, relativeDuration: 0.50) {
                    star.center = CGPoint(x: startX + dx, y: startY + gravityDrop)
                    star.alpha = 0.0
                    star.transform = CGAffineTransform(rotationAngle: rotate).scaledBy(x: 0.35, y: 0.35)
                }
            } completion: { _ in
                star.removeFromSuperview()
            }
        }
    }
    
    private func animateDoubleDropSequence(
        firstOldDropRow: [ElliePiece],
        dropRowAfterFirstDrop: [ElliePiece]?,
        firstDroppedPiece: ElliePiece?,
        firstDroppedPosition: BoardPosition?,
        secondDroppedPiece: ElliePiece?,
        secondDroppedPosition: BoardPosition?,
        completion: @escaping () -> Void
    ) {
        let celebrationDelay: TimeInterval = 0.65
        
        DispatchQueue.main.asyncAfter(deadline: .now() + celebrationDelay) {
            self.animateDropSequence(
                oldDropRow: firstOldDropRow,
                droppedPiece: firstDroppedPiece,
                droppedPosition: firstDroppedPosition,
                resultingDropRow: dropRowAfterFirstDrop ?? self.model.dropRow, fast: true
            ) {
                self.animateDropSequence(
                    oldDropRow: dropRowAfterFirstDrop ?? self.model.dropRow,
                    droppedPiece: secondDroppedPiece,
                    droppedPosition: secondDroppedPosition,
                    resultingDropRow: self.model.dropRow, fast: false
                ) {
                    self.pendingDropPositions.removeAll()
 //                   self.renderBoard()
                    self.renderDropRowVisibility()
                    self.renderCombo()
                    completion()
                }
            }
        }
    }
    
    private func spawnStarBurst(
        from point: CGPoint,
        count: Int = 14
    ) {
        for _ in 0..<count {
            let size = CGFloat.random(in: 24...32)
            let star = UIImageView(image: UIImage(named: "star"))
            star.frame = CGRect(x: 0, y: 0, width: size, height: size)
            star.center = point
            star.contentMode = .scaleAspectFit
            star.alpha = 1.0
            star.layer.zPosition = 5200
            
            view.addSubview(star)
            
            let dx = CGFloat.random(in: -90...90)
            let initialUp = CGFloat.random(in: -120 ... -50)
            let gravityDown = CGFloat.random(in: 90...180)
            let rotation = CGFloat.random(in: -2.4...2.4)
            let scale = CGFloat.random(in: 0.4...0.75)
            
            UIView.animateKeyframes(
                withDuration: 0.75,
                delay: Double.random(in: 0...0.04),
                options: [.calculationModeCubic]
            ) {
                // стартовый резкий вылет
                UIView.addKeyframe(withRelativeStartTime: 0.0, relativeDuration: 0.28) {
                    star.center = CGPoint(
                        x: point.x + dx * 0.55,
                        y: point.y + initialUp
                    )
                    star.transform = CGAffineTransform(rotationAngle: rotation * 0.35)
                        .scaledBy(x: 1.05, y: 1.05)
                    star.alpha = 1.0
                }
                
                // падение вниз с "гравитацией"
                UIView.addKeyframe(withRelativeStartTime: 0.28, relativeDuration: 0.72) {
                    star.center = CGPoint(
                        x: point.x + dx,
                        y: point.y + gravityDown
                    )
                    star.transform = CGAffineTransform(rotationAngle: rotation)
                        .scaledBy(x: scale, y: scale)
                    star.alpha = 0.1
                }
            } completion: { _ in
                star.removeFromSuperview()
            }
        }
    }
    
    private func playMergeAnimation(
        movingView: UIImageView,
        targetView: UIImageView?,
        targetPosition: BoardPosition,
        pieceColor: EllieColor,
        scoreDelta: Int,
        oldScore: Int,
        newScore: Int,
        oldDropRow: [ElliePiece],
        droppedPiece: ElliePiece?,
        droppedPosition: BoardPosition?,
        bonusLifeAwarded: Bool,
        removedSinglePosition: BoardPosition?,
        extraDroppedPiece: ElliePiece?,
        extraDroppedPosition: BoardPosition?,
        superBonusLivesAwarded: Int,
        superBonusHunterPosition: BoardPosition?,
        dropRowAfterFirstDrop: [ElliePiece]?
    ) {
        let targetCell = cellViews[targetPosition.row][targetPosition.col]
        
        let mergePoint: CGPoint
        if let targetView {
            mergePoint = targetView.center
        } else {
            let targetFrame = targetCell.convert(targetCell.bounds, to: boardContainer)
            mergePoint = CGPoint(x: targetFrame.midX, y: targetFrame.midY)
        }
        playMergeSound()
        
        var singleSnapshot: UIImageView?
        var singlePoint: CGPoint?
        
        if bonusLifeAwarded, let removedSinglePosition {
            let singleEllieView = ellieViews[removedSinglePosition.row][removedSinglePosition.col]
            let singleFrame: CGRect
            
            SoundManager.shared.play(.bonus)
            
            
            if let singleEllieView {
                singleFrame = singleEllieView.frame
                singleEllieView.isHidden = true
            } else {
                let cell = cellViews[removedSinglePosition.row][removedSinglePosition.col]
                singleFrame = cell.frame.insetBy(dx: 4, dy: 4)
            }
            
            let snapshot = UIImageView(frame: singleFrame)
            snapshot.image = UIImage(named: pieceColor.imageName)
            snapshot.contentMode = .scaleAspectFit
            snapshot.layer.zPosition = 4900
            
            boardContainer.addSubview(snapshot)
            singleSnapshot = snapshot
            singlePoint = CGPoint(x: singleFrame.midX, y: singleFrame.midY)
        }
        
        UIView.animate(withDuration: 0.14, delay: 0, options: [.curveEaseInOut], animations: {
            movingView.center = mergePoint
            movingView.transform = CGAffineTransform(scaleX: 0.70, y: 0.70)
            
            // target не двигаем! только чуть увеличим
            targetView?.transform = CGAffineTransform(scaleX: 1.10, y: 1.10)
        }, completion: { _ in
            
            // Короткий "схлоп" в точке merge
            UIView.animate(withDuration: 0.08, animations: {
                movingView.alpha = 0.0
                movingView.transform = CGAffineTransform(scaleX: 0.20, y: 0.20)
                
                targetView?.transform = CGAffineTransform(scaleX: 1.22, y: 1.22)
            }, completion: { _ in
                
                self.spawnEllieFragments(
                    from: movingView,
                    color: pieceColor,
                    in: self.boardContainer
                )
                
                // Звёздный burst из точки merge
                let mergePointInView = self.boardContainer.convert(mergePoint, to: self.view)
                self.spawnStarBurst(from: mergePointInView)
                
                movingView.removeFromSuperview()
                targetView?.removeFromSuperview()
                
                if let singleSnapshot, let singlePoint {
                    UIView.animate(withDuration: 0.10, animations: {
                        singleSnapshot.transform = CGAffineTransform(scaleX: 1.28, y: 1.28)
                        singleSnapshot.alpha = 0.0
                    }, completion: { _ in
                        self.spawnEllieFragments(
                            from: singleSnapshot,
                            color: pieceColor,
                            in: self.boardContainer
                        )
                        singleSnapshot.removeFromSuperview()
                        self.renderBoard()
                    })
                    
                    let bubble = FloatingBubbleView()
                    
                    bubble.configure(
                        text: "+1", numColor: pieceColor.rawValue,
                        bubbleImage: UIImage(named: "bubble")
                    )
                    bubble.show(
                        in: self.view,
                        from: self.boardContainer.convert(singlePoint, to: self.view),
                        style: .flyTo(target: self.brushButton, in: self.view)
                    )
                    
                    self.animateLivesChange()
                    self.flashWholeScreen()
                    self.spawnScreenStarCelebration()
                }
                
                self.resetDragState()
                
                if let droppedPosition {
                    self.pendingDropPositions.insert(droppedPosition)
                }
                if let extraDroppedPosition {
                    self.pendingDropPositions.insert(extraDroppedPosition)
                }
                
                self.renderBoard()
                self.renderTexts()
                self.renderCombo()
                self.renderDropRowVisibility()
                self.renderBrushButton()
                
                self.animateMergePulse(on: targetCell)
                
                let scoreBubble = FloatingBubbleView()
                scoreBubble.configure(
                    text: "+\(scoreDelta)",
                    numColor: pieceColor.rawValue,
                    bubbleImage: UIImage(named: "bubble"),
                    font: AppFont.title(22)
                )
                scoreBubble.show(
                    in: self.view,
                    from: mergePointInView,
                    style: .flyTo(target: self.scoreBar, in: self.view)
                )
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
                    self.animateScoreChange(from: oldScore, to: newScore)
                }
                
                if superBonusLivesAwarded > 0 {
                    self.animateLivesChange()
                    self.flashWholeScreen()
                    self.spawnScreenStarCelebration()
                    
                    if let hunterPosition = superBonusHunterPosition {
                        let hunterCell = self.cellViews[hunterPosition.row][hunterPosition.col]
                        let hunterPointInBoard = CGPoint(
                            x: hunterCell.frame.midX,
                            y: hunterCell.frame.midY
                        )
                        
                        let bonusBubble = FloatingBubbleView()
                        bonusBubble.configure(
                            text: "+\(superBonusLivesAwarded)",
                            numColor: 5,
                            bubbleImage: UIImage(named: "bubble"),
                            font: AppFont.title(22)
                        )
                        bonusBubble.show(
                            in: self.view,
                            from: self.boardContainer.convert(hunterPointInBoard, to: self.view),
                            style: .flyTo(target: self.brushButton, in: self.view)
                        )
                    }
                }
                
                if bonusLifeAwarded {
                    if droppedPiece != nil || extraDroppedPiece != nil {
                        self.animateDoubleDropSequence(
                            firstOldDropRow: oldDropRow,
                            dropRowAfterFirstDrop: dropRowAfterFirstDrop,
                            firstDroppedPiece: droppedPiece,
                            firstDroppedPosition: droppedPosition,
                            secondDroppedPiece: extraDroppedPiece,
                            secondDroppedPosition: extraDroppedPosition
                        ) {
                            self.maybeShowDiabloWarning()
                            self.checkGameStateAfterMove()
                        }
                    } else {
                        let celebrationDelay: TimeInterval = 0.65
                        DispatchQueue.main.asyncAfter(deadline: .now() + celebrationDelay) {
                            self.maybeShowDiabloWarning()
                            self.checkGameStateAfterMove()
                        }
                    }
                } else {
                    if droppedPiece != nil {
                        if superBonusLivesAwarded>0 {
                            SoundManager.shared.play(.pot)
                        }
                        
                        self.animateDropSequence(
                            oldDropRow: oldDropRow,
                            droppedPiece: droppedPiece,
                            droppedPosition: droppedPosition,
                            resultingDropRow: self.model.dropRow, fast: false
                        ) {
                            self.maybeShowDiabloWarning()
                            self.checkGameStateAfterMove()
                        }
                    } else {
                        self.maybeShowDiabloWarning()
                        self.checkGameStateAfterMove()
                    }
                }
            })
        })
    }
     
    private func animateLivesChange() {
        brushButton.text = model.lives>1 ? "\(model.lives)" : ""
        UIView.animate(withDuration: 0.36,
                       delay:0.9,
                       animations: {
            self.brushButton.transform = CGAffineTransform(scaleX: 1.32, y: 1.25)
        }, completion: { _ in
            UIView.animate(withDuration: 0.12) {
                self.brushButton.transform = .identity
            }
        })
    }
    
    private func animateMergePulse(on targetCell: BoardCellView) {
        let cellFrame = targetCell.convert(targetCell.bounds, to: view)
        
        let pulseView = UIView(frame: cellFrame.insetBy(dx: 6, dy: 6))
        pulseView.backgroundColor = UIColor.white.withAlphaComponent(0.14)
        pulseView.layer.cornerRadius = 12
        pulseView.layer.cornerCurve = .continuous
        pulseView.alpha = 0.0
        pulseView.layer.zPosition = 1400
        pulseView.isUserInteractionEnabled = false
        
        view.addSubview(pulseView)
        
        UIView.animate(withDuration: 0.12, animations: {
            pulseView.alpha = 1.0
            pulseView.transform = CGAffineTransform(scaleX: 1.10, y: 1.10)
        }, completion: { _ in
            UIView.animate(withDuration: 0.18, animations: {
                pulseView.alpha = 0.0
                pulseView.transform = CGAffineTransform(scaleX: 0.92, y: 0.92)
            }, completion: { _ in
                pulseView.removeFromSuperview()
            })
        })
    }
    
    private func animateDropSequence(
        oldDropRow: [ElliePiece],
        droppedPiece: ElliePiece?,
        droppedPosition: BoardPosition?,
        resultingDropRow: [ElliePiece],
        fast: Bool,
        completion: @escaping () -> Void
    ) {
        guard
            let droppedPiece,
            let droppedPosition
        else {
            dropRowView.configure(with: resultingDropRow)
            renderDropRowVisibility()
            completion()
            return
        }
        
        pendingDropPositions.insert(droppedPosition)
        renderBoard()
        SoundManager.shared.play(.drop)
        
        
        dropRowView.configure(with: oldDropRow)
        dropRowView.layoutIfNeeded()
        view.layoutIfNeeded()
        
        var oldFrames: [CGRect] = []
        for i in 0..<oldDropRow.count {
            if let frame = dropRowView.frameForItem(at: i, in: view) {
                oldFrames.append(frame)
            }
        }
        
        guard oldFrames.count == oldDropRow.count else {
            dropRowView.configure(with: resultingDropRow)
            pendingDropPositions.remove(droppedPosition)
            renderBoard()
            renderDropRowVisibility()
            completion()
            return
        }
        
        let targetCell = cellViews[droppedPosition.row][droppedPosition.col]
        let targetFrame = targetCell.convert(targetCell.bounds, to: view).insetBy(dx: 8, dy: 8)
        
        let flyingToBoard = UIImageView(frame: oldFrames[0])
        flyingToBoard.image = UIImage(named: droppedPiece.color.imageName)
        flyingToBoard.contentMode = .scaleAspectFit
        flyingToBoard.layer.zPosition = 3000
        view.addSubview(flyingToBoard)
        
        var shiftSnapshots: [UIImageView] = []
        
        if oldDropRow.count > 1 {
            for i in 1..<oldDropRow.count {
                let snapshot = UIImageView(frame: oldFrames[i])
                snapshot.image = UIImage(named: oldDropRow[i].color.imageName)
                snapshot.contentMode = .scaleAspectFit
                snapshot.layer.zPosition = 2990
                view.addSubview(snapshot)
                shiftSnapshots.append(snapshot)
            }
        }
        
        let incomingImage = UIImageView()
        incomingImage.contentMode = .scaleAspectFit
        incomingImage.layer.zPosition = 2980
        incomingImage.alpha = 0.0
        
        if let newLast = resultingDropRow.last,
           let lastFrame = oldFrames.last {
            incomingImage.image = UIImage(named: newLast.color.imageName)
            incomingImage.frame = lastFrame.offsetBy(dx: view.bounds.width - lastFrame.minX + 20, dy: 0)
            view.addSubview(incomingImage)
        }
        
        dropRowView.hideAllItems()
        
        let d1 = fast ? 0.18 : 0.54
        let d2 = fast ? 0.12 : 0.34
        
        UIView.animate(
            withDuration: d1,
            delay: 0,
            usingSpringWithDamping: 0.62,
            initialSpringVelocity: 2.2,
            options: [.curveEaseIn],
            animations: {
                flyingToBoard.frame = targetFrame
            },
            completion: { _ in
                
                UIView.animate(
                    withDuration: d2,
                    delay: 0,
                    options: [.curveEaseIn]
                ) {
                    for (index, snapshot) in shiftSnapshots.enumerated() {
                        snapshot.frame = oldFrames[index]
                    }
                    
                    if let lastFrame = oldFrames.last {
                        incomingImage.alpha = 1.0
                        incomingImage.frame = lastFrame
                    }
                } completion: { _ in
                    flyingToBoard.removeFromSuperview()
                    shiftSnapshots.forEach { $0.removeFromSuperview() }
                    incomingImage.removeFromSuperview()
                    
                    self.dropRowView.configure(with: resultingDropRow)
                    
                    self.pendingDropPositions.remove(droppedPosition)
                    self.renderDropped(droppedPosition)
                    self.renderDropRowVisibility()
                    completion()
                }
            }
        )
    }
     
    private func resetDragState() {
        draggedImageView?.removeFromSuperview()
        draggedImageView = nil
        draggedPiece = nil
        dragSourcePosition = nil
        dragTouchOffset = .zero
        possibleMovePositions.removeAll()
    }
    
    private func levelCompleteIconName(lostElliesCount: Int) -> String {
        lostElliesCount == 0 ? "complete_good" : "complete_lost"
    }
    
    private func levelCompletionMessage(lostElliesCount: Int) -> String {
        if lostElliesCount == 0 {
            return "You saved all ellies"
        } else if lostElliesCount == 1 {
            return "You lost 1 ellie"
        } else {
            return "You lost \(lostElliesCount) ellies"
        }
    }
    
    private func saveLocalBestScore(_ score: Int) {
        let current = UserManager.shared.localBestScore
        if score > current {
            UserManager.shared.localBestScore = score
        }
    }
     
    private func checkGameOver() {
        guard model.isGameOver else { return }
        
        SoundManager.shared.play(.end)
  
        let stats = GameOverStats(
            score: model.score,
            bonuses: model.bonuses,
            levelsPassed: max(0, model.levelInfo.number - 1)
        )
        
        saveLocalBestScore(model.score)
        
        ScoreService.shared.saveResult(
            userId: UserManager.shared.userId,
            score: stats.score,
            bonuses: stats.bonuses,
            stars: stats.starRate,
            passedLevels: stats.levelsPassed
        ) { result in
            switch result {
            case .success:
                UserManager.shared.refreshFromServer()
            case .failure(let error):
                print("save_score failed:", error.localizedDescription)
            }
        }

        ContinueGameStorage.shared.clear()
        
        let overlay = GameOverOverlayView()
        overlay.show(
            in: view,
            stats: stats,
            animatedBackgroundView: boardContainer
        ) {
            self.onExit?()
        }
    }
    
    
    private func checkGameStateAfterMove() {
        if model.isGameOver {
            checkGameOver()
        } else {
            checkLevelEnd()
        }
    }
    
    private var didShowDiabloWarning = false
    
    
    private func maybeShowDiabloWarning() {
        guard !didShowDiabloWarning else { return }
        guard case .diablo = model.levelInfo.mode else { return }
        guard model.movesLeft == 2 else { return }
        
        didShowDiabloWarning = true
        brushButton.isHidden = true
        let overlay = GameMessageOverlayView()
        overlay.show(
            in: view,
            iconName: "warning",
            title: "danger",
            message: "Ellies on red cells are in danger.\nMove them down before the level ends",
            good: false, animatedBackgroundView: boardContainer
        ) {
            self.renderBrushButton()
        }
    }
    
    
    private func checkLevelEnd() {
        guard model.movesLeft <= 0 else { return }
        
        let diabloPositions = model.diabloPositionsToClear()
        let lostElliesThisLevel = model.lostElliesThisLevel
        
        let finishLevelFlow = {
            _ = self.model.applyLevelCompletionRewards()
            
            self.renderTexts()
            self.renderCombo()
            self.saveLocalBestScore(self.model.score)
           
            self.renderDropRowVisibility()
            self.renderBrushButton()
            self.brushButton.isHidden = true
            
            let nextLevel = self.model.levelInfo.number + 1
            let session = self.model.makeSession()
            
             let savedState = self.model.makeSavedGameState(nextLevelNumber: nextLevel)
            ContinueGameStorage.shared.save(savedState)
            
            let good = lostElliesThisLevel == 0
            let overlay = GameMessageOverlayView()
            overlay.show(
                in: self.view,
                iconName:  good ? "complete_good" : "complete_lost",
                title: "LEVEL COMPLETE",
                message: self.levelCompletionMessage(lostElliesCount: lostElliesThisLevel),
                good: good, animatedBackgroundView: self.boardContainer
            ) {
                self.onLevelCompleted?(nextLevel, session)
            }
        }
        
        if case .diablo = model.levelInfo.mode, !diabloPositions.isEmpty {
            animateDiabloRowClear(positionsToClear: diabloPositions) {
                SoundManager.shared.play(.shift)
                self.model.applyDiabloClear(at: diabloPositions)
                self.renderBoard()
                finishLevelFlow()
            }
        } else {
            finishLevelFlow()
        }
    }
    
}

