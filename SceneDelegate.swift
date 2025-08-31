//
//  SceneDelegate.swift
//  ReadAdventure
//
//  Created by AI Assistant
//  Copyright © 2024 ReadAdventure. All rights reserved.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else { return }

        // Create the main window
        window = UIWindow(windowScene: windowScene)

        // Set the root view controller to AdventureHubViewController
        // This launches directly into the main reading module as requested
        let adventureHubVC = AdventureHubViewController()
        let navigationController = UINavigationController(rootViewController: adventureHubVC)
        navigationController.isNavigationBarHidden = true // Hide nav bar for clean child interface

        window?.rootViewController = navigationController
        window?.makeKeyAndVisible()

        // Configure for iPad landscape orientation
        windowScene.sizeRestrictions?.minimumSize = CGSize(width: 768, height: 1024)
        windowScene.sizeRestrictions?.maximumSize = CGSize(width: 1024, height: 1366)
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        // Called as the scene is being released by the system
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        // Called when the scene has moved from an inactive state to an active state
    }

    func sceneWillResignActive(_ scene: UIScene) {
        // Called when the scene will move from an active state to an inactive state
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        // Called as the scene transitions from the background to the foreground
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        // Called as the scene transitions from the foreground to the background
        // Save any pending changes to Core Data
        (UIApplication.shared.delegate as? AppDelegate)?.saveContext()
    }
}
