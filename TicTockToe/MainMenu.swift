//
//  MainMenu.swift
//  TicTockToe
//
//  Created by Ömer Faruk Asil on 20.10.2025.
//

import UIKit

class MainMenu: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    @IBAction func twoPlayerTapped(_ sender: UIButton) {
        navigateToGame(mode: .twoPlayer)
    }
    
    @IBAction func vsAITapped(_ sender: UIButton) {
        showDifficultyPicker()
    }
    
    func showDifficultyPicker() {
        let alert = UIAlertController(title: "Zorluk Seviyesi Seç",
                                     message: "AI'nın zorluk seviyesini belirleyin",
                                     preferredStyle: .actionSheet)
        alert.addAction(UIAlertAction(title: "🟢 Kolay", style: .default) { [weak self] _ in
            self?.navigateToGame(mode: .vsAI(difficulty: .easy))
        })
        alert.addAction(UIAlertAction(title: "🟠 Orta", style: .default) { [weak self] _ in
            self?.navigateToGame(mode: .vsAI(difficulty: .medium))
        })
        alert.addAction(UIAlertAction(title: "🔴 Zor", style: .default) { [weak self] _ in
            self?.navigateToGame(mode: .vsAI(difficulty: .hard))
        })
        alert.addAction(UIAlertAction(title: "İptal", style: .cancel))
        present(alert, animated: true)
    }
    
    func navigateToGame(mode: GameMenuVC.GameMode) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        if let gameVC = storyboard.instantiateViewController(withIdentifier: "GameMenuVC") as? GameMenuVC {
            gameVC.gameMode = mode
            if let nav = navigationController {
                nav.pushViewController(gameVC, animated: true)
            } else {
                present(gameVC, animated: true)
            }
        }
    }
    
    @IBAction func unwindToMainVC(_ segue: UIStoryboardSegue) { }
}
