//
//  AdsManager.swift
//  ElliePop
//
//  Created by Vadim Bashurov on 27.04.2026.
//


import UIKit
import GoogleMobileAds

final class AdsManager {
    
    static let shared = AdsManager()
    
    private init() {}
    
     
    func start() {
        MobileAds.shared.start()
    }
    
    func makeBanner(rootViewController: UIViewController) -> BannerView {
        
        let banner = BannerView(adSize: AdSizeBanner)
        
        // Bogdan adMob
   //   banner.adUnitID = "ca-app-pub-2955567103583115/1364063143"
        // Слава
        banner.adUnitID = "ca-app-pub-6184127603369424/3419168151"
   
        banner.rootViewController = rootViewController
        banner.translatesAutoresizingMaskIntoConstraints = false
        banner.load(Request())
        return banner
    }
}
