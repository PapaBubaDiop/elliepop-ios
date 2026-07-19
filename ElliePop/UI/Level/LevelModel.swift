//
//  LevelModel.swift
//  ElliePop
//
//  Created by Vadim Bashurov on 16.04.2026.
//




final class LevelModel {
    
    var levelInfo: LevelInfo
    var session: GameSession
    let size = 5

    init(levelInfo: LevelInfo, session: GameSession) {
        self.levelInfo = levelInfo
        self.session = session
        testSingleMode()
    }
    
    func countOnBoard() -> Int {
        var count = 0
        for row in 0..<size {
            for col in 0..<size {
                if session.board[row][col] != nil {
                    count += 1
                }
            }
        }
        return count
    }
    
    func notDiablo()->Bool {
        if case .diablo = levelInfo.mode {
            return false
        }
        return true
    }
  
    
    func testSingleMode() {
        var board = session.board
        var count = countOnBoard()
        if count < 1 {
            let row = Int.random(in: 0..<size)
            let col = Int.random(in: 0..<size)
            board[row][col] = ElliePiece(color: .e1)
        }
        if count <= 1 {
            var i = 10
            levelInfo.mode = .single
            levelInfo.moves = i
            levelInfo.colorsCount = 1
            
            while i>0 {
                let row = Int.random(in: 0..<size)
                let col = Int.random(in: 0..<size)
                if board[row][col] == nil {
                    i -= 1
                    board[row][col] = ElliePiece(color: .coin)
                }
            }
            count = countOnBoard()
            session.board = board
            print("golden coin \(count)")
        }
  
    }
}
