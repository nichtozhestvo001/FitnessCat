//
//  ExerciseDetailViewController.swift
//  fitcat
//
//  Created by Stepan Bondarenko on 23.11.2025.
//

import UIKit

class ExerciseDetailViewController: UIViewController {
    
    private let exercise: Exercise
    
    init(exercise: Exercise) {
        self.exercise = exercise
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
        title = exercise.name
        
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
        
        // Описание
        let descriptionCard = CardView()
        descriptionCard.translatesAutoresizingMaskIntoConstraints = false
        
        let descriptionLabel = UILabel()
        descriptionLabel.text = exercise.description
        descriptionLabel.font = DesignSystem.Typography.body()
        descriptionLabel.textColor = DesignSystem.Colors.textSecondary
        descriptionLabel.numberOfLines = 0
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        descriptionCard.addSubview(descriptionLabel)
        
        NSLayoutConstraint.activate([
            descriptionLabel.topAnchor.constraint(equalTo: descriptionCard.topAnchor, constant: 16),
            descriptionLabel.leadingAnchor.constraint(equalTo: descriptionCard.leadingAnchor, constant: 20),
            descriptionLabel.trailingAnchor.constraint(equalTo: descriptionCard.trailingAnchor, constant: -20),
            descriptionLabel.bottomAnchor.constraint(equalTo: descriptionCard.bottomAnchor, constant: -16)
        ])
        
        stackView.addArrangedSubview(descriptionCard)
        
        // Техника выполнения
        if !exercise.technique.isEmpty {
            let techniqueCard = CardView()
            techniqueCard.translatesAutoresizingMaskIntoConstraints = false
            
            let techniqueStackView = UIStackView()
            techniqueStackView.axis = .vertical
            techniqueStackView.spacing = 12
            techniqueStackView.translatesAutoresizingMaskIntoConstraints = false
            techniqueCard.addSubview(techniqueStackView)
            
            let techniqueTitleLabel = UILabel()
            techniqueTitleLabel.text = "Техника выполнения"
            techniqueTitleLabel.font = DesignSystem.Typography.title2()
            techniqueTitleLabel.textColor = DesignSystem.Colors.textPrimary
            techniqueStackView.addArrangedSubview(techniqueTitleLabel)
            
            for (index, step) in exercise.technique.enumerated() {
                let stepLabel = UILabel()
                stepLabel.text = "\(index + 1). \(step)"
                stepLabel.font = DesignSystem.Typography.body()
                stepLabel.textColor = DesignSystem.Colors.textSecondary
                stepLabel.numberOfLines = 0
                techniqueStackView.addArrangedSubview(stepLabel)
            }
            
            NSLayoutConstraint.activate([
                techniqueStackView.topAnchor.constraint(equalTo: techniqueCard.topAnchor, constant: 20),
                techniqueStackView.leadingAnchor.constraint(equalTo: techniqueCard.leadingAnchor, constant: 20),
                techniqueStackView.trailingAnchor.constraint(equalTo: techniqueCard.trailingAnchor, constant: -20),
                techniqueStackView.bottomAnchor.constraint(equalTo: techniqueCard.bottomAnchor, constant: -20)
            ])
            
            stackView.addArrangedSubview(techniqueCard)
        }
        
        // Рекомендации
        if !exercise.recommendations.isEmpty {
            let recommendationsCard = CardView()
            recommendationsCard.translatesAutoresizingMaskIntoConstraints = false
            
            let recommendationsStackView = UIStackView()
            recommendationsStackView.axis = .vertical
            recommendationsStackView.spacing = 12
            recommendationsStackView.translatesAutoresizingMaskIntoConstraints = false
            recommendationsCard.addSubview(recommendationsStackView)
            
            let recommendationsTitleLabel = UILabel()
            recommendationsTitleLabel.text = "Рекомендации"
            recommendationsTitleLabel.font = DesignSystem.Typography.title2()
            recommendationsTitleLabel.textColor = DesignSystem.Colors.textPrimary
            recommendationsStackView.addArrangedSubview(recommendationsTitleLabel)
            
            let recommendationsLabel = UILabel()
            recommendationsLabel.text = exercise.recommendations
            recommendationsLabel.font = DesignSystem.Typography.body()
            recommendationsLabel.textColor = DesignSystem.Colors.textSecondary
            recommendationsLabel.numberOfLines = 0
            recommendationsStackView.addArrangedSubview(recommendationsLabel)
            
            NSLayoutConstraint.activate([
                recommendationsStackView.topAnchor.constraint(equalTo: recommendationsCard.topAnchor, constant: 20),
                recommendationsStackView.leadingAnchor.constraint(equalTo: recommendationsCard.leadingAnchor, constant: 20),
                recommendationsStackView.trailingAnchor.constraint(equalTo: recommendationsCard.trailingAnchor, constant: -20),
                recommendationsStackView.bottomAnchor.constraint(equalTo: recommendationsCard.bottomAnchor, constant: -20)
            ])
            
            stackView.addArrangedSubview(recommendationsCard)
        }
        
        // Параметры
        let parametersCard = CardView()
        parametersCard.translatesAutoresizingMaskIntoConstraints = false
        
        let parametersStackView = UIStackView()
        parametersStackView.axis = .vertical
        parametersStackView.spacing = 12
        parametersStackView.translatesAutoresizingMaskIntoConstraints = false
        parametersCard.addSubview(parametersStackView)
        
        let parametersTitleLabel = UILabel()
        parametersTitleLabel.text = "Параметры"
        parametersTitleLabel.font = DesignSystem.Typography.title2()
        parametersTitleLabel.textColor = DesignSystem.Colors.textPrimary
        parametersStackView.addArrangedSubview(parametersTitleLabel)
        
        let setsLabel = UILabel()
        setsLabel.text = "Подходы: \(exercise.defaultSets)"
        setsLabel.font = DesignSystem.Typography.body()
        setsLabel.textColor = DesignSystem.Colors.textSecondary
        parametersStackView.addArrangedSubview(setsLabel)
        
        if let reps = exercise.defaultReps {
            let repsLabel = UILabel()
            repsLabel.text = "Повторы: \(reps)"
            repsLabel.font = DesignSystem.Typography.body()
            repsLabel.textColor = DesignSystem.Colors.textSecondary
            parametersStackView.addArrangedSubview(repsLabel)
        } else if let duration = exercise.defaultDuration {
            let durationLabel = UILabel()
            durationLabel.text = "Время: \(duration) секунд"
            durationLabel.font = DesignSystem.Typography.body()
            durationLabel.textColor = DesignSystem.Colors.textSecondary
            parametersStackView.addArrangedSubview(durationLabel)
        }
        
        let muscleGroupLabel = UILabel()
        muscleGroupLabel.text = "Группа мышц: \(exercise.muscleGroup.displayName)"
        muscleGroupLabel.font = DesignSystem.Typography.body()
        muscleGroupLabel.textColor = DesignSystem.Colors.textSecondary
        parametersStackView.addArrangedSubview(muscleGroupLabel)
        
        let levelLabel = UILabel()
        levelLabel.text = "Уровень: \(exercise.level.displayName)"
        levelLabel.font = DesignSystem.Typography.body()
        levelLabel.textColor = DesignSystem.Colors.textSecondary
        parametersStackView.addArrangedSubview(levelLabel)
        
        NSLayoutConstraint.activate([
            parametersStackView.topAnchor.constraint(equalTo: parametersCard.topAnchor, constant: 20),
            parametersStackView.leadingAnchor.constraint(equalTo: parametersCard.leadingAnchor, constant: 20),
            parametersStackView.trailingAnchor.constraint(equalTo: parametersCard.trailingAnchor, constant: -20),
            parametersStackView.bottomAnchor.constraint(equalTo: parametersCard.bottomAnchor, constant: -20)
        ])
        
        stackView.addArrangedSubview(parametersCard)
        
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
}

