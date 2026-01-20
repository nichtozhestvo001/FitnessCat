//
//  DesignSystem.swift
//  fitcat
//
//  Created by Stepan Bondarenko on 23.11.2025.
//

import UIKit

struct DesignSystem {
    
    // MARK: - Colors
    
    struct Colors {
        // Background
        static let backgroundMain = UIColor(hex: "#050509")
        static let cardBackground = UIColor(hex: "#111218")
        
        // Gradient
        static let gradientTopStart = UIColor(hex: "#071327")
        static let gradientTopEnd = UIColor(hex: "#FF7A33")
        
        // Accent
        static let accentPrimary = UIColor(hex: "#FF7A33")
        static let accentSecondary = UIColor(hex: "#4AD3B8")
        
        // Text
        static let textPrimary = UIColor(hex: "#FFFFFF")
        static let textSecondary = UIColor(hex: "#A6A6B3")
        static let textDisabled = UIColor(hex: "#5E5E68")
        
        // System
        static let error = UIColor(hex: "#FF3B30")
        static let success = UIColor(hex: "#4CD964")
    }
    
    // MARK: - Typography
    
    struct Typography {
        static func title1() -> UIFont {
            return UIFont.systemFont(ofSize: 30, weight: .bold)
        }
        
        static func title2() -> UIFont {
            return UIFont.systemFont(ofSize: 23, weight: .bold)
        }
        
        static func body() -> UIFont {
            return UIFont.systemFont(ofSize: 16, weight: .regular)
        }
        
        static func caption() -> UIFont {
            return UIFont.systemFont(ofSize: 14, weight: .regular)
        }
    }
    
    // MARK: - Gradients
    
    static func createTopGradient(frame: CGRect) -> CAGradientLayer {
        let gradient = CAGradientLayer()
        gradient.frame = frame
        gradient.colors = [
            Colors.gradientTopStart.cgColor,
            Colors.gradientTopEnd.cgColor
        ]
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)
        return gradient
    }
}

// MARK: - UIColor Extension

extension UIColor {
    convenience init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            red: CGFloat(r) / 255,
            green: CGFloat(g) / 255,
            blue: CGFloat(b) / 255,
            alpha: CGFloat(a) / 255
        )
    }
}

