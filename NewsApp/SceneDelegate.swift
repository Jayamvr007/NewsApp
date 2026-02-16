//
//  SceneDelegate.swift
//  NewsApp
//
//  Created by Jayam Verma on 15/02/26.
//

import UIKit
import SafariServices

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let _ = (scene as? UIWindowScene) else { return }
        
        // handle deep link if the app was launched via a URL
        if let url = connectionOptions.urlContexts.first?.url {
            handleDeepLink(url)
        }
    }
    
    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        guard let url = URLContexts.first?.url else { return }
        handleDeepLink(url)
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        CoreDataStack.shared.saveContext()
    }
    
    // MARK: - Deep Link Handling
    
    // Format: newsapp://article?url=https://example.com/some-article
    // Test:   xcrun simctl openurl booted "newsapp://article?url=https://www.bbc.com/news"
    
    private func handleDeepLink(_ url: URL) {
        guard url.scheme == "newsapp" else { return }
        
        switch url.host {
        case "article":
            guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
                  let articleURLString = components.queryItems?.first(where: { $0.name == "url" })?.value,
                  let articleURL = URL(string: articleURLString) else {
                return
            }
            
            openArticleInSafari(articleURL)
            
        default:
            break
        }
    }
    
    private func openArticleInSafari(_ articleURL: URL) {
        // small delay to ensure the UI is ready
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            guard let rootVC = self?.window?.rootViewController else { return }
            
            var topVC = rootVC
            while let presented = topVC.presentedViewController {
                topVC = presented
            }
            
            if let tabBar = rootVC as? UITabBarController,
               let navController = tabBar.selectedViewController as? UINavigationController {
                topVC = navController.visibleViewController ?? navController
            }
            
            let config = SFSafariViewController.Configuration()
            config.entersReaderIfAvailable = true
            
            let safariVC = SFSafariViewController(url: articleURL, configuration: config)
            safariVC.preferredControlTintColor = .systemBlue
            topVC.present(safariVC, animated: true)
        }
    }
}
