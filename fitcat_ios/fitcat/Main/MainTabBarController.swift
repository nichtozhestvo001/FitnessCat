//
//  MainTabBarController.swift
//  fitcat
//
//  Created by Stepan Bondarenko on 23.11.2025.
//

import UIKit

class MainTabBarController: UITabBarController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTabBar()
        setupViewControllers()
    }
    
    private func setupTabBar() {
        tabBar.backgroundColor = DesignSystem.Colors.backgroundMain
        tabBar.barTintColor = DesignSystem.Colors.backgroundMain
        tabBar.tintColor = DesignSystem.Colors.accentPrimary
        tabBar.unselectedItemTintColor = DesignSystem.Colors.textDisabled
        
        if #available(iOS 15.0, *) {
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = DesignSystem.Colors.backgroundMain
            appearance.shadowColor = .clear
            
            tabBar.standardAppearance = appearance
            tabBar.scrollEdgeAppearance = appearance
        }
    }
    
    private func setupViewControllers() {
        // Главный экран
        let homeVC = HomeViewController()
        let homeNav = UINavigationController(rootViewController: homeVC)
        homeNav.tabBarItem = createTabBarItem(title: "Главная", emoji: "🏠", tag: 0)
        
        // Тренировки
        let trainingVC = TrainingViewController()
        let trainingNav = UINavigationController(rootViewController: trainingVC)
        trainingNav.tabBarItem = createTabBarItem(title: "Упражнения", emoji: "🏋️‍♂️", tag: 1)
        
        // Питание
        let nutritionVC = NutritionViewController()
        let nutritionNav = UINavigationController(rootViewController: nutritionVC)
        nutritionNav.tabBarItem = createTabBarItem(title: "Питание", emoji: "🍴", tag: 2)
        
        // Профиль
        let profileVC = ProfileViewController()
        let profileNav = UINavigationController(rootViewController: profileVC)
        profileNav.tabBarItem = createTabBarItem(title: "Профиль", emoji: "👤", tag: 3)
        
        viewControllers = [homeNav, trainingNav, nutritionNav, profileNav]
    }
    
    private func createTabBarItem(title: String, emoji: String, tag: Int) -> UITabBarItem {
        // Создаем изображение из эмодзи
        let emojiImage = emojiToImage(emoji: emoji, size: CGSize(width: 30, height: 30))
        let tabBarItem = UITabBarItem(title: title, image: emojiImage, tag: tag)
        return tabBarItem
    }
    
    private func emojiToImage(emoji: String, size: CGSize) -> UIImage? {
        let label = UILabel(frame: CGRect(origin: .zero, size: size))
        label.text = emoji
        label.font = UIFont.systemFont(ofSize: 28)
        label.textAlignment = .center
        label.backgroundColor = .clear
        
        UIGraphicsBeginImageContextWithOptions(size, false, 0)
        guard let context = UIGraphicsGetCurrentContext() else { return nil }
        label.layer.render(in: context)
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return image
    }
}

