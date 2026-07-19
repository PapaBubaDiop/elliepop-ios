//
//  AppFont.swift
//  ElliePop
//
//  Created by Vadim Bashurov on 23.03.2026.
//


import UIKit

enum AppFont {
    
    // ВАЖНО:
    // Замени "Questrian2-09ev" на реальное внутреннее имя шрифта,
    // если оно отличается. Если не уверен — проверь через print семейства шрифтов.
    
   static let menuFontName = "Questrian2"
 //   static let menuFontName = "Suka-Coffee"
 //  static let menuFontName = "Veggieburger-Bold"
 
    static func title(_ size: CGFloat) -> UIFont {
        UIFont(name: menuFontName, size: size) ?? .systemFont(ofSize: size, weight: .heavy)
    }
    
    static func subtitle(_ size: CGFloat) -> UIFont {
        UIFont(name: menuFontName, size: size) ?? .systemFont(ofSize: size, weight: .bold)
    }
    
    static func button(_ size: CGFloat) -> UIFont {
        UIFont(name: menuFontName, size: size) ?? .systemFont(ofSize: size, weight: .heavy)
    }
}
