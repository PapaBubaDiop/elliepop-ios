//
//  LevelFactory.swift
//  ElliePop
//
//  Created by Vadim Bashurov on 24.03.2026.
//

enum LevelFactory {
    
    static func makeLevel(_ number: Int) -> LevelInfo {
        let moves = [0,
                     15, 15, 20, 35, 40,
                     35, 40, 20, 25, 20,
                     20, 25, 15, 20, 15,
                     20, 20, 15, 20, 15,
                     20, 15, 10, 11, 12,
                    ]
        let colors = [0,
                      2, 3, 4, 2, 3,
                      4, 2, 3, 2, 4,
                      2, 3, 2, 3, 2,
                      3, 2, 3, 2, 3,
                      4, 2, 3, 2, 3,
                    ]
        let subs = ["",
                    "B.BEGINS", "TRIGLAV", "FOURCUAD", "DVALIN",
                    "FILI-KILI", "FOUREST", "BALIN", "DIABLO",
                    "GANDALF", "DIABLO-3", "EASYNG", "TORIN",
                    "DIABLO-4", "B.BEGINS", "TRIGLAV", "FOURCUAD",
                    "DVALIN", "B.BEGINS", "TRIGLAV", "FOURCUAD", "DVALIN",
   ]
 
        var mode: LevelMode = .normal
        
        let colorsCount = number<colors.count ? colors[number] : 2
        let movesNumber = number<moves.count ? moves[number] : 10
    
        if number == 8 {
            mode = .diablo(rows: 2)
        }
        if number == 10 {
            mode = .diablo(rows: 3)
        }
        if number == 12 {
            mode = .diablo(rows: 14)
        }
        if number == 14 {
            mode = .diablo(rows: 25)
        }
        if number == 16 {
            mode = .diablo(rows: 4)
        }
   
        
          
        return LevelInfo(
            number: number,
            title: number < subs.count ? subs[number] : "Ellies",
            moves: movesNumber,
            colorsCount: colorsCount,
            mode: mode,
            backgroundImageName: "bg_\(number)"
        )
    }
}
