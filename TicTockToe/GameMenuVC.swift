//
//  GameMenuVC.swift
//  TicTockToe
//
//  Created by Ömer Faruk Asil on 20.10.2025.
//

import UIKit

class GameMenuVC: UIViewController {
    
    @IBOutlet weak var TurnLabel: UILabel!
    @IBOutlet var gameButtons: [UIButton]!
    @IBOutlet weak var RestartButton: UIButton!
    
    private let gameLogic = GameLogic()
    private var aiPlayer: AIPlayer?
    private var winningLine: CAShapeLayer?
    private var isGameActive = true
    
    // MARK: - Game Mode
    enum GameMode {
        case twoPlayer
        case vsAI(difficulty: Difficulty)
    }
    
    var gameMode: GameMode = .twoPlayer {
        didSet {
            if case .vsAI = gameMode {
                aiPlayer = AIPlayer(gameLogic: gameLogic)
            }
        }
    }
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        resetBoard()
    }
    
    @IBAction func resetGame() {
        for button in gameButtons {
            button.isEnabled = true
        }
        resetBoard()
    }
    
    func resetBoard() {
        for button in gameButtons {
            setupGameButton(button)
        }
        winningLine?.removeFromSuperlayer()
        winningLine = nil
        
        gameLogic.resetBoard()
        isGameActive = true
        updateTurnLabel()
    }
    
    func updateTurnLabel() {
        switch gameMode {
        case .twoPlayer:
            TurnLabel.text = "Sıra: \(gameLogic.currentPlayer)"
        case .vsAI:
            if gameLogic.currentPlayer == GameConstants.playerOne {
                TurnLabel.text = "Senin sıran (X)"
            } else {
                TurnLabel.text = "AI düşünüyor..."
            }
        }
    }
    
    // MARK: - Game Logic
    
    @IBAction func cellTapped(_ sender: UIButton) {
        guard isGameActive else { return }
        guard let index = gameButtons.firstIndex(of: sender) else { return }
        
        // AI modunda sadece oyuncu (X) oynar
        if case .vsAI = gameMode {
            guard gameLogic.currentPlayer == GameConstants.playerOne else { return }
        }
        
        // --- 4. hamle kuralı: önce eski taşı (varsa) kaldır, UI'dan sil ---
        if let removedIndex = gameLogic.prepareForMove() {
            UIView.transition(with: gameButtons[removedIndex],
                              duration: 0.3,
                              options: .transitionCrossDissolve,
                              animations: {
                self.setupGameButton(self.gameButtons[removedIndex])
            })
        }
        
        // Hamleyi yap
        guard gameLogic.makeMove(at: index) else { return }
        
        // UI güncelle
        let color = (gameLogic.currentPlayer == GameConstants.playerOne) ? UIColor.systemRed : UIColor.systemBlue
        setupGameButton(sender, withText: gameLogic.currentPlayer, color: color)
        
        // Kazanan kontrolü
        if checkGameEnd() { return }
        
        // Oyuncu değiştir
        gameLogic.switchPlayer()
        updateTurnLabel()
        
        // AI sırası geldiyse
        if case .vsAI = gameMode, gameLogic.currentPlayer == GameConstants.playerTwo {
            for button in gameButtons { button.isEnabled = false }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
                self?.makeAIMove()
            }
        } else {
            // 2 Player modunda boş hücreleri aktif tut
            for (i, b) in gameButtons.enumerated() {
                b.isEnabled = self.gameLogic.board[i] == ""
            }
        }
    }
    
    func makeAIMove() {
        guard isGameActive else { return }
        guard case .vsAI(let difficulty) = gameMode else { return }
        guard let aiMove = aiPlayer?.getMove(difficulty: difficulty) else { return }
        
        // --- 4. hamle kuralı: önce eski taşı (varsa) kaldır, UI'dan sil ---
        if let removedIndex = gameLogic.prepareForMove() {
            UIView.transition(with: gameButtons[removedIndex],
                              duration: 0.3,
                              options: .transitionCrossDissolve,
                              animations: {
                self.setupGameButton(self.gameButtons[removedIndex])
            })
        }
        
        // AI hamlesi
        _ = gameLogic.makeMove(at: aiMove)
        setupGameButton(gameButtons[aiMove], withText: GameConstants.playerTwo, color: .systemBlue)
        
        // Kazanan kontrolü
        if checkGameEnd() { return }
        
        // Oyuncu sırası
        gameLogic.switchPlayer()
        updateTurnLabel()
        
        // Butonları tekrar aktif et (sadece boşlara)
        for (index, button) in gameButtons.enumerated() {
            button.isEnabled = gameLogic.board[index] == ""
        }
    }
    
    func checkGameEnd() -> Bool {
        if let winningCombo = gameLogic.checkWinner() {
            let winner = gameLogic.board[winningCombo[0]]
            switch gameMode {
            case .twoPlayer:
                TurnLabel.text = "Player \(winner) kazandı"
            case .vsAI:
                TurnLabel.text = (winner == GameConstants.playerOne) ? "Kazandınız" : "AI kazandı"
            }
            winningLine = drawWinningLine(for: winningCombo, gameButtons: gameButtons, in: self.view)
            isGameActive = false
            for button in gameButtons { button.isEnabled = false }
            return true
        }
        
        if gameLogic.isDraw() {
            TurnLabel.text = "Berabere!"
            isGameActive = false
            for button in gameButtons { button.isEnabled = false }
            return true
        }
        return false
    }
}
