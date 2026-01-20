//
//  NutritionViewController.swift
//  fitcat
//
//  Created by Stepan Bondarenko on 23.11.2025.
//

import UIKit

class NutritionViewController: UIViewController {
    
    private let storage = StorageService.shared
    private var todayMealPlan: MealPlan?
    private var user: User?
    
    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }()
    
    private let contentView = UIView()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadData()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadData()
    }
    
    private func setupUI() {
        view.backgroundColor = DesignSystem.Colors.backgroundMain
        title = "Питание"
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Каталог",
            style: .plain,
            target: self,
            action: #selector(openCatalogTapped)
        )
        navigationItem.rightBarButtonItem?.tintColor = DesignSystem.Colors.accentPrimary
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])
    }
    
    private func loadData() {
        user = storage.loadUser()
        
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        let mealPlans = storage.loadMealPlans()
        todayMealPlan = mealPlans.first(where: { calendar.isDate($0.date, inSameDayAs: today) })
        
        // Если плана нет, создаем базовый
        if todayMealPlan == nil {
            createDefaultMealPlan(for: today)
        }
        
        updateContent()
    }
    
    private func createDefaultMealPlan(for date: Date) {
        let dishes = storage.loadDishes()
        guard let user = user, let goal = user.goal else { return }
        
        let filteredDishes = dishes.filter { $0.goal == goal }
        
        var meals: [MealPlanItem] = []
        
        // Завтрак
        if let breakfast = filteredDishes.first(where: { $0.mealType == .breakfast }) {
            meals.append(MealPlanItem(dish: breakfast, mealType: .breakfast))
        }
        
        // Обед
        if let lunch = filteredDishes.first(where: { $0.mealType == .lunch }) {
            meals.append(MealPlanItem(dish: lunch, mealType: .lunch))
        }
        
        // Ужин
        if let dinner = filteredDishes.first(where: { $0.mealType == .dinner }) {
            meals.append(MealPlanItem(dish: dinner, mealType: .dinner))
        }
        
        todayMealPlan = MealPlan(date: date, meals: meals)
        
        var mealPlans = storage.loadMealPlans()
        mealPlans.append(todayMealPlan!)
        storage.saveMealPlans(mealPlans)
    }
    
    private func updateContent() {
        contentView.subviews.forEach { $0.removeFromSuperview() }
        
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 20
        stackView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stackView)
        
        // Заголовок
        let titleLabel = UILabel()
        titleLabel.text = "Питание сегодня"
        titleLabel.font = DesignSystem.Typography.title1()
        titleLabel.textColor = DesignSystem.Colors.textPrimary
        stackView.addArrangedSubview(titleLabel)
        
        // Сводка по калориям
        if let mealPlan = todayMealPlan {
            let summaryCard = createSummaryCard(mealPlan: mealPlan)
            stackView.addArrangedSubview(summaryCard)
            
            // Приемы пищи
            let mealsLabel = UILabel()
            mealsLabel.text = "Приёмы пищи"
            mealsLabel.font = DesignSystem.Typography.title2()
            mealsLabel.textColor = DesignSystem.Colors.textPrimary
            stackView.addArrangedSubview(mealsLabel)
            
            for meal in mealPlan.meals {
                let mealCard = createMealCard(meal: meal)
                stackView.addArrangedSubview(mealCard)
            }
        } else {
            let emptyLabel = UILabel()
            emptyLabel.text = "План питания не настроен"
            emptyLabel.font = DesignSystem.Typography.body()
            emptyLabel.textColor = DesignSystem.Colors.textSecondary
            emptyLabel.textAlignment = .center
            stackView.addArrangedSubview(emptyLabel)
        }
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20)
        ])
    }
    
    private func createSummaryCard(mealPlan: MealPlan) -> UIView {
        let card = CardView()
        card.translatesAutoresizingMaskIntoConstraints = false
        
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 8
        stackView.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stackView)
        
        let caloriesLabel = UILabel()
        caloriesLabel.text = "\(mealPlan.totalCalories) ккал"
        caloriesLabel.font = DesignSystem.Typography.title1()
        caloriesLabel.textColor = DesignSystem.Colors.textPrimary
        stackView.addArrangedSubview(caloriesLabel)
        
        let mealsCountLabel = UILabel()
        mealsCountLabel.text = "\(mealPlan.meals.count) приёма пищи"
        mealsCountLabel.font = DesignSystem.Typography.body()
        mealsCountLabel.textColor = DesignSystem.Colors.textSecondary
        stackView.addArrangedSubview(mealsCountLabel)
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: card.topAnchor, constant: 20),
            stackView.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -20)
        ])
        
        return card
    }
    
    private func createMealCard(meal: MealPlanItem) -> UIView {
        let card = CardView()
        card.translatesAutoresizingMaskIntoConstraints = false
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(mealCardTapped(_:)))
        card.addGestureRecognizer(tapGesture)
        card.tag = meal.id.hashValue
        
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = 16
        stackView.alignment = .center
        stackView.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stackView)
        
        let mealTypeLabel = UILabel()
        mealTypeLabel.text = meal.mealType.displayName
        mealTypeLabel.font = DesignSystem.Typography.title2()
        mealTypeLabel.textColor = DesignSystem.Colors.textPrimary
        stackView.addArrangedSubview(mealTypeLabel)
        
        let dishNameLabel = UILabel()
        dishNameLabel.text = meal.dish.name
        dishNameLabel.font = DesignSystem.Typography.body()
        dishNameLabel.textColor = DesignSystem.Colors.textSecondary
        stackView.addArrangedSubview(dishNameLabel)
        
        let caloriesLabel = UILabel()
        caloriesLabel.text = "\(meal.dish.calories) ккал"
        caloriesLabel.font = DesignSystem.Typography.body()
        caloriesLabel.textColor = DesignSystem.Colors.accentPrimary
        stackView.addArrangedSubview(caloriesLabel)
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            stackView.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16)
        ])
        
        return card
    }
    
    @objc private func mealCardTapped(_ gesture: UITapGestureRecognizer) {
        guard let card = gesture.view,
              let mealPlan = todayMealPlan,
              let meal = mealPlan.meals.first(where: { $0.id.hashValue == card.tag }) else { return }
        
        let detailVC = DishDetailViewController(dish: meal.dish)
        navigationController?.pushViewController(detailVC, animated: true)
    }
    
    @objc private func openCatalogTapped() {
        let catalogVC = DishCatalogViewController()
        navigationController?.pushViewController(catalogVC, animated: true)
    }
}
