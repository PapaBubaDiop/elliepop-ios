//
//  SceneDelegate.swift
//  ElliePop
//
//  Created by Vadim Bashurov on 23.03.2026.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?
    var coordinator: GameCoordinator?

    func scene(_ scene: UIScene,
               willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {

        guard let windowScene = scene as? UIWindowScene else { return }

        let navController = UINavigationController()

        // create coordinator
        let coordinator = GameCoordinator(navigationController: navController)
        self.coordinator = coordinator

        // create menu
        let menuVC = MenuViewController()
        menuVC.coordinator = coordinator

        navController.setViewControllers([menuVC], animated: false)

        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = navController
        window.makeKeyAndVisible()

        self.window = window
    }
}
