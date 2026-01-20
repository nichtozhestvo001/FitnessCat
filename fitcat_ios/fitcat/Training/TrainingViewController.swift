//
//  TrainingViewController.swift
//  fitcat
//
//  Created by Stepan Bondarenko on 23.11.2025.
//

import UIKit

class TrainingViewController: UIViewController {
    
    private let storage = StorageService.shared
    private var workoutProgram: WorkoutProgram?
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
        title = "Упражнения"
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Каталог",
            style: .plain,
            target: self,
            action: #selector(openExerciseCatalog)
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
        workoutProgram = storage.loadWorkoutProgram()
        updateContent()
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
        titleLabel.text = "Твоя программа"
        titleLabel.font = DesignSystem.Typography.title1()
        titleLabel.textColor = DesignSystem.Colors.textPrimary
        stackView.addArrangedSubview(titleLabel)
        
        // Карточка программы
        if let program = workoutProgram, let user = user {
            let programCard = createProgramCard(program: program, user: user)
            stackView.addArrangedSubview(programCard)
        }
        
        // Ближайшие тренировки
        let upcomingLabel = UILabel()
        upcomingLabel.text = "Ближайшие тренировки"
        upcomingLabel.font = DesignSystem.Typography.title2()
        upcomingLabel.textColor = DesignSystem.Colors.textPrimary
        stackView.addArrangedSubview(upcomingLabel)
        
        if let program = workoutProgram {
            let upcomingWorkouts = getUpcomingWorkouts(from: program, count: 7)
            for workoutDay in upcomingWorkouts {
                let workoutCard = createWorkoutDayCard(workoutDay: workoutDay)
                stackView.addArrangedSubview(workoutCard)
            }
        }
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20)
        ])
    }
    
    private func createProgramCard(program: WorkoutProgram, user: User) -> UIView {
        let card = CardView()
        card.translatesAutoresizingMaskIntoConstraints = false
        
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 12
        stackView.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stackView)
        
        let titleLabel = UILabel()
        titleLabel.text = "Твоя программа для \(program.goal.displayName)"
        titleLabel.font = DesignSystem.Typography.title2()
        titleLabel.textColor = DesignSystem.Colors.textPrimary
        stackView.addArrangedSubview(titleLabel)
        
        let levelLabel = UILabel()
        levelLabel.text = program.fitnessLevel.displayName
        levelLabel.font = DesignSystem.Typography.body()
        levelLabel.textColor = DesignSystem.Colors.textSecondary
        stackView.addArrangedSubview(levelLabel)
        
        let changeButton = SecondaryButton()
        changeButton.setTitle("Изменить программу", for: .normal)
        changeButton.addTarget(self, action: #selector(changeProgramTapped), for: .touchUpInside)
        stackView.addArrangedSubview(changeButton)
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: card.topAnchor, constant: 20),
            stackView.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -20)
        ])
        
        return card
    }
    
    private func getUpcomingWorkouts(from program: WorkoutProgram, count: Int) -> [WorkoutDay] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        return program.workoutDays
            .filter { $0.date >= today }
            .prefix(count)
            .sorted(by: { $0.date < $1.date })
    }
    
    private func createWorkoutDayCard(workoutDay: WorkoutDay) -> UIView {
        let card = CardView()
        card.translatesAutoresizingMaskIntoConstraints = false
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(workoutDayTapped(_:)))
        card.addGestureRecognizer(tapGesture)
        card.tag = workoutDay.id.hashValue
        
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = 16
        stackView.alignment = .center
        stackView.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stackView)
        
        let dateLabel = UILabel()
        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "ru_RU")
        dateFormatter.dateFormat = "EEEE, d MMMM"
        dateLabel.text = dateFormatter.string(from: workoutDay.date).capitalized
        dateLabel.font = DesignSystem.Typography.title2()
        dateLabel.textColor = DesignSystem.Colors.textPrimary
        stackView.addArrangedSubview(dateLabel)
        
        if workoutDay.isRestDay {
            let restLabel = UILabel()
            restLabel.text = "День отдыха"
            restLabel.font = DesignSystem.Typography.body()
            restLabel.textColor = DesignSystem.Colors.textSecondary
            stackView.addArrangedSubview(restLabel)
        } else if let workout = workoutDay.workout {
            let workoutInfoLabel = UILabel()
            workoutInfoLabel.text = "\(workout.name) • \(workout.estimatedDuration) мин"
            workoutInfoLabel.font = DesignSystem.Typography.body()
            workoutInfoLabel.textColor = DesignSystem.Colors.textSecondary
            stackView.addArrangedSubview(workoutInfoLabel)
            
            let statusIcon = UILabel()
            switch workout.status {
            case .completed:
                statusIcon.text = "✓"
                statusIcon.textColor = DesignSystem.Colors.success
            case .inProgress:
                statusIcon.text = "▶"
                statusIcon.textColor = DesignSystem.Colors.accentPrimary
            case .skipped:
                statusIcon.text = "✕"
                statusIcon.textColor = DesignSystem.Colors.error
            case .planned:
                statusIcon.text = "○"
                statusIcon.textColor = DesignSystem.Colors.textDisabled
            }
            statusIcon.font = UIFont.systemFont(ofSize: 20)
            stackView.addArrangedSubview(statusIcon)
        }
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            stackView.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16)
        ])
        
        return card
    }
    
    @objc private func workoutDayTapped(_ gesture: UITapGestureRecognizer) {
        guard let card = gesture.view,
              let program = workoutProgram,
              let workoutDay = program.workoutDays.first(where: { $0.id.hashValue == card.tag }),
              let workout = workoutDay.workout else { return }
        
        let workoutDetailVC = WorkoutDetailViewController(workout: workout)
        navigationController?.pushViewController(workoutDetailVC, animated: true)
    }
    
    @objc private func changeProgramTapped() {
        let alert = UIAlertController(
            title: "Изменить программу",
            message: "Ты можешь изменить программу в настройках профиля",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Перейти в профиль", style: .default) { _ in
            if let tabBarController = self.tabBarController {
                tabBarController.selectedIndex = 3
            }
        })
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        present(alert, animated: true)
    }
    
    @objc private func openExerciseCatalog() {
        let catalogVC = ExerciseCatalogViewController()
        navigationController?.pushViewController(catalogVC, animated: true)
    }
}
