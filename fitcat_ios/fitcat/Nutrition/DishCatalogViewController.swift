//
//  DishCatalogViewController.swift
//  fitcat
//
//  Created by Stepan Bondarenko on 23.11.2025.
//

import UIKit

class DishCatalogViewController: UIViewController {
    
    private let storage = StorageService.shared
    private var allDishes: [Dish] = []
    private var filteredDishes: [Dish] = []
    private var selectedGoal: Goal?
    private var selectedMealType: MealType?
    
    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }()
    
    private let contentView = UIView()
    private let filtersStackView = UIStackView()
    private let dishesStackView = UIStackView()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadData()
    }
    
    private func setupUI() {
        view.backgroundColor = DesignSystem.Colors.backgroundMain
        title = "Каталог блюд"
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        // Фильтры
        filtersStackView.axis = .horizontal
        filtersStackView.spacing = 12
        filtersStackView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(filtersStackView)
        
        // Список блюд
        dishesStackView.axis = .vertical
        dishesStackView.spacing = 12
        dishesStackView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(dishesStackView)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            filtersStackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            filtersStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            filtersStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            filtersStackView.heightAnchor.constraint(equalToConstant: 40),
            
            dishesStackView.topAnchor.constraint(equalTo: filtersStackView.bottomAnchor, constant: 20),
            dishesStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            dishesStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            dishesStackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20)
        ])
    }
    
    private func loadData() {
        allDishes = storage.loadDishes()
        filteredDishes = allDishes
        setupFilters()
        updateDishesList()
    }
    
    private func setupFilters() {
        filtersStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        // Фильтр по цели
        let goalFilterButton = createFilterButton(title: "Цель", action: #selector(showGoalFilter))
        filtersStackView.addArrangedSubview(goalFilterButton)
        
        // Фильтр по типу приема пищи
        let mealTypeFilterButton = createFilterButton(title: "Тип", action: #selector(showMealTypeFilter))
        filtersStackView.addArrangedSubview(mealTypeFilterButton)
        
        // Кнопка сброса
        let resetButton = createFilterButton(title: "Сбросить", action: #selector(resetFilters))
        resetButton.setTitleColor(DesignSystem.Colors.accentPrimary, for: .normal)
        filtersStackView.addArrangedSubview(resetButton)
    }
    
    private func createFilterButton(title: String, action: Selector) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = DesignSystem.Typography.body()
        button.setTitleColor(DesignSystem.Colors.textPrimary, for: .normal)
        button.backgroundColor = DesignSystem.Colors.cardBackground
        button.layer.cornerRadius = 16
        button.contentEdgeInsets = UIEdgeInsets(top: 8, left: 16, bottom: 8, right: 16)
        button.addTarget(self, action: action, for: .touchUpInside)
        return button
    }
    
    @objc private func showGoalFilter() {
        let alert = UIAlertController(title: "Выбери цель", message: nil, preferredStyle: .actionSheet)
        
        alert.addAction(UIAlertAction(title: "Все", style: .default) { _ in
            self.selectedGoal = nil
            self.applyFilters()
        })
        
        for goal in Goal.allCases {
            alert.addAction(UIAlertAction(title: goal.displayName, style: .default) { _ in
                self.selectedGoal = goal
                self.applyFilters()
            })
        }
        
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        
        present(alert, animated: true)
    }
    
    @objc private func showMealTypeFilter() {
        let alert = UIAlertController(title: "Выбери тип", message: nil, preferredStyle: .actionSheet)
        
        alert.addAction(UIAlertAction(title: "Все", style: .default) { _ in
            self.selectedMealType = nil
            self.applyFilters()
        })
        
        for mealType in MealType.allCases {
            alert.addAction(UIAlertAction(title: mealType.displayName, style: .default) { _ in
                self.selectedMealType = mealType
                self.applyFilters()
            })
        }
        
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        
        present(alert, animated: true)
    }
    
    @objc private func resetFilters() {
        selectedGoal = nil
        selectedMealType = nil
        applyFilters()
    }
    
    private func applyFilters() {
        filteredDishes = allDishes.filter { dish in
            var matches = true
            
            if let goal = selectedGoal {
                matches = matches && dish.goal == goal
            }
            
            if let mealType = selectedMealType {
                matches = matches && dish.mealType == mealType
            }
            
            return matches
        }
        
        updateDishesList()
    }
    
    private func updateDishesList() {
        dishesStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        if filteredDishes.isEmpty {
            let emptyLabel = UILabel()
            emptyLabel.text = "Блюда не найдены"
            emptyLabel.font = DesignSystem.Typography.body()
            emptyLabel.textColor = DesignSystem.Colors.textSecondary
            emptyLabel.textAlignment = .center
            dishesStackView.addArrangedSubview(emptyLabel)
            return
        }
        
        for dish in filteredDishes {
            let dishCard = createDishCard(dish: dish)
            dishesStackView.addArrangedSubview(dishCard)
        }
    }
    
    private func createDishCard(dish: Dish) -> UIView {
        let card = CardView()
        card.translatesAutoresizingMaskIntoConstraints = false
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dishCardTapped(_:)))
        card.addGestureRecognizer(tapGesture)
        card.tag = dish.id.hashValue
        
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 8
        stackView.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stackView)
        
        let nameLabel = UILabel()
        nameLabel.text = dish.name
        nameLabel.font = DesignSystem.Typography.title2()
        nameLabel.textColor = DesignSystem.Colors.textPrimary
        stackView.addArrangedSubview(nameLabel)
        
        let infoStackView = UIStackView()
        infoStackView.axis = .horizontal
        infoStackView.spacing = 16
        stackView.addArrangedSubview(infoStackView)
        
        let caloriesLabel = UILabel()
        caloriesLabel.text = "\(dish.calories) ккал"
        caloriesLabel.font = DesignSystem.Typography.body()
        caloriesLabel.textColor = DesignSystem.Colors.textSecondary
        infoStackView.addArrangedSubview(caloriesLabel)
        
        let macrosLabel = UILabel()
        macrosLabel.text = "Б: \(Int(dish.protein))г Ж: \(Int(dish.fat))г У: \(Int(dish.carbs))г"
        macrosLabel.font = DesignSystem.Typography.caption()
        macrosLabel.textColor = DesignSystem.Colors.textSecondary
        infoStackView.addArrangedSubview(macrosLabel)
        
        let goalTagContainer = UIView()
        goalTagContainer.backgroundColor = DesignSystem.Colors.cardBackground
        goalTagContainer.layer.cornerRadius = 8
        goalTagContainer.translatesAutoresizingMaskIntoConstraints = false
        
        let goalTag = UILabel()
        goalTag.text = dish.goal.displayName
        goalTag.font = DesignSystem.Typography.caption()
        goalTag.textColor = DesignSystem.Colors.accentPrimary
        goalTag.textAlignment = .center
        goalTag.translatesAutoresizingMaskIntoConstraints = false
        goalTagContainer.addSubview(goalTag)
        
        NSLayoutConstraint.activate([
            goalTag.topAnchor.constraint(equalTo: goalTagContainer.topAnchor, constant: 4),
            goalTag.leadingAnchor.constraint(equalTo: goalTagContainer.leadingAnchor, constant: 8),
            goalTag.trailingAnchor.constraint(equalTo: goalTagContainer.trailingAnchor, constant: -8),
            goalTag.bottomAnchor.constraint(equalTo: goalTagContainer.bottomAnchor, constant: -4)
        ])
        
        stackView.addArrangedSubview(goalTagContainer)
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            stackView.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16)
        ])
        
        return card
    }
    
    @objc private func dishCardTapped(_ gesture: UITapGestureRecognizer) {
        guard let card = gesture.view,
              let dish = filteredDishes.first(where: { $0.id.hashValue == card.tag }) else { return }
        
        let detailVC = DishDetailViewController(dish: dish)
        navigationController?.pushViewController(detailVC, animated: true)
    }
}

// MARK: - MealType CaseIterable

extension MealType: CaseIterable {
    public static var allCases: [MealType] {
        return [.breakfast, .lunch, .dinner, .snack]
    }
}


