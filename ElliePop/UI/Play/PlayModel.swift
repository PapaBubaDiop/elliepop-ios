//
//  PlayModel.swift
//  ElliePop
//
//  Created by Vadim Bashurov on 24.03.2026.
//


enum EllieColor: Int, CaseIterable {
    case e1 = 1
    case e2 = 2
    case e3 = 3
    case e4 = 4
    case coin = 5
 
    var imageName: String {
        switch self {
        case .e1: return "e_1"
        case .e2: return "e_2"
        case .e3: return "e_3"
        case .e4: return "e_4"
        case .coin: return "crown"
        }
    }
    
   }

struct BoardPosition: Equatable, Hashable {
    let row: Int
    let col: Int
}

struct ElliePiece: Equatable {
    let color: EllieColor
}



private struct SuperBonusInfo {
    let hunterPosition: BoardPosition
    let freeCellsCount: Int
}


import UIKit

enum MoveResult {
    case invalid
    
    case movedToEmpty(
        droppedPiece: ElliePiece?,
        droppedPosition: BoardPosition?
    )
    
    case merged(
        scoreDelta: Int,
        droppedPiece: ElliePiece?,
        droppedPosition: BoardPosition?,
        bonusLifeAwarded: Bool,
        removedSinglePosition: BoardPosition?,
        extraDroppedPiece: ElliePiece?,
        extraDroppedPosition: BoardPosition?,
        superBonusLivesAwarded: Int,
        superBonusHunterPosition: BoardPosition?,
        dropRowAfterFirstDrop: [ElliePiece]?
    )
}

final class PlayModel {
    
    // MARK: - Constants
    
    static let size = 5
    static let dropRowCount = 5
    
    // MARK: - Public State
    
    let levelInfo: LevelInfo
    
    private(set) var board: [[ElliePiece?]]
    private(set) var dropRow: [ElliePiece]
    
    private(set) var score: Int
    private(set) var bonuses: Int
    private(set) var lives: Int
    private(set) var movesLeft: Int
    
    private(set) var lastMergedColor: EllieColor?
    private(set) var mergeChainCount: Int
    
    var lostElliesThisLevel = 0
    
    var isGameOver: Bool {
        lives <= 0 && !hasAnyPossibleMoves()
    }
    var golds: Int {
        goldCountOnBoard()
    }
 
  
    
    // MARK: - Init
    
    init(levelInfo: LevelInfo, session: GameSession) {
        self.levelInfo = levelInfo
        self.board = session.board
        self.dropRow = []
        self.score = session.score
        self.bonuses = session.bonuses
        self.lives = session.lives
        self.lastMergedColor = session.lastMergedColor
        self.mergeChainCount = session.mergeChainCount
        
        self.movesLeft = levelInfo.moves
        
        setupDropRow()
    }
    
    // MARK: - Computed
    
    var isLastMove: Bool {
        movesLeft == 1
    }
   
    private var availableColors: [EllieColor] {
        Array(EllieColor.allCases.prefix(levelInfo.colorsCount))
    }
    
    func isSingle() -> Bool {
        if case .single = levelInfo.mode {
            return true
        }
        return false
    }

    
    // MARK: - Session
    
    func makeSession() -> GameSession {
        GameSession(
            score: score,
            bonuses: bonuses,
            lives: lives,
            board: board,
            lastMergedColor: lastMergedColor,
            mergeChainCount: mergeChainCount
        )
    }
    
    // MARK: - External Helpers
    
    func piece(at position: BoardPosition) -> ElliePiece? {
        guard isInside(position) else { return nil }
        return board[position.row][position.col]
    }
    
    func possibleMoves(from: BoardPosition) -> [BoardPosition] {
        guard isInside(from), piece(at: from) != nil else { return [] }
        
        let candidates = [
            BoardPosition(row: from.row - 2, col: from.col - 1),
            BoardPosition(row: from.row - 2, col: from.col + 1),
            BoardPosition(row: from.row - 1, col: from.col - 2),
            BoardPosition(row: from.row - 1, col: from.col + 2),
            BoardPosition(row: from.row + 1, col: from.col - 2),
            BoardPosition(row: from.row + 1, col: from.col + 2),
            BoardPosition(row: from.row + 2, col: from.col - 1),
            BoardPosition(row: from.row + 2, col: from.col + 1)
        ]
        
        return candidates.filter { canMove(from: from, to: $0) }
    }
    
