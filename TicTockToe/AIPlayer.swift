//
//  AIPlayer.swift
//  TicTockToe
//
//  Created by Ömer Faruk Asil on 21.10.2025.
//  Improved: Hamle geçmişi ve 4. hamlede silme kuralı simülasyonu
//

import Foundation

enum Difficulty {
    case easy
    case medium
    case hard
}

class AIPlayer {
    
    private let gameLogic: GameLogic
    
    init(gameLogic: GameLogic) {
        self.gameLogic = gameLogic
    }
    
    // MARK: - Main AI Move
    
    func getMove(difficulty: Difficulty) -> Int? {
        switch difficulty {
        case .easy:
            return getEasyMove()
        case .medium:
            return getMediumMove()
        case .hard:
            return getHardMove()
        }
    }
    
    // MARK: - Easy AI
    
    private func getEasyMove() -> Int? {
        let random = Int.random(in: 0...100)
        
        // %70 random hamle
        if random < 70 {
            return availableMovesConsideringRemoval(for: GameConstants.playerTwo).randomElement()
        }
        
        // %30 kazanma hamlesi dene
        if let winMove = findWinningMove(for: GameConstants.playerTwo) {
            return winMove
        }
        
        return availableMovesConsideringRemoval(for: GameConstants.playerTwo).randomElement()
    }
    
    // MARK: - Medium AI
    
    private func getMediumMove() -> Int? {
        // 1. Önce kazanma hamlesi
        if let winMove = findWinningMove(for: GameConstants.playerTwo) {
            return winMove
        }
        
        // 2. Rakibi engelle
        if let blockMove = findWinningMove(for: GameConstants.playerOne) {
            return blockMove
        }
        
        // 3. Merkez boştaysa al
        if tileIsAvailableConsideringRemoval(4, for: GameConstants.playerTwo) {
            return 4
        }
        
        // 4. Köşeleri tercih et
        let corners = [0, 2, 6, 8].filter { tileIsAvailableConsideringRemoval($0, for: GameConstants.playerTwo) }
        if !corners.isEmpty {
            return corners.randomElement()
        }
        
        // 5. Random hamle
        return availableMovesConsideringRemoval(for: GameConstants.playerTwo).randomElement()
    }
    
    // MARK: - Hard AI (Minimax with Removal Rule)
    
    private func getHardMove() -> Int? {
        var bestScore = Int.min
        var bestMove: Int?
        
        let snapshot = GameSnapshot(gameLogic: gameLogic)
        
        // Aday hamleler: "önce sil, sonra boşlar" mantığına göre
        for move in availableMovesConsideringRemoval(for: GameConstants.playerTwo) {
            simulateMove(move, for: GameConstants.playerTwo)
            let score = minimax(depth: 0, isMaximizing: false)
            snapshot.restore(to: gameLogic)
            
            if score > bestScore {
                bestScore = score
                bestMove = move
            }
        }
        return bestMove
    }
    
    // MARK: - Helper: Winning Move
    
    private func findWinningMove(for player: String) -> Int? {
        let snapshot = GameSnapshot(gameLogic: gameLogic)
        
        for move in availableMovesConsideringRemoval(for: player) {
            simulateMove(move, for: player)
            let isWin = gameLogic.checkWinner() != nil
            snapshot.restore(to: gameLogic)
            if isWin { return move }
        }
        return nil
    }
    
    // MARK: - Minimax (alpha-beta)
    
    private func minimax(depth: Int, isMaximizing: Bool, alpha: Int = Int.min, beta: Int = Int.max) -> Int {
        if let _ = gameLogic.checkWinner() {
            return isMaximizing ? -10 + depth : 10 - depth
        }
        if gameLogic.isDraw() || depth > 6 {
            return 0
        }
        
        var bestScore = isMaximizing ? Int.min : Int.max
        var alpha = alpha
        var beta = beta
        
        let snapshot = GameSnapshot(gameLogic: gameLogic)
        let player = isMaximizing ? GameConstants.playerTwo : GameConstants.playerOne
        
        for move in availableMovesConsideringRemoval(for: player) {
            simulateMove(move, for: player)
            let score = minimax(depth: depth + 1, isMaximizing: !isMaximizing, alpha: alpha, beta: beta)
            snapshot.restore(to: gameLogic)
            
            if isMaximizing {
                bestScore = max(bestScore, score)
                alpha = max(alpha, bestScore)
            } else {
                bestScore = min(bestScore, score)
                beta = min(beta, bestScore)
            }
            if beta <= alpha { break }
        }
        return bestScore
    }
    
    // MARK: - Move Simulation (with Removal Rule)
    
    /// Simülasyon: önce currentPlayer'ı ayarla, 4. hamlede sil, sonra taşı koy.
    private func simulateMove(_ move: Int, for player: String) {
        gameLogic.currentPlayer = player
        
        // 4. hamlede silme
        _ = gameLogic.prepareForMove()
        
        // Yeni taşı yerleştir
        gameLogic.board[move] = player
        if player == GameConstants.playerOne {
            gameLogic.xMoves.append(move)
        } else {
            gameLogic.oMoves.append(move)
        }
    }
    
    // Aday hamle kümesini kuralı gözeterek hesapla
    private func availableMovesConsideringRemoval(for player: String) -> [Int] {
        let snapshot = GameSnapshot(gameLogic: gameLogic)
        gameLogic.currentPlayer = player
        _ = gameLogic.prepareForMove()  // olası bir taşı boşaltır
        let moves = gameLogic.getAvailableMoves()
        snapshot.restore(to: gameLogic)
        return moves
    }
    
    private func tileIsAvailableConsideringRemoval(_ index: Int, for player: String) -> Bool {
        return availableMovesConsideringRemoval(for: player).contains(index)
    }
}

// MARK: - Game State Snapshot

private struct GameSnapshot {
    let board: [String]
    let xMoves: [Int]
    let oMoves: [Int]
    let currentPlayer: String
    
    init(gameLogic: GameLogic) {
        self.board = gameLogic.board
        self.xMoves = gameLogic.xMoves
        self.oMoves = gameLogic.oMoves
        self.currentPlayer = gameLogic.currentPlayer
    }
    
    func restore(to gameLogic: GameLogic) {
        gameLogic.board = self.board
        gameLogic.xMoves = self.xMoves
        gameLogic.oMoves = self.oMoves
        gameLogic.currentPlayer = self.currentPlayer
    }
}
