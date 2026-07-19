//
//  GameCoordinator.swift
//  ElliePop
//
//  Created by Vadim Bashurov on 24.03.2026.
//

import UIKit

final class GameCoordinator {
    
    weak var navigationController: UINavigationController?
    
    init(navigationController: UINavigationController) {
        self.navigationController = navigationController
        setUser()
        MusicManager.shared.playMenuMusic()
     }
    
    func setUser() {
        UserManager.shared.fetchUser { result in
            if result {
                print("userName:", UserManager.shared.userName)
            } else {
                print("Failed to load user")
            }
        }
    }

    
    func startGame() {
        let levelInfo = LevelFactory.makeLevel(1)
        let session = GameSessionFactory.makeInitialSession(colorsCount: levelInfo.colorsCount)
        showLevel(levelInfo: levelInfo, session: session)
    }
    
    func showLevel(levelInfo: LevelInfo, session: GameSession) {
        let vc = LevelViewController(levelInfo: levelInfo, session: session)
        
        vc.onStart = { [weak self] info, session in
            self?.showPlay(levelInfo: info, session: session)
        }
        
        navigationController?.setViewControllers([vc], animated: true)
    }
    
    func showMenu() {
        let menuVC = MenuViewController()
        menuVC.coordinator = self
        MusicManager.shared.playMenuMusic()
        self.navigationController?.setViewControllers([menuVC], animated: false)
    }
    
    
    func showTutorial() {
        let vc = TutorialViewController()
        vc.onExit = { [weak self] in
            self?.showMenu()
        }
        MusicManager.shared.stop()
        navigationController?.pushViewController(vc, animated: true)
    }
    
    
    func showPlay(levelInfo: LevelInfo, session: GameSession) {
        let vc = PlayViewController(levelInfo: levelInfo, session: session)
        
        vc.onLevelCompleted = { [weak self] nextLevel, updatedSession in
            let nextInfo = LevelFactory.makeLevel(nextLevel)
            self?.showLevel(levelInfo: nextInfo, session: updatedSession)
            MusicManager.shared.playMenuMusic()
        }
        
        vc.onExit = { [weak self] in
            self?.showMenu()
        }
        MusicManager.shared.stop()
        navigationController?.setViewControllers([vc], animated: true)
    }
    
    func showBest() {
        let vc = BestViewController()
        vc.userId = UserManager.shared.userId
        vc.onExit = { [weak self] in
            self?.navigationController?.popViewController(animated: true)
        }
        
        navigationController?.pushViewController(vc, animated: true)
    }
    
    
    func continueGame() {
        guard let saved = ContinueGameStorage.shared.load() else { return }
        
        let session = saved.makeGameSession()
        let levelInfo = LevelFactory.makeLevel(saved.levelNumber)
        
        showPlay(levelInfo: levelInfo, session: session)
    }
    
    
}


