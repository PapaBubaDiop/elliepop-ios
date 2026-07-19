//
//  LevelInfo.swift
//  ElliePop
//
//  Created by Vadim Bashurov on 10.04.2026.
//


struct LevelInfo {
    let number: Int
    let title: String
    var moves: Int
    var colorsCount: Int
    var mode: LevelMode
    let backgroundImageName: String
    
    mutating func setMode(ellies: Int) {
        if ellies<2 {
            mode = .single
        }
    }
}


enum LevelMode {
    case normal
    case single
    case diablo(rows:Int)
 
    var iconName: String {
        switch self {
        case .normal: return "normal"
        case .single: return "single"
        case .diablo: return "diablo"
        }
    }
}
