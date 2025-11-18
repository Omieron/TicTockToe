//
//  GameLogic.swift
//  TicTockToe
//
//  Created by Ömer Faruk Asil on 21.10.2025.
//

import UIKit

struct GameConstants {
    static let removeTime = 3
    static let playerOne = "X"
    static let playerTwo = "O"
}

class GameLogic {
    
    var board = ["", "", "", "", "", "", "", "", ""]
    var currentPlayer = GameConstants.playerOne
    
    var xMoves: [Int] = []
    var oMoves: [Int] = []
    
    // MARK: - Board Management
    
    func resetBoard() {
        board = ["", "", "", "", "", "", "", "", ""]
        xMoves.removeAll()
        oMoves.removeAll()
        currentPlayer = GameConstants.playerOne
    }
    
    /// 4. taş kuralı: Hamleden ÖNCE çağrılır.
    /// Eğer currentPlayer'ın tahtada zaten 3 taşı varsa en eskiyi kaldırır ve indexini döner.
    func prepareForMove() -> Int? {
        if currentPlayer == GameConstants.playerOne, xMoves.count == GameConstants.removeTime {
            let removed = xMoves.removeFirst()
            board[removed] = ""
            return removed
        } else if currentPlayer == GameConstants.playerTwo, oMoves.count == GameConstants.removeTime {
            let removed = oMoves.removeFirst()
            board[removed] = ""
            return removed
        }
        return nil
    }
    
    /// Taş koyma (hamleden sonra çağrılır)
    func makeMove(at index: Int) -> Bool {
        guard board[index] == "" else { return false }
        
        board[index] = currentPlayer
        
        if currentPlayer == GameConstants.playerOne {
            xMoves.append(index)
        } else {
            oMoves.append(index)
        }
        return true
    }
    
    func switchPlayer() {
        currentPlayer = (currentPlayer == GameConstants.playerOne) ? GameConstants.playerTwo : GameConstants.playerOne
    }
    
    // MARK: - (Artık kullanmıyoruz) Eski silme mantığı
    @available(*, deprecated, message: "Kullanmayın. Bunun yerine prepareForMove() + makeMove() sıralamasını uygulayın.")
    func checkAndRemoveOldMove() -> Int? {
        if currentPlayer == GameConstants.playerOne, xMoves.count == GameConstants.removeTime {
            let removed = xMoves.removeFirst()
            board[removed] = ""
            return removed
        } else if currentPlayer == GameConstants.playerTwo, oMoves.count == GameConstants.removeTime {
            let removed = oMoves.removeFirst()
            board[removed] = ""
            return removed
        }
        return nil
    }
    
    // MARK: - Win / Draw
    
    func checkWinner() -> [Int]? {
        let wins = [
            [0,1,2], [3,4,5], [6,7,8],
            [0,3,6], [1,4,7], [2,5,8],
            [0,4,8], [2,4,6]
        ]
        for combo in wins {
            let (a,b,c) = (combo[0], combo[1], combo[2])
            if board[a] != "" && board[a] == board[b] && board[b] == board[c] {
                return combo
            }
        }
        return nil
    }
    
    func isDraw() -> Bool {
        return !board.contains("") && checkWinner() == nil
    }
    
    func getAvailableMoves() -> [Int] {
        return board.enumerated().compactMap { $0.element == "" ? $0.offset : nil }
    }
}

// MARK: - UI Helper Extension

extension UIViewController {
    
    func setupGameButton(_ button: UIButton, withText text: String = " ", color: UIColor = .clear) {
        let attributes: [NSAttributedString.Key: Any] = [
            .font: UIFont(name: "Farah", size: 70) ?? UIFont.systemFont(ofSize: 70),
            .foregroundColor: color
        ]
        let attributedTitle = NSAttributedString(string: text, attributes: attributes)
        button.setAttributedTitle(attributedTitle, for: .normal)
        
        button.backgroundColor = .systemGray6
        button.layer.cornerRadius = 12
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor.systemGray4.cgColor
    }
    
    func drawWinningLine(for positions: [Int], gameButtons: [UIButton], in view: UIView) -> CAShapeLayer? {
        guard positions.count == 3 else { return nil }
        
        let startButton = gameButtons[positions[0]]
        let endButton = gameButtons[positions[2]]
        
        let startCenter = startButton.superview!.convert(startButton.center, to: view)
        let endCenter = endButton.superview!.convert(endButton.center, to: view)
        
        let dx = endCenter.x - startCenter.x
        let dy = endCenter.y - startCenter.y
        let length = sqrt(dx * dx + dy * dy)
        let extendAmount: CGFloat = 20
        
        let unitDx = dx / length
        let unitDy = dy / length
        
        let startPoint = CGPoint(x: startCenter.x - unitDx * extendAmount,
                                 y: startCenter.y - unitDy * extendAmount)
        let endPoint = CGPoint(x: endCenter.x + unitDx * extendAmount,
                               y: endCenter.y + unitDy * extendAmount)
        
        let path = UIBezierPath()
        path.move(to: startPoint)
        path.addLine(to: endPoint)
        
        let shapeLayer = CAShapeLayer()
        shapeLayer.path = path.cgPath
        shapeLayer.strokeColor = UIColor.systemGreen.cgColor
        shapeLayer.lineWidth = 12
        shapeLayer.lineCap = .round
        
        view.layer.addSublayer(shapeLayer)
        
        let animation = CABasicAnimation(keyPath: "strokeEnd")
        animation.fromValue = 0
        animation.toValue = 1
        animation.duration = 0.3
        shapeLayer.add(animation, forKey: "lineAnimation")
        
        return shapeLayer
    }
}
