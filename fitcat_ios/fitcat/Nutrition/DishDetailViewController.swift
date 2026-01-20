//
//  DishDetailViewController.swift
//  fitcat
//
//  Created by Stepan Bondarenko on 23.11.2025.
//

import UIKit

class DishDetailViewController: UIViewController {
    
    private let dish: Dish
    
    init(dish: Dish) {
        self.dish = dish
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        view.backgroundColor = DesignSystem.Colors.backgroundMain
        title = dish.name
        
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        
        let contentView = UIView()
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)
        
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 20
        stackView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stackView)
        
        // Калорийность
        let caloriesCard = createInfoCard(title: "Калорийность", value: "\(dish.calories) ккал")
        stackView.addArrangedSubview(caloriesCard)
        
        // БЖУ
        let macrosCard = CardView()
        macrosCard.translatesAutoresizingMaskIntoConstraints = false
        
        let macrosStackView = UIStackView()
        macrosStackView.axis = .vertical
        macrosStackView.spacing = 12
        macrosStackView.translatesAutoresizingMaskIntoConstraints = false
        macrosCard.addSubview(macrosStackView)
        
        let macrosTitleLabel = UILabel()
        macrosTitleLabel.text = "БЖУ"
        macrosTitleLabel.font = DesignSystem.Typography.title2()
        macrosTitleLabel.textColor = DesignSystem.Colors.textPrimary
        macrosStackView.addArrangedSubview(macrosTitleLabel)
        
        let proteinLabel = UILabel()
        proteinLabel.text = "Белки: \(Int(dish.protein))г"
        proteinLabel.font = DesignSystem.Typography.body()
        proteinLabel.textColor = DesignSystem.Colors.textSecondary
        macrosStackView.addArrangedSubview(proteinLabel)
        
        let fatLabel = UILabel()
        fatLabel.text = "Жиры: \(Int(dish.fat))г"
        fatLabel.font = DesignSystem.Typography.body()
        fatLabel.textColor = DesignSystem.Colors.textSecondary
        macrosStackView.addArrangedSubview(fatLabel)
        
        let carbsLabel = UILabel()
        carbsLabel.text = "Углеводы: \(Int(dish.carbs))г"
        carbsLabel.font = DesignSystem.Typography.body()
        carbsLabel.textColor = DesignSystem.Colors.textSecondary
        macrosStackView.addArrangedSubview(carbsLabel)
        
        NSLayoutConstraint.activate([
            macrosStackView.topAnchor.constraint(equalTo: macrosCard.topAnchor, constant: 20),
            macrosStackView.leadingAnchor.constraint(equalTo: macrosCard.leadingAnchor, constant: 20),
            macrosStackView.trailingAnchor.constraint(equalTo: macrosCard.trailingAnchor, constant: -20),
            macrosStackView.bottomAnchor.constraint(equalTo: macrosCard.bottomAnchor, constant: -20)
        ])
        
        stackView.addArrangedSubview(macrosCard)
        
        // Порция
        let portionCard = createInfoCard(title: "Порция", value: "\(dish.portion) г")
        stackView.addArrangedSubview(portionCard)
        
        // Ингредиенты
        if !dish.ingredients.isEmpty {
            let ingredientsCard = CardView()
            ingredientsCard.translatesAutoresizingMaskIntoConstraints = false
            
            let ingredientsStackView = UIStackView()
            ingredientsStackView.axis = .vertical
            ingredientsStackView.spacing = 12
            ingredientsStackView.translatesAutoresizingMaskIntoConstraints = false
            ingredientsCard.addSubview(ingredientsStackView)
            
            let ingredientsTitleLabel = UILabel()
            ingredientsTitleLabel.text = "Ингредиенты"
            ingredientsTitleLabel.font = DesignSystem.Typography.title2()
            ingredientsTitleLabel.textColor = DesignSystem.Colors.textPrimary
            ingredientsStackView.addArrangedSubview(ingredientsTitleLabel)
            
            for ingredient in dish.ingredients {
                let ingredientLabel = UILabel()
                ingredientLabel.text = "• \(ingredient)"
                ingredientLabel.font = DesignSystem.Typography.body()
                ingredientLabel.textColor = DesignSystem.Colors.textSecondary
                ingredientsStackView.addArrangedSubview(ingredientLabel)
            }
            
            NSLayoutConstraint.activate([
                ingredientsStackView.topAnchor.constraint(equalTo: ingredientsCard.topAnchor, constant: 20),
                ingredientsStackView.leadingAnchor.constraint(equalTo: ingredientsCard.leadingAnchor, constant: 20),
                ingredientsStackView.trailingAnchor.constraint(equalTo: ingredientsCard.trailingAnchor, constant: -20),
                ingredientsStackView.bottomAnchor.constraint(equalTo: ingredientsCard.bottomAnchor, constant: -20)
            ])
            
            stackView.addArrangedSubview(ingredientsCard)
        }
        
        // Этапы приготовления
        if !dish.steps.isEmpty {
            let stepsCard = CardView()
            stepsCard.translatesAutoresizingMaskIntoConstraints = false
            
            let stepsStackView = UIStackView()
            stepsStackView.axis = .vertical
            stepsStackView.spacing = 12
            stepsStackView.translatesAutoresizingMaskIntoConstraints = false
            stepsCard.addSubview(stepsStackView)
            
            let stepsTitleLabel = UILabel()
            stepsTitleLabel.text = "Приготовление"
            stepsTitleLabel.font = DesignSystem.Typography.title2()
            stepsTitleLabel.textColor = DesignSystem.Colors.textPrimary
            stepsStackView.addArrangedSubview(stepsTitleLabel)
            
            for (index, step) in dish.steps.enumerated() {
                let stepLabel = UILabel()
                stepLabel.text = "\(index + 1). \(step)"
                stepLabel.font = DesignSystem.Typography.body()
                stepLabel.textColor = DesignSystem.Colors.textSecondary
                stepLabel.numberOfLines = 0
                stepsStackView.addArrangedSubview(stepLabel)
            }
            
            NSLayoutConstraint.activate([
                stepsStackView.topAnchor.constraint(equalTo: stepsCard.topAnchor, constant: 20),
                stepsStackView.leadingAnchor.constraint(equalTo: stepsCard.leadingAnchor, constant: 20),
                stepsStackView.trailingAnchor.constraint(equalTo: stepsCard.trailingAnchor, constant: -20),
                stepsStackView.bottomAnchor.constraint(equalTo: stepsCard.bottomAnchor, constant: -20)
            ])
            
            stackView.addArrangedSubview(stepsCard)
        }
        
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
            
            stackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20)
        ])
    }
    
    private func createInfoCard(title: String, value: String) -> UIView {
        let card = CardView()
        card.translatesAutoresizingMaskIntoConstraints = false
        
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.distribution = .equalSpacing
        stackView.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stackView)
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = DesignSystem.Typography.title2()
        titleLabel.textColor = DesignSystem.Colors.textPrimary
        stackView.addArrangedSubview(titleLabel)
        
        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.font = DesignSystem.Typography.body()
        valueLabel.textColor = DesignSystem.Colors.accentPrimary
        stackView.addArrangedSubview(valueLabel)
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            stackView.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16)
        ])
        
        return card
    }
}

