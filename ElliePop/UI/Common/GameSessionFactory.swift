//
//  GameSessionFactory.swift
//  ElliePop
//
//  Created by Vadim Bashurov on 10.04.2026.
//



struct GameSession {
    var score: Int
    var bonuses: Int
    var lives: Int
    var board: [[ElliePiece?]]
    
    var lastMergedColor: EllieColor?
    var mergeChainCount: Int
    
    
    func getNumberOfEllies() -> Int {
        var num = 0
        let size = 5
        for row in 0..<size {
            for col in 0..<size {
                num += (board[row][col] != nil) ? 1 : 0
            }
        }
        return num
    }
}


enum GameSessionFactory {
    
    static func makeInitialSession(colorsCount: Int) -> GameSession {
        let size = PlayModel.size
        var board = Array(
            repeating: Array<ElliePiece?>(repeating: nil, count: size),
            count: size
        )
        
        let availableColors = Array(EllieColor.allCases.prefix(colorsCount))
        
        var positions: [BoardPosition] = []
        for row in 0..<size {
            for col in 0..<size {
                positions.append(BoardPosition(row: row, col: col))
            }
        }
        
        positions.shuffle()
        
        for pos in positions.prefix(24) {
            let color = availableColors.randomElement() ?? .e1
            board[pos.row][pos.col] = ElliePiece(color: color)
        }
        
     //   board[0][0] = ElliePiece(color: .e4)
        return GameSession(
            score: 0,
            bonuses: 0,
            lives: 0,
            board: board,
            lastMergedColor: nil,
            mergeChainCount: 0
        )
    }
}