    func canMove(from: BoardPosition, to: BoardPosition) -> Bool {
        guard isInside(from), isInside(to) else { return false }
        guard from != to else { return false }
        guard let source = piece(at: from) else { return false }
        guard isKnightMove(from: from, to: to) else { return false }
        
        let target = piece(at: to)
        
        if target == nil || isSingle() {
            return lives > 0
        }
        
        if let target, target.color == source.color {
            return true
        }
        
        return false
    }
    
    
  
    
    func hasAnyPossibleMoves() -> Bool {
        if isSingle() {
            return false
        }
        for row in 0..<Self.size {
            for col in 0..<Self.size {
                let from = BoardPosition(row: row, col: col)
                guard piece(at: from) != nil else { continue }
                
                if !possibleMoves(from: from).isEmpty {
                    return true
                }
            }
        }
        return false
    }

     
    func elliesCountOnBoard() -> Int {
        var count = 0
        for row in 0..<Self.size {
            for col in 0..<Self.size {
                if board[row][col] != nil {
                    count += 1
                }
            }
        }
        return count
    }
    
    
    func goldCountOnBoard() -> Int {
        var count = 0
        for row in 0..<Self.size {
            for col in 0..<Self.size {
                if board[row][col]?.color == .coin {
                    count += 1
                }
            }
        }
        return count
    }
 
    
    func shouldStartNextLevelInSingleMode() -> Bool {
        elliesCountOnBoard() <= 1
    }
    
    func consumeLifeForBrush() {
        guard lives > 0 else { return }
        lives -= 1
    }
    
    func makeBrushResultBoard() -> ([[ElliePiece?]], EllieColor?) {
        guard !availableColors.isEmpty else { return (board, nil) }
        
        let newColor = availableColors.randomElement() ?? .e1
        var newBoard = board
        
        if !isSingle() {
            for row in 0..<Self.size {
                for col in 0..<Self.size {
                    if newBoard[row][col] != nil {
                        newBoard[row][col] = ElliePiece(color: newColor)
                    }
                }
            }
        }
        
        // shift down by one where possible
        for col in 0..<Self.size {
            var moved = false
            for row in 0..<Self.size-1 {
                guard newBoard[row][col] != nil else { continue }
                guard newBoard[row + 1][col] == nil else { continue }
                if moved {
                    continue
                }
                moved = true
                newBoard[row + 1][col] = newBoard[row][col]
                newBoard[row][col] = nil
            }
        }
        
        return (newBoard, newColor)
    }
    
    func applyBrushResultBoard(_ newBoard: [[ElliePiece?]]) {
        board = newBoard
    }
    
    
    func diabloPositionsToClear() -> [BoardPosition] {
        guard case .diablo(let rows) = levelInfo.mode else { return [] }
        
        var result: [BoardPosition] = []
        let rowUp = rows / 10
        let rowDown = rows % 10
 
        for row in rowUp..<rowDown {
            for col in 0..<Self.size {
                if board[row][col] != nil {
                    result.append(BoardPosition(row: row, col: col))
                    lostElliesThisLevel += 1
                }
            }
        }
        
        return result
    }
    
    func applyDiabloClear(at positions: [BoardPosition]) {
        for position in positions {
            board[position.row][position.col] = nil
        }
    }
    
    func applyDiabloPenaltyIfNeeded() -> [BoardPosition] {
        guard case .diablo(let rows) = levelInfo.mode else { return [] }
        
        var removed: [BoardPosition] = []
        let rowUp = rows / 10
        let rowDown = rows % 10
 
        for row in rowUp..<rowDown {
            for col in 0..<Self.size {
                if board[row][col] != nil {
                    board[row][col] = nil
                    removed.append(BoardPosition(row: row, col: col))
                    lostElliesThisLevel += 1
                }
            }
        }
        
        return removed
    }
    
