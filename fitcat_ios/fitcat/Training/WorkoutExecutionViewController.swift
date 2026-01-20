//
//  WorkoutExecutionViewController.swift
//  fitcat
//
//  Created by Stepan Bondarenko on 23.11.2025.
//

import UIKit

class WorkoutExecutionViewController: UIViewController {
    
    private var workout: Workout
    private let storage = StorageService.shared
    private var allExercises: [Exercise] = []
    private var currentExerciseIndex = 0
    private var completedSets: [String: Int] = [:] // exerciseId -> количество выполненных подходов
    
    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }()
    
    private let contentView = UIView()
    
    init(workout: Workout) {
        self.workout = workout
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadData()
    }
    
    private func setupUI() {
        view.backgroundColor = DesignSystem.Colors.backgroundMain
        title = workout.name
        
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
        allExercises = storage.loadExercises()
        updateContent()
    }
    
    private func updateContent() {
        contentView.subviews.forEach { $0.removeFromSuperview() }
        
        guard currentExerciseIndex < workout.exercises.count else {
            showCompletionScreen()
            return
        }
        
        let workoutExercise = workout.exercises[currentExerciseIndex]
        guard let exercise = allExercises.first(where: { $0.id == workoutExercise.exerciseId }) else {
            currentExerciseIndex += 1
            updateContent()
            return
        }
        
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 20
        stackView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stackView)
        
        // Название упражнения
        let exerciseNameLabel = UILabel()
        exerciseNameLabel.text = exercise.name
        exerciseNameLabel.font = DesignSystem.Typography.title1()
        exerciseNameLabel.textColor = DesignSystem.Colors.textPrimary
        exerciseNameLabel.numberOfLines = 0
        stackView.addArrangedSubview(exerciseNameLabel)
        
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
        
        // Прогресс по подходам
        let progressCard = CardView()
        progressCard.translatesAutoresizingMaskIntoConstraints = false
        
        let progressStackView = UIStackView()
        progressStackView.axis = .vertical
        progressStackView.spacing = 16
        progressStackView.translatesAutoresizingMaskIntoConstraints = false
        progressCard.addSubview(progressStackView)
        
        let progressTitleLabel = UILabel()
        let completedSetsCount = completedSets[exercise.id] ?? 0
        progressTitleLabel.text = "Подход \(completedSetsCount + 1) из \(workoutExercise.sets)"
        progressTitleLabel.font = DesignSystem.Typography.title2()
        progressTitleLabel.textColor = DesignSystem.Colors.textPrimary
        progressStackView.addArrangedSubview(progressTitleLabel)
        
        let setsInfoLabel = UILabel()
        if let reps = workoutExercise.reps {
            setsInfoLabel.text = "\(workoutExercise.reps ?? 0) повторений"
        } else if let duration = workoutExercise.duration {
            setsInfoLabel.text = "\(duration) секунд"
        }
        setsInfoLabel.font = DesignSystem.Typography.body()
        setsInfoLabel.textColor = DesignSystem.Colors.textSecondary
        progressStackView.addArrangedSubview(setsInfoLabel)
        
        let completeSetButton = PrimaryButton()
        completeSetButton.setTitle("Подход выполнен", for: .normal)
        completeSetButton.addTarget(self, action: #selector(completeSetTapped), for: .touchUpInside)
        progressStackView.addArrangedSubview(completeSetButton)
        
        NSLayoutConstraint.activate([
            progressStackView.topAnchor.constraint(equalTo: progressCard.topAnchor, constant: 20),
            progressStackView.leadingAnchor.constraint(equalTo: progressCard.leadingAnchor, constant: 20),
            progressStackView.trailingAnchor.constraint(equalTo: progressCard.trailingAnchor, constant: -20),
            progressStackView.bottomAnchor.constraint(equalTo: progressCard.bottomAnchor, constant: -20)
        ])
        
        stackView.addArrangedSubview(progressCard)
        
        // Кнопки навигации
        let navigationStackView = UIStackView()
        navigationStackView.axis = .horizontal
        navigationStackView.spacing = 12
        navigationStackView.distribution = .fillEqually
        stackView.addArrangedSubview(navigationStackView)
        
        let skipButton = SecondaryButton()
        skipButton.setTitle("Пропустить", for: .normal)
        skipButton.addTarget(self, action: #selector(skipExerciseTapped), for: .touchUpInside)
        navigationStackView.addArrangedSubview(skipButton)
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20)
        ])
    }
    
    @objc private func completeSetTapped() {
        let workoutExercise = workout.exercises[currentExerciseIndex]
        let exerciseId = workoutExercise.exerciseId
        
        let currentCompleted = completedSets[exerciseId] ?? 0
        let newCompleted = currentCompleted + 1
        
        if newCompleted >= workoutExercise.sets {
            // Все подходы выполнены, переходим к следующему упражнению
            completedSets[exerciseId] = newCompleted
            currentExerciseIndex += 1
            updateContent()
        } else {
            // Еще есть подходы
            completedSets[exerciseId] = newCompleted
            updateContent()
        }
    }
    
    @objc private func skipExerciseTapped() {
        currentExerciseIndex += 1
        updateContent()
    }
    
    private func showCompletionScreen() {
        contentView.subviews.forEach { $0.removeFromSuperview() }
        
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 20
        stackView.alignment = .center
        stackView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stackView)
        
        let catLabel = UILabel()
        catLabel.text = "🐱"
        catLabel.font = UIFont.systemFont(ofSize: 80)
        catLabel.textAlignment = .center
        stackView.addArrangedSubview(catLabel)
        
        let completionLabel = UILabel()
        completionLabel.text = "Мяу! Тренировка завершена, так держать!"
        completionLabel.font = DesignSystem.Typography.title1()
        completionLabel.textColor = DesignSystem.Colors.textPrimary
        completionLabel.textAlignment = .center
        completionLabel.numberOfLines = 0
        stackView.addArrangedSubview(completionLabel)
        
        let resultLabel = UILabel()
        resultLabel.text = "✓ Тренировка выполнена"
        resultLabel.font = DesignSystem.Typography.body()
        resultLabel.textColor = DesignSystem.Colors.success
        stackView.addArrangedSubview(resultLabel)
        
        let homeButton = PrimaryButton()
        homeButton.setTitle("На главный экран", for: .normal)
        homeButton.addTarget(self, action: #selector(goToHomeTapped), for: .touchUpInside)
        stackView.addArrangedSubview(homeButton)
        
        NSLayoutConstraint.activate([
            stackView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20)
        ])
        
        // Сохраняем тренировку как выполненную
        saveWorkoutAsCompleted()
    }
    
    private func saveWorkoutAsCompleted() {
        workout.status = .completed
        workout.completedAt = Date()
        
        // Обновляем программу
        if var program = storage.loadWorkoutProgram() {
            if let index = program.workoutDays.firstIndex(where: { $0.workout?.id == workout.id }) {
                program.workoutDays[index].workout = workout
                storage.saveWorkoutProgram(program)
            }
        }
        
        // Обновляем стрик
        if let user = storage.loadUser() {
            StreakService.shared.updateStreak(for: user, workoutDate: workout.date)
        }
    }
    
    @objc private func goToHomeTapped() {
        if let tabBarController = tabBarController {
            tabBarController.selectedIndex = 0
            navigationController?.popToRootViewController(animated: false)
        }
    }
}

