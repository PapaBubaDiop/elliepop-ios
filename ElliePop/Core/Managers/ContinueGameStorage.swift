//
//  ContinueGameStorage.swift
//  ElliePop
//
//  Created by Vadim Bashurov on 21.04.2026.
//


import Foundation

// MARK: - Saved Codable Models

enum SavedEllieColor: String, Codable {
    case e1
    case e2
    case e3
    case e4
    case coin
}

struct SavedElliePiece: Codable {
    let color: SavedEllieColor
}

struct SavedGameState: Codable {
    let levelNumber: Int
    let score: Int
    let bonuses: Int
    let lives: Int
    let board: [[SavedElliePiece?]]
    let lastMergedColor: SavedEllieColor?
    let mergeChainCount: Int
}

// MARK: - Storage

final class ContinueGameStorage {
    
    static let shared = ContinueGameStorage()
    
    private init() {}
    
    private let saveKey = "knights25.savedGameState"
    
    func save(_ state: SavedGameState) {
        do {
            let data = try JSONEncoder().encode(state)
            UserDefaults.standard.set(data, forKey: saveKey)
        } catch {
            print("ContinueGameStorage save error:", error.localizedDescription)
        }
    }
    
    func load() -> SavedGameState? {
        guard let data = UserDefaults.standard.data(forKey: saveKey) else {
            return nil
        }
        
        do {
            return try JSONDecoder().decode(SavedGameState.self, from: data)
        } catch {
            print("ContinueGameStorage load error:", error.localizedDescription)
            return nil
        }
    }
    
    func clear() {
        UserDefaults.standard.removeObject(forKey: saveKey)
    }
    
    var hasSavedGame: Bool {
        UserDefaults.standard.data(forKey: saveKey) != nil
    }
}

// MARK: - Converters

extension EllieColor {
    var savedValue: SavedEllieColor {
        switch self {
        case .e1: return .e1
        case .e2: return .e2
        case .e3: return .e3
        case .e4: return .e4
        case .coin: return .coin
        }
    }
}

extension SavedEllieColor {
    var gameValue: EllieColor {
        switch self {
        case .e1: return .e1
        case .e2: return .e2
        case .e3: return .e3
        case .e4: return .e4
        case .coin: return .coin
        }
    }
}

extension ElliePiece {
    var savedValue: SavedElliePiece {
        SavedElliePiece(color: color.savedValue)
    }
}

extension SavedElliePiece {
    var gameValue: ElliePiece {
        ElliePiece(color: color.gameValue)
    }
}

// MARK: - SavedGameState -> GameSession

extension SavedGameState {
    func makeGameSession() -> GameSession {
        let restoredBoard = board.map { row in
            row.map { savedPiece in
                savedPiece?.gameValue
            }
        }
        
        return GameSession(
            score: score,
            bonuses: bonuses,
            lives: lives,
            board: restoredBoard,
            lastMergedColor: lastMergedColor?.gameValue,
            mergeChainCount: mergeChainCount
        )
    }
}

// MARK: - PlayModel -> SavedGameState

extension PlayModel {
    func makeSavedGameState(nextLevelNumber: Int) -> SavedGameState {
        let savedBoard = board.map { row in
            row.map { piece in
                piece?.savedValue
            }
        }
        
        return SavedGameState(
            levelNumber: nextLevelNumber,
            score: score,
            bonuses: bonuses,
            lives: lives,
            board: savedBoard,
            lastMergedColor: lastMergedColor?.savedValue,
            mergeChainCount: mergeChainCount
        )
    }
}