    func applyPerfectDiabloBonus() -> Int {
        lives += 1
        bonuses += 1
        
        let scoreDelta = levelInfo.number * 2
        score += scoreDelta
        
        return scoreDelta
    }
    
    func applyLevelCompletionRewards() -> Int {
        lives += 1
        bonuses += 1
        
        let scoreDelta = levelInfo.number + bonuses
        score += scoreDelta
        
        return scoreDelta
    }
    
    // MARK: - Moves
    
    @discardableResult
    func performMove(from: BoardPosition, to: BoardPosition) -> MoveResult {
        switch levelInfo.mode {
        case .single:
            return performSingleMove(from: from, to: to)
        default:
            if isLastMove {
                return performLastMove(from: from, to: to)
            } else {
                return performRegularMove(from: from, to: to)
            }
        }
    }
    
    
    @discardableResult
    private func performRegularMove(from: BoardPosition, to: BoardPosition) -> MoveResult {
        guard canMove(from: from, to: to) else { return .invalid }
        guard let source = piece(at: from) else { return .invalid }
        
        let target = piece(at: to)
        board[from.row][from.col] = nil
        
        if target == nil {
            // Jump to empty cell:
            // no drop, lose 1 life, combo survives only if color matches last merged color
            if lastMergedColor != source.color {
                resetMergeChain()
            }
            
            lives -= 1
            board[to.row][to.col] = source
            
            
            movesLeft -= 1
 
            return .movedToEmpty(
                droppedPiece: nil,
                droppedPosition: nil
            )
        } else {
            // MERGE
            let comboCount = registerMerge(of: source.color)
            var scoreDelta = comboCount
            
            board[to.row][to.col] = ElliePiece(color: source.color)
            movesLeft -= 1
      // Super bonus is checked ONLY for the FIRST regular drop ellie.
            var superBonus = dropRow.first.flatMap { self.superBonusInfo(for: $0.color) }
            
            // IMPORTANT:
            // Check bonus-life event BEFORE the first drop.
            var bonusLifeAwarded = false
            var removedSinglePosition: BoardPosition? = nil
            
            if let singlePosition = onlyRemainingPosition(of: source.color) {
                bonusLifeAwarded = true
                removedSinglePosition = singlePosition
                board[singlePosition.row][singlePosition.col] = nil
            }
            
            // First drop
            let firstDrop = dropNextEllieToBoard()
            let dropRowAfterFirstDrop = dropRow
            var superBonusLives = superBonus?.freeCellsCount ?? 0
        
            // Second drop if bonus event happened
            var extraDrop: (piece: ElliePiece, position: BoardPosition)? = nil
            if bonusLifeAwarded {
                extraDrop = dropNextEllieToBoard()
                scoreDelta += 10 + levelInfo.number
            }
            
            // Life gain
            var lifeDelta = 0
            
            if bonusLifeAwarded {
                lifeDelta += 1
                bonuses += 1
                superBonusLives = 0
                superBonus = nil
            }
            
            lifeDelta += superBonusLives
            
            let lifeScore = applyLifeGain(lifeDelta)
            scoreDelta += lifeScore
            score += scoreDelta
     
            return .merged(
                scoreDelta: scoreDelta,
                droppedPiece: firstDrop?.piece,
                droppedPosition: firstDrop?.position,
                bonusLifeAwarded: bonusLifeAwarded,
                removedSinglePosition: removedSinglePosition,
                extraDroppedPiece: extraDrop?.piece,
                extraDroppedPosition: extraDrop?.position,
                superBonusLivesAwarded: superBonusLives,
                superBonusHunterPosition: superBonus?.hunterPosition,
                dropRowAfterFirstDrop: dropRowAfterFirstDrop
            )
        }
    }
    
