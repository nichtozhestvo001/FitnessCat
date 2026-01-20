//
//  WorkoutDetailViewController.swift
//  fitcat
//
//  Created by Stepan Bondarenko on 23.11.2025.
//

import UIKit

class WorkoutDetailViewController: UIViewController {
    
    private let workout: Workout
    private let storage = StorageService.shared
    private var allExercises: [Exercise] = []
    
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
        
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 20
        stackView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stackView)
        
        // Информация о тренировке
        let infoLabel = UILabel()
        infoLabel.text = "\(workout.exercises.count) упражнений · ~\(workout.estimatedDuration) минут"
        infoLabel.font = DesignSystem.Typography.body()
        infoLabel.textColor = DesignSystem.Colors.textSecondary
        stackView.addArrangedSubview(infoLabel)
        
        // Список упражнений
        for (index, workoutExercise) in workout.exercises.enumerated() {
            if let exercise = allExercises.first(where: { $0.id == workoutExercise.exerciseId }) {
                let exerciseCard = createExerciseCard(exercise: exercise, workoutExercise: workoutExercise, index: index)
                stackView.addArrangedSubview(exerciseCard)
            }
        }
        
        // Кнопка начала тренировки
        let startButton = PrimaryButton()
        switch workout.status {
        case .planned:
            startButton.setTitle("Начать тренировку", for: .normal)
        case .inProgress:
            startButton.setTitle("Продолжить", for: .normal)
        case .completed:
            startButton.setTitle("Посмотреть результат", for: .normal)
        case .skipped:
            startButton.setTitle("Начать тренировку", for: .normal)
        }
        startButton.addTarget(self, action: #selector(startWorkoutTapped), for: .touchUpInside)
        stackView.addArrangedSubview(startButton)
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20)
        ])
    }
    
    private func createExerciseCard(exercise: Exercise, workoutExercise: WorkoutExercise, index: Int) -> UIView {
        let card = CardView()
        card.translatesAutoresizingMaskIntoConstraints = false
        
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 8
        stackView.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stackView)
        
        let nameLabel = UILabel()
        nameLabel.text = "\(index + 1). \(exercise.name)"
        nameLabel.font = DesignSystem.Typography.title2()
        nameLabel.textColor = DesignSystem.Colors.textPrimary
        stackView.addArrangedSubview(nameLabel)
        
        let infoLabel = UILabel()
        if let reps = workoutExercise.reps {
            infoLabel.text = "\(workoutExercise.sets) подхода по \(reps) повторений"
        } else if let duration = workoutExercise.duration {
            infoLabel.text = "\(workoutExercise.sets) подхода по \(duration) секунд"
        } else {
            infoLabel.text = "\(workoutExercise.sets) подходов"
        }
        infoLabel.font = DesignSystem.Typography.body()
        infoLabel.textColor = DesignSystem.Colors.textSecondary
        stackView.addArrangedSubview(infoLabel)
        
        let muscleGroupLabel = UILabel()
        muscleGroupLabel.text = exercise.muscleGroup.displayName
        muscleGroupLabel.font = DesignSystem.Typography.caption()
        muscleGroupLabel.textColor = DesignSystem.Colors.textSecondary
        stackView.addArrangedSubview(muscleGroupLabel)
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            stackView.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16)
        ])
        
        return card
    }
    
    @objc private func startWorkoutTapped() {
        let workoutExecutionVC = WorkoutExecutionViewController(workout: workout)
        navigationController?.pushViewController(workoutExecutionVC, animated: true)
    }
}

