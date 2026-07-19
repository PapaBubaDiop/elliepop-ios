//
//  AppDelegate.swift
//  ElliePop
//
//  Created by Vadim Bashurov on 23.03.2026.
//

import UIKit
import GoogleMobileAds

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

 
        
        
 

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Override point for customization after application launch.
        
  /*
        for family in UIFont.familyNames {
            print("FAMILY:", family)
            for name in UIFont.fontNames(forFamilyName: family) {
                print("   FONT:", name)
            }
        }
   */
   
        SoundManager.shared.configure()
        AdsManager.shared.start()
 
        return true
    }

    // MARK: UISceneSession Lifecycle

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
         return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
      }


}