    @discardableResult
    private func performLastMove(from: BoardPosition, to: BoardPosition) -> MoveResult {
        guard canMove(from: from, to: to) else { return .invalid }
        guard let source = piece(at: from) else { return .invalid }
        
        let target = piece(at: to)
        board[from.row][from.col] = nil
        
        if target == nil {
            // Last move: jump to empty => ellie disappears
            if lastMergedColor != source.color {
                resetMergeChain()
            }
            
            let wasLastOfColor = isLastRemainingEllie(of: source.color)
            
            lives -= 1
            movesLeft -= 1
            
            if wasLastOfColor {
                let lifeScore = applyLifeGain(1)
                bonuses += 1
                
                return .merged(
                    scoreDelta: lifeScore,
                    droppedPiece: nil,
                    droppedPosition: nil,
                    bonusLifeAwarded: true,
                    removedSinglePosition: nil,
                    extraDroppedPiece: nil,
                    extraDroppedPosition: nil,
                    superBonusLivesAwarded: 0,
                    superBonusHunterPosition: nil,
                    dropRowAfterFirstDrop: nil
                )
            } else {
                return .movedToEmpty(
                    droppedPiece: nil,
                    droppedPosition: nil
                )
            }
        } else {
            // Last move: merge without drop
            let comboCount = registerMerge(of: source.color)
            var scoreDelta = comboCount
            
            board[to.row][to.col] = ElliePiece(color: source.color)
            score += comboCount
            movesLeft -= 1
         
            var bonusLifeAwarded = false
            var removedSinglePosition: BoardPosition? = nil
            var lifeDelta = 0
            
            if let singlePosition = onlyRemainingPosition(of: source.color) {
                bonusLifeAwarded = true
                removedSinglePosition = singlePosition
                board[singlePosition.row][singlePosition.col] = nil
                lifeDelta += 1
                lostElliesThisLevel += 1
            }
            
            let lifeScore = applyLifeGain(lifeDelta)
            scoreDelta += lifeScore
            
            return .merged(
                scoreDelta: scoreDelta,
                droppedPiece: nil,
                droppedPosition: nil,
                bonusLifeAwarded: bonusLifeAwarded,
                removedSinglePosition: removedSinglePosition,
                extraDroppedPiece: nil,
                extraDroppedPosition: nil,
                superBonusLivesAwarded: 0,
                superBonusHunterPosition: nil,
                dropRowAfterFirstDrop: nil
            )
        }
    }
    
    @discardableResult
    private func performSingleMove(from: BoardPosition, to: BoardPosition) -> MoveResult {
        guard canMove(from: from, to: to) else { return .invalid }
        guard let source = piece(at: from) else { return .invalid }
        
    
        let target = piece(at: to)
        board[from.row][from.col] = nil
        
        lives -= 1
     
        if target == nil {
            board[to.row][to.col] = source
            resetMergeChain()
            return .movedToEmpty(
                droppedPiece: nil,
                droppedPosition: nil
            )
        } else {
            let comboCount = registerMerge(of: .coin)
            var scoreDelta = comboCount
            if mergeChainCount>=7 {
                lives += 1
                scoreDelta += mergeChainCount
            }
            if mergeChainCount>=10 {
                lives += 1
                scoreDelta += mergeChainCount
            }
      
            board[to.row][to.col] = ElliePiece(color: source.color)
            score += scoreDelta
            movesLeft = goldCountOnBoard()
      
            return .merged(
                scoreDelta: scoreDelta,
                droppedPiece: nil,
                droppedPosition: nil,
                bonusLifeAwarded: true,
                removedSinglePosition: nil,
                extraDroppedPiece: nil,
                extraDroppedPosition: nil,
                superBonusLivesAwarded: 0,
                superBonusHunterPosition: nil,
                dropRowAfterFirstDrop: nil
            )
        }
    }
    
    // MARK: - Private Helpers
    
    private struct SuperBonusInfo {
        let hunterPosition: BoardPosition
        let freeCellsCount: Int
    }
    
    private func setupDropRow() {
        if case .single = levelInfo.mode {
            dropRow = []
            return
        }
        
        dropRow = generateInitialDropRow(
            level: levelInfo.number,
            colorsCount: levelInfo.colorsCount,
            count: Self.dropRowCount
        )
    }
    
