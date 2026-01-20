//
//  ExerciseCatalogViewController.swift
//  fitcat
//
//  Created by Stepan Bondarenko on 23.11.2025.
//

import UIKit

class ExerciseCatalogViewController: UIViewController {
    
    private let storage = StorageService.shared
    private var allExercises: [Exercise] = []
    private var filteredExercises: [Exercise] = []
    private var selectedGoal: Goal?
    private var selectedMuscleGroup: MuscleGroup?
    private var selectedLevel: FitnessLevel?
    
    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }()
    
    private let contentView = UIView()
    private let filtersStackView = UIStackView()
    private let exercisesStackView = UIStackView()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadData()
    }
    
    private func setupUI() {
        view.backgroundColor = DesignSystem.Colors.backgroundMain
        title = "Каталог упражнений"
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        // Фильтры
        filtersStackView.axis = .horizontal
        filtersStackView.spacing = 12
        filtersStackView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(filtersStackView)
        
        // Список упражнений
        exercisesStackView.axis = .vertical
        exercisesStackView.spacing = 12
        exercisesStackView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(exercisesStackView)
        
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
            
            exercisesStackView.topAnchor.constraint(equalTo: filtersStackView.bottomAnchor, constant: 20),
            exercisesStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            exercisesStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            exercisesStackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20)
        ])
    }
    
    private func loadData() {
        allExercises = storage.loadExercises()
        filteredExercises = allExercises
        setupFilters()
        updateExercisesList()
    }
    
    private func setupFilters() {
        filtersStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        // Фильтр по цели
        let goalFilterButton = createFilterButton(title: "Цель", action: #selector(showGoalFilter))
        filtersStackView.addArrangedSubview(goalFilterButton)
        
        // Фильтр по группе мышц
        let muscleFilterButton = createFilterButton(title: "Группа", action: #selector(showMuscleGroupFilter))
        filtersStackView.addArrangedSubview(muscleFilterButton)
        
        // Фильтр по уровню
        let levelFilterButton = createFilterButton(title: "Уровень", action: #selector(showLevelFilter))
        filtersStackView.addArrangedSubview(levelFilterButton)
        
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
    
    @objc private func showMuscleGroupFilter() {
        let alert = UIAlertController(title: "Выбери группу мышц", message: nil, preferredStyle: .actionSheet)
        
        alert.addAction(UIAlertAction(title: "Все", style: .default) { _ in
            self.selectedMuscleGroup = nil
            self.applyFilters()
        })
        
        for muscleGroup in MuscleGroup.allCases {
            alert.addAction(UIAlertAction(title: muscleGroup.displayName, style: .default) { _ in
                self.selectedMuscleGroup = muscleGroup
                self.applyFilters()
            })
        }
        
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        present(alert, animated: true)
    }
    
    @objc private func showLevelFilter() {
        let alert = UIAlertController(title: "Выбери уровень", message: nil, preferredStyle: .actionSheet)
        
        alert.addAction(UIAlertAction(title: "Все", style: .default) { _ in
            self.selectedLevel = nil
            self.applyFilters()
        })
        
        for level in FitnessLevel.allCases {
            alert.addAction(UIAlertAction(title: level.displayName, style: .default) { _ in
                self.selectedLevel = level
                self.applyFilters()
            })
        }
        
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        present(alert, animated: true)
    }
    
    @objc private func resetFilters() {
        selectedGoal = nil
        selectedMuscleGroup = nil
        selectedLevel = nil
        applyFilters()
    }
    
    private func applyFilters() {
        filteredExercises = allExercises.filter { exercise in
            var matches = true
            
            if let goal = selectedGoal {
                matches = matches && exercise.goal == goal
            }
            
            if let muscleGroup = selectedMuscleGroup {
                matches = matches && exercise.muscleGroup == muscleGroup
            }
            
            if let level = selectedLevel {
                matches = matches && exercise.level == level
            }
            
            return matches
        }
        
        updateExercisesList()
    }
    
    private func updateExercisesList() {
        exercisesStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        if filteredExercises.isEmpty {
            let emptyLabel = UILabel()
            emptyLabel.text = "Упражнения не найдены"
            emptyLabel.font = DesignSystem.Typography.body()
            emptyLabel.textColor = DesignSystem.Colors.textSecondary
            emptyLabel.textAlignment = .center
            exercisesStackView.addArrangedSubview(emptyLabel)
            return
        }
        
        for exercise in filteredExercises {
            let exerciseCard = createExerciseCard(exercise: exercise)
            exercisesStackView.addArrangedSubview(exerciseCard)
        }
    }
    
    private func createExerciseCard(exercise: Exercise) -> UIView {
        let card = CardView()
        card.translatesAutoresizingMaskIntoConstraints = false
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(exerciseCardTapped(_:)))
        card.addGestureRecognizer(tapGesture)
        card.tag = exercise.id.hashValue
        
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 8
        stackView.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stackView)
        
        let nameLabel = UILabel()
        nameLabel.text = exercise.name
        nameLabel.font = DesignSystem.Typography.title2()
        nameLabel.textColor = DesignSystem.Colors.textPrimary
        stackView.addArrangedSubview(nameLabel)
        
        let infoStackView = UIStackView()
        infoStackView.axis = .horizontal
        infoStackView.spacing = 16
        stackView.addArrangedSubview(infoStackView)
        
        let descriptionLabel = UILabel()
        let setsReps = exercise.defaultReps != nil ? "\(exercise.defaultSets)х\(exercise.defaultReps!)" : "\(exercise.defaultSets)х\(exercise.defaultDuration ?? 0)с"
        descriptionLabel.text = "\(setsReps) · \(exercise.muscleGroup.displayName)"
        descriptionLabel.font = DesignSystem.Typography.body()
        descriptionLabel.textColor = DesignSystem.Colors.textSecondary
        infoStackView.addArrangedSubview(descriptionLabel)
        
        let goalTag = UIView()
        goalTag.backgroundColor = DesignSystem.Colors.cardBackground
        goalTag.layer.cornerRadius = 8
        goalTag.translatesAutoresizingMaskIntoConstraints = false
        
        let goalLabel = UILabel()
        goalLabel.text = exercise.goal.displayName
        goalLabel.font = DesignSystem.Typography.caption()
        goalLabel.textColor = DesignSystem.Colors.accentPrimary
        goalLabel.textAlignment = .center
        goalLabel.translatesAutoresizingMaskIntoConstraints = false
        goalTag.addSubview(goalLabel)
        
        NSLayoutConstraint.activate([
            goalLabel.topAnchor.constraint(equalTo: goalTag.topAnchor, constant: 4),
            goalLabel.leadingAnchor.constraint(equalTo: goalTag.leadingAnchor, constant: 8),
            goalLabel.trailingAnchor.constraint(equalTo: goalTag.trailingAnchor, constant: -8),
            goalLabel.bottomAnchor.constraint(equalTo: goalTag.bottomAnchor, constant: -4)
        ])
        
        stackView.addArrangedSubview(goalTag)
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            stackView.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16)
        ])
        
        return card
    }
    
    @objc private func exerciseCardTapped(_ gesture: UITapGestureRecognizer) {
        guard let card = gesture.view,
              let exercise = filteredExercises.first(where: { $0.id.hashValue == card.tag }) else { return }
        
        let detailVC = ExerciseDetailViewController(exercise: exercise)
        navigationController?.pushViewController(detailVC, animated: true)
    }
}

// MARK: - MuscleGroup CaseIterable

extension MuscleGroup: CaseIterable {
    public static var allCases: [MuscleGroup] {
        return [.legs, .glutes, .back, .chest, .shoulders, .abs, .fullBody]
    }
}