    private func generateInitialDropRow(
        level: Int,
        colorsCount: Int,
        count: Int
    ) -> [ElliePiece] {
        var result: [ElliePiece] = []
        
        let colors = Array(EllieColor.allCases.prefix(colorsCount))
        guard let lastColor = colors.last else { return [] }
        
        if colorsCount>2 {
            if (2...9).contains(level) {
                for _ in 0..<min(3, count) {
                    result.append(ElliePiece(color: lastColor))
                }
            }
        }
        while result.count < count {
            result.append(ElliePiece(color: randomColor()))
        }
        
        return result
    }
    
    private func randomColor() -> EllieColor {
        availableColors.randomElement() ?? .e1
    }
    
    private func applyLifeGain(_ amount: Int) -> Int {
        guard amount > 0 else { return 0 }
        
        lives += amount
        
        let scoreDelta = amount * amount
        score += scoreDelta
        
        return scoreDelta
    }
    
    private func isInside(_ position: BoardPosition) -> Bool {
        position.row >= 0 &&
        position.row < Self.size &&
        position.col >= 0 &&
        position.col < Self.size
    }
    
    private func isKnightMove(from: BoardPosition, to: BoardPosition) -> Bool {
        let dr = abs(from.row - to.row)
        let dc = abs(from.col - to.col)
        return (dr == 2 && dc == 1) || (dr == 1 && dc == 2)
    }
    
    private func registerMerge(of color: EllieColor) -> Int {
        if lastMergedColor == color {
            mergeChainCount += 1
        } else {
            lastMergedColor = color
            mergeChainCount = 1
        }
        return mergeChainCount
    }
    
    private func resetMergeChain() {
        lastMergedColor = nil
        mergeChainCount = 0
    }
    
    private func onlyRemainingPosition(of color: EllieColor) -> BoardPosition? {
        var matches: [BoardPosition] = []
        
        for row in 0..<Self.size {
            for col in 0..<Self.size {
                if let piece = board[row][col], piece.color == color {
                    matches.append(BoardPosition(row: row, col: col))
                }
            }
        }
        
        return matches.count == 1 ? matches.first : nil
    }
    
    private func isLastRemainingEllie(of color: EllieColor) -> Bool {
        var count = 0
        
        for row in 0..<Self.size {
            for col in 0..<Self.size {
                if let piece = board[row][col], piece.color == color {
                    count += 1
                    if count > 1 { return false }
                }
            }
        }
        
        return count < 1
    }
    
    private func superBonusInfo(for color: EllieColor) -> SuperBonusInfo? {
        var colorPositions: [BoardPosition] = []
        var freePositions: [BoardPosition] = []
        
        for row in 0..<Self.size {
            for col in 0..<Self.size {
                let pos = BoardPosition(row: row, col: col)
                if let piece = board[row][col] {
                    if piece.color == color {
                        colorPositions.append(pos)
                    }
                } else {
                    freePositions.append(pos)
                }
            }
        }
        
        guard colorPositions.count == 1 else { return nil }
        guard !freePositions.isEmpty else { return nil }
        
        let hunter = colorPositions[0]
        
        for free in freePositions {
            if !isKnightMove(from: hunter, to: free) {
                return nil
            }
        }
        
        return SuperBonusInfo(
            hunterPosition: hunter,
            freeCellsCount: freePositions.count - 2
        )
    }
    
    private func dropNextEllieToBoard() -> (piece: ElliePiece, position: BoardPosition)? {
        guard !dropRow.isEmpty else { return nil }
        guard let freePosition = randomFreePosition() else {
            refillDropRowTail()
            return nil
        }
        
        let nextPiece = dropRow.removeFirst()
        board[freePosition.row][freePosition.col] = nextPiece
        
        refillDropRowTail()
        
        return (piece: nextPiece, position: freePosition)
    }
    
    private func refillDropRowTail() {
        while dropRow.count < Self.dropRowCount {
            dropRow.append(ElliePiece(color: randomColor()))
        }
    }
    
    private func randomFreePosition() -> BoardPosition? {
        allFreePositions().randomElement()
    }
    
    private func allFreePositions() -> [BoardPosition] {
        var result: [BoardPosition] = []
        
        for row in 0..<Self.size {
            for col in 0..<Self.size {
                if board[row][col] == nil {
                    result.append(BoardPosition(row: row, col: col))
                }
            }
        }
        
        return result
    }
}

